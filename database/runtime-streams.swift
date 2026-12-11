// Streams, file objects, web requests that wait, XML, hashes and encryption. See runtime-core.swift for how this file works.

// ---- streams ----

//## SeekOrigin
enum SeekOrigin { case begin, current, end }

//## CSStream
/// Stream: bytes that are read and written one after another.
class CSStream {
    var position: Int = 0
    var length: Int { return 0 }
    var canWrite: Bool { return true }
    func take(_ count: Int) throws -> [UInt8] { return [] }
    func put(_ bytes: [UInt8]) throws { }
    func setLength(_ count: Int) throws { }
    func flush() { }
    func close() { }
    func read(_ buffer: inout [UInt8], _ offset: Int, _ count: Int) throws -> Int {
        let part = try take(count)
        buffer.replaceSubrange(offset..<(offset + part.count), with: part)
        return part.count
    }
    func write(_ buffer: [UInt8], _ offset: Int, _ count: Int) throws { try put(Array(buffer[offset..<(offset + count)])) }
    func readByte() throws -> Int { return try take(1).first.map { Int($0) } ?? -1 }
    func copy(to other: CSStream) throws {
        while true {
            let part = try take(81920)
            if part.isEmpty { return }
            try other.put(part)
        }
    }
    func seek(_ offset: Int, _ from: SeekOrigin) -> Int {
        position = offset + (from == .begin ? 0 : from == .end ? length : position)
        return position
    }
}

//## MemoryStream
class MemoryStream: CSStream {
    private(set) var bytes: [UInt8]
    init(_ bytes: [UInt8] = []) { self.bytes = bytes }
    override var length: Int { return bytes.count }
    override func take(_ count: Int) -> [UInt8] {
        if position >= bytes.count { return [] }
        let part = Array(bytes[position..<Swift.min(bytes.count, position + count)])
        position += part.count
        return part
    }
    override func put(_ new: [UInt8]) {
        if position > bytes.count { bytes += [UInt8](repeating: 0, count: position - bytes.count) }
        bytes.replaceSubrange(position..<Swift.min(bytes.count, position + new.count), with: new)
        position += new.count
    }
    override func setLength(_ count: Int) {
        bytes = count <= bytes.count ? Array(bytes[..<count]) : bytes + [UInt8](repeating: 0, count: count - bytes.count)
        position = Swift.min(position, count)
    }
}

//## FileMode
enum FileMode { case createNew, create, open, openOrCreate, truncate, append }

//## FileStream
class FileStream: CSStream {
    let name: String
    private let file: FileHandle
    private let writable: Bool
    init(_ path: String, _ mode: FileMode) throws {
        name = path
        let exists = CS.fileExists(path)
        if exists && mode == .createNew { throw IOException("The file '" + path + "' already exists.") }
        if !exists && (mode == .open || mode == .truncate) { throw FileNotFoundException("Could not find file '" + path + "'.") }
        if !exists || mode == .create || mode == .truncate { try CS.writeBytes(path, []) }
        if let f = FileHandle(forUpdatingAtPath: path) { file = f; writable = true }
        else if mode == .open, let f = FileHandle(forReadingAtPath: path) { file = f; writable = false }
        else { throw UnauthorizedAccessException("Access to the path '" + path + "' is denied.") }
        super.init()
        if mode == .append { position = length }
    }
    override var canWrite: Bool { return writable }
    override var position: Int {
        get { return Int((try? file.offset()) ?? 0) }
        set { try? file.seek(toOffset: UInt64(newValue)) }
    }
    override var length: Int {
        let old = position
        let end = (try? file.seekToEnd()) ?? 0
        position = old
        return Int(end)
    }
    override func take(_ count: Int) throws -> [UInt8] {
        do { return [UInt8](try file.read(upToCount: count) ?? Data()) } catch { throw IOException(error.localizedDescription) }
    }
    override func put(_ bytes: [UInt8]) throws {
        if !writable { throw NotSupportedException("Stream does not support writing.") }
        do { try file.write(contentsOf: Data(bytes)) } catch { throw IOException(error.localizedDescription) }
    }
    override func setLength(_ count: Int) throws {
        let old = position
        do { try file.truncate(atOffset: UInt64(count)) } catch { throw IOException(error.localizedDescription) }
        position = Swift.min(old, count)
    }
    override func flush() { try? file.synchronize() }
    override func close() { try? file.close() }
}

//# rest
/// What is left in a stream, as text.
static func rest(_ stream: CSStream, _ encoding: String.Encoding = .utf8) throws -> String {
    let all = MemoryStream()
    try stream.copy(to: all)
    let text = CS.decode(all.bytes, encoding)
    return text.unicodeScalars.first == "\u{FEFF}" ? String(String.UnicodeScalarView(text.unicodeScalars.dropFirst())) : text
}

//# streamWriter
static func streamWriter(_ stream: CSStream, _ encoding: String.Encoding = .utf8) -> StreamWriter {
    return StreamWriter(put: { try! stream.put([UInt8]($0.data(using: encoding, allowLossyConversion: true) ?? Data())) }, save: { stream.flush() }, done: { stream.close() })
}

// ---- files and folders as objects ----

//## FileAttributes
struct FileAttributes: OptionSet, ExpressibleByIntegerLiteral {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    /// (attributes & FileAttributes.Hidden) != 0
    init(integerLiteral value: Int) { rawValue = value }
    static let readOnly = FileAttributes(rawValue: 1)
    static let hidden = FileAttributes(rawValue: 2)
    static let system = FileAttributes(rawValue: 4)
    static let directory = FileAttributes(rawValue: 16)
    static let archive = FileAttributes(rawValue: 32)
    static let normal = FileAttributes(rawValue: 128)
    static let reparsePoint = FileAttributes(rawValue: 1024)
}

//# fileAttributes
static func fileAttributes(_ path: String) throws -> FileAttributes {
    let found: [FileAttributeKey: Any]
    do { found = try FileManager.default.attributesOfItem(atPath: path) } catch { throw CS.fileError(path, error) }
    var all: FileAttributes = []
    if CS.folderExists(path) { all.insert(.directory) }
    if let kind = found[.type] as? FileAttributeType, kind == .typeSymbolicLink { all.insert(.reparsePoint) }
    if (path as NSString).lastPathComponent.hasPrefix(".") { all.insert(.hidden) }
    if let mode = found[.posixPermissions] as? Int, mode & 0o200 == 0 { all.insert(.readOnly) }
    return all.isEmpty ? .normal : all
}

//# setFileAttributes
/// Only "read only" exists on an iPhone.
static func setFileAttributes(_ path: String, _ new: FileAttributes) throws {
    do {
        let mode = try FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? Int ?? 0o644
        try FileManager.default.setAttributes([.posixPermissions: new.contains(.readOnly) ? mode & ~0o222 : mode | 0o200], ofItemAtPath: path)
    } catch { throw CS.fileError(path, error) }
}

//# moveFolder
static func moveFolder(_ from: String, _ to: String) throws {
    if !CS.folderExists(from) && !CS.fileExists(from) { throw DirectoryNotFoundException("Could not find a part of the path '" + from + "'.") }
    if CS.folderExists(to) || CS.fileExists(to) { throw IOException("Cannot create '" + to + "' because a file or directory with the same name already exists.") }
    do { try FileManager.default.moveItem(atPath: from, toPath: to) } catch { throw IOException(error.localizedDescription) }
}

//## FileSystemInfo
class FileSystemInfo: CustomStringConvertible {
    fileprivate(set) var fullName: String
    private let given: String
    init(_ path: String) { given = path; fullName = URL(fileURLWithPath: path).standardizedFileURL.path }
    var name: String { return (fullName as NSString).lastPathComponent }
    var suffix: String { return CS.fileExtension(fullName) }
    var exists: Bool { return CS.fileExists(fullName) }
    var description: String { return given }
    private func date(_ key: FileAttributeKey) -> Date { return (try? FileManager.default.attributesOfItem(atPath: fullName))?[key] as? Date ?? Date(timeIntervalSince1970: -11644473600) }
    var lastWriteTime: Date { return date(.modificationDate) }
    var creationTime: Date { return date(.creationDate) }
    func attributes() throws -> FileAttributes { return try CS.fileAttributes(fullName) }
    func setAttributes(_ new: FileAttributes) throws { try CS.setFileAttributes(fullName, new) }
    func delete() throws { try CS.deleteFile(fullName) }
}

//## FileInfo
class FileInfo: FileSystemInfo {
    func length() throws -> Int {
        guard exists, let size = (try? FileManager.default.attributesOfItem(atPath: fullName))?[.size] as? Int else { throw FileNotFoundException("Could not find file '" + fullName + "'.") }
        return size
    }
    var directoryName: String { return (fullName as NSString).deletingLastPathComponent }
    var directory: DirectoryInfo { return DirectoryInfo(directoryName) }
    func isReadOnly() throws -> Bool { return try attributes().contains(.readOnly) }
    func setReadOnly(_ on: Bool) throws { try setAttributes(on ? .readOnly : .normal) }
    func copy(to path: String, overwrite: Bool = false) throws -> FileInfo { try CS.copyFile(fullName, path, overwrite: overwrite); return FileInfo(path) }
    func move(to path: String) throws { try CS.moveFile(fullName, path); fullName = URL(fileURLWithPath: path).standardizedFileURL.path }
}

//## DirectoryInfo
class DirectoryInfo: FileSystemInfo {
    override var exists: Bool { return CS.folderExists(fullName) }
    var parent: DirectoryInfo? { return fullName == "/" ? nil : DirectoryInfo((fullName as NSString).deletingLastPathComponent) }
    func create() throws { try CS.createFolder(fullName) }
    func subfolder(_ name: String) throws -> DirectoryInfo { let d = DirectoryInfo(CS.path([fullName, name])); try d.create(); return d }
    override func delete() throws { try CS.deleteFolder(fullName, false) }
    func delete(all: Bool) throws { try CS.deleteFolder(fullName, all) }
    func files(_ pattern: String = "*", deep: Bool = false) throws -> [FileInfo] { return try CS.files(fullName, pattern, deep: deep).map { FileInfo($0) } }
    func folders() throws -> [DirectoryInfo] { return try CS.folders(fullName).map { DirectoryInfo($0) } }
    func everything() throws -> [FileSystemInfo] {
        var all: [FileSystemInfo] = try folders()
        all += try files() as [FileSystemInfo]
        return all.sorted { $0.name < $1.name }
    }
}

// ---- web requests that wait for the answer ----

//## NameValueCollection
/// Names with text, such as headers. A name can be there more than once, and capitals do not matter.
class NameValueCollection: CustomStringConvertible, CSDynamic {
    private var all = [(name: String, values: [String])]()
    private func find(_ name: String) -> Int? { return all.firstIndex { $0.name.lowercased() == name.lowercased() } }
    var count: Int { return all.count }
    var allKeys: [String] { return all.map { $0.name } }
    subscript(_ name: String) -> String? {
        get { return find(name).map { all[$0].values.joined(separator: ",") } }
        set {
            let list = newValue.map { [$0] } ?? []
            if let i = find(name) { all[i].values = list } else { all.append((name: name, values: list)) }
        }
    }
    func add(_ name: String, _ value: String) { if let i = find(name) { all[i].values.append(value) } else { all.append((name: name, values: [value])) } }
    func remove(_ name: String) { if let i = find(name) { all.remove(at: i) } }
    func clear() { all = [] }
    // By name, for PowerShell: $q["name"] = value, $q.Add(...), $q.ToString().
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "count": return .some(count)
        case "allkeys", "keys": return .some(allKeys)
        default: return nil
        }
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        func text(_ i: Int) -> String { return i < a.count ? CS.str(a[i]) : "" }
        switch (n, a.count) {
        case ("get_item", 1): return .some(self[text(0)])
        case ("set_item", 2): self[text(0)] = CS.plain(a[1]) == nil ? nil : text(1); return .some(nil)
        case ("add", 2): add(text(0), text(1)); return .some(nil)
        case ("set", 2): self[text(0)] = text(1); return .some(nil)
        case ("get", 1): return .some(self[text(0)])
        case ("remove", 1): remove(text(0)); return .some(nil)
        case ("clear", 0): clear(); return .some(nil)
        case ("tostring", 0): return .some(description)
        default: return nil
        }
    }
    var csNames: [String] { return ["Count", "AllKeys"] }
    /// As the part of a web address after the question mark.
    var description: String {
        func code(_ s: String) -> String { return CS.urlEncode(s).replacingOccurrences(of: "%20", with: "+") }
        return all.flatMap { item in item.values.map { code(item.name) + "=" + code($0) } }.joined(separator: "&")
    }
}

//# parseQuery
static func parseQuery(_ text: String) -> NameValueCollection {
    let all = NameValueCollection()
    func plain(_ s: String) -> String { return CS.urlDecode(s.replacingOccurrences(of: "+", with: " ")) }
    for part in (text.hasPrefix("?") ? String(text.dropFirst()) : text).components(separatedBy: "&") where part != "" {
        if let i = part.firstIndex(of: "=") { all.add(plain(String(part[..<i])), plain(String(part[part.index(after: i)...]))) } else { all.add("", plain(part)) }
    }
    return all
}

//## HttpWebRequest
class HttpWebRequest {
    let address: URL
    var method = "GET"
    var timeout = 100_000
    let headers = NameValueCollection()
    var credentials: NetworkCredential?
    private var body: MemoryStream?
    init(_ address: URL) { self.address = address }
    func requestStream() -> CSStream { let b = body ?? MemoryStream(); body = b; return b }
    /// Sends it and waits for the answer.
    func response() throws -> HttpWebResponse {
        var request = URLRequest(url: address)
        request.httpMethod = method
        if timeout > 0 { request.timeoutInterval = Double(timeout) / 1000 }
        if let b = body { request.httpBody = Data(b.bytes) }
        for name in headers.allKeys { request.setValue(headers[name], forHTTPHeaderField: name) }
        if let c = credentials, request.value(forHTTPHeaderField: "Authorization") == nil {
            request.setValue("Basic " + Data((c.userName + ":" + c.password).utf8).base64EncodedString(), forHTTPHeaderField: "Authorization")
        }
        let ready = DispatchSemaphore(value: 0)
        var data: Data?, answer: URLResponse?, problem: Error?
        URLSession.shared.dataTask(with: request) { d, a, p in
            data = d; answer = a; problem = p
            ready.signal()
        }.resume()
        ready.wait()
        if let e = problem { throw WebException((e as? URLError)?.code == .timedOut ? "The operation has timed out" : e.localizedDescription, nil) }
        guard let web = answer as? HTTPURLResponse else { throw WebException("The server gave no answer.", nil) }
        let result = HttpWebResponse(web, [UInt8](data ?? Data()))
        if web.statusCode >= 400 { throw WebException("The remote server returned an error: (\(web.statusCode)) \(result.statusDescription).", result) }
        return result
    }
}

//## NetworkCredential
/// A user name and password, sent with Basic authentication.
class NetworkCredential {
    var userName: String, password: String, domain: String
    init(_ userName: String? = nil, _ password: String? = nil, _ domain: String? = nil) { self.userName = userName ?? ""; self.password = password ?? ""; self.domain = domain ?? "" }
}

//## HttpWebResponse
class HttpWebResponse {
    let statusCode: HttpStatusCode, address: URL, headers = NameValueCollection()
    private let bytes: [UInt8]
    init(_ answer: HTTPURLResponse, _ bytes: [UInt8]) {
        statusCode = HttpStatusCode(answer.statusCode)
        address = answer.url!
        self.bytes = bytes
        for (name, value) in answer.allHeaderFields { headers.add("\(name)", "\(value)") }
    }
    var statusDescription: String { return statusCode.rawValue == 200 ? "OK" : HTTPURLResponse.localizedString(forStatusCode: statusCode.rawValue).capitalized }
    var contentType: String { return headers["Content-Type"] ?? "" }
    var contentLength: Int { return bytes.count }
    func stream() -> CSStream { return MemoryStream(bytes) }
    func close() { }
}

//## WebException
class WebException: InvalidOperationException, @unchecked Sendable {
    let response: HttpWebResponse?
    init(_ message: String, _ response: HttpWebResponse?) { self.response = response; super.init(message, nil) }
}

// ---- XML ----

//## XmlException
class XmlException: Exception, @unchecked Sendable { }

//## XmlNode
class XmlNode: CSItems {
    let name: String
    var value: String?
    fileprivate(set) weak var parentNode: XmlNode?
    fileprivate(set) var childNodes = [XmlNode]()
    init(_ name: String, _ value: String? = nil) { self.name = name; self.value = value }
    var csItems: [Any?] { return childNodes.map { $0 as Any? } }
    var attributes: [XmlAttribute]? { return nil }
    var hasChildNodes: Bool { return !childNodes.isEmpty }
    var innerText: String {
        get { return value ?? childNodes.map { $0.innerText }.joined() }
        set { if value != nil { value = newValue } else { childNodes = []; append(XmlText("#text", newValue)) } }
    }
    func child(_ name: String) -> XmlElement? { return childNodes.first { $0 is XmlElement && $0.name == name } as? XmlElement }
    func append(_ node: XmlNode) { node.parentNode = self; childNodes.append(node) }
    var innerXml: String { return childNodes.map { $0.outerXml }.joined() }
    var outerXml: String { return innerXml }
    func elements(_ name: String) -> [XmlNode] {
        var all = [XmlNode]()
        for c in childNodes where c is XmlElement {
            if name == "*" || c.name == name { all.append(c) }
            all += c.elements(name)
        }
        return all
    }
    fileprivate func escaped(_ s: String) -> String { return s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;") }
}

//## XmlText
class XmlText: XmlNode { override var outerXml: String { return escaped(value ?? "") } }

//## XmlCDataSection
class XmlCDataSection: XmlNode { override var outerXml: String { return "<![CDATA[" + (value ?? "") + "]]>" } }

//## XmlAttribute
class XmlAttribute: XmlNode { override var outerXml: String { return name + "=\"" + escaped(value ?? "").replacingOccurrences(of: "\"", with: "&quot;") + "\"" } }

//## XmlElement
class XmlElement: XmlNode {
    private var list = [XmlAttribute]()
    override var attributes: [XmlAttribute]? { return list }
    func attribute(_ name: String) -> String { return list.first { $0.name == name }?.value ?? "" }
    func hasAttribute(_ name: String) -> Bool { return list.contains { $0.name == name } }
    func setAttribute(_ name: String, _ value: String) { if let a = list.first(where: { $0.name == name }) { a.value = value } else { list.append(XmlAttribute(name, value)) } }
    func removeAttribute(_ name: String) { list.removeAll { $0.name == name } }
    override var outerXml: String {
        let start = "<" + name + list.map { " " + $0.outerXml }.joined()
        return childNodes.isEmpty ? start + " />" : start + ">" + innerXml + "</" + name + ">"
    }
}

//## XmlDocument
class XmlDocument: XmlNode {
    init() { super.init("#document") }
    var documentElement: XmlElement? { return childNodes.first { $0 is XmlElement } as? XmlElement }
    func loadXml(_ text: String) throws { try load([UInt8](text.utf8)) }
    func load(_ bytes: [UInt8]) throws {
        childNodes = []
        let parser = XMLParser(data: Data(bytes))
        let reader = CSXmlReader(self)
        parser.delegate = reader
        if !parser.parse() { throw XmlException((parser.parserError?.localizedDescription ?? "This is not XML.") + " Line \(parser.lineNumber), position \(parser.columnNumber).") }
    }
}

//## CSXmlReader
class CSXmlReader: NSObject, XMLParserDelegate {
    private var open: [XmlNode], text = ""
    init(_ document: XmlNode) { open = [document]; super.init() }
    /// The empty space between elements does not count, like in C#.
    private func finishText() {
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { open.last!.append(XmlText("#text", text)) }
        text = ""
    }
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        finishText()
        let e = XmlElement(elementName)
        for (k, v) in attributeDict.sorted(by: { $0.key < $1.key }) { e.setAttribute(k, v) }
        open.last!.append(e)
        open.append(e)
    }
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) { finishText(); open.removeLast() }
    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) { finishText(); open.last!.append(XmlCDataSection("#cdata-section", String(decoding: CDATABlock, as: UTF8.self))) }
}

// ---- hashes and encryption ----

//## CryptographicException
class CryptographicException: Exception, @unchecked Sendable { }

//## HashAlgorithm imports=CryptoKit
/// MD5, SHA256 and others as an object.
class HashAlgorithm {
    private let work: ([UInt8]) -> [UInt8]
    init(_ work: @escaping ([UInt8]) -> [UInt8]) { self.work = work }
    static func md5() -> HashAlgorithm { return HashAlgorithm { Array(Insecure.MD5.hash(data: $0)) } }
    static func sha1() -> HashAlgorithm { return HashAlgorithm { Array(Insecure.SHA1.hash(data: $0)) } }
    static func sha256() -> HashAlgorithm { return HashAlgorithm { Array(SHA256.hash(data: $0)) } }
    static func sha512() -> HashAlgorithm { return HashAlgorithm { Array(SHA512.hash(data: $0)) } }
    static func hmac256(_ key: [UInt8]) -> HashAlgorithm { return HashAlgorithm { Array(HMAC<SHA256>.authenticationCode(for: $0, using: SymmetricKey(data: key))) } }
    func computeHash(_ bytes: [UInt8]) -> [UInt8] { return work(bytes) }
    func computeHash(_ bytes: [UInt8], _ offset: Int, _ count: Int) -> [UInt8] { return work(Array(bytes[offset..<(offset + count)])) }
    func computeHash(_ stream: CSStream) throws -> [UInt8] {
        let all = MemoryStream()
        try stream.copy(to: all)
        return work(all.bytes)
    }
}

//# randomBytes
static func randomBytes(_ count: Int) -> [UInt8] {
    // The random numbers of iOS itself, which are safe for keys.
    var source = SystemRandomNumberGenerator()
    return (0..<count).map { _ in UInt8.random(in: 0...255, using: &source) }
}

//## CSRandomBytes
/// RandomNumberGenerator
class CSRandomBytes {
    func fill(_ bytes: inout [UInt8]) { bytes = CS.randomBytes(bytes.count) }
}

//## CipherMode
enum CipherMode { case cbc, ecb, ofb, cfb, cts }

//## PaddingMode
enum PaddingMode { case none, pkcs7, zeros, ansix923, iso10126 }

//## Aes
class Aes {
    var key = CS.randomBytes(32), iv = CS.randomBytes(16), mode = CipherMode.cbc, padding = PaddingMode.pkcs7
    var keySize: Int { get { return key.count * 8 } set { key = CS.randomBytes(newValue / 8) } }
    func encryptor(_ key: [UInt8]? = nil, _ iv: [UInt8]? = nil) -> CSCipher { return CSCipher(true, key ?? self.key, iv ?? self.iv, mode, padding) }
    func decryptor(_ key: [UInt8]? = nil, _ iv: [UInt8]? = nil) -> CSCipher { return CSCipher(false, key ?? self.key, iv ?? self.iv, mode, padding) }
}

//## CSCipher imports=CommonCrypto
/// ICryptoTransform for AES, with the encryption of iOS itself.
class CSCipher {
    private let encrypt: Bool, key: [UInt8], iv: [UInt8], mode: CipherMode, padding: PaddingMode
    init(_ encrypt: Bool, _ key: [UInt8], _ iv: [UInt8], _ mode: CipherMode, _ padding: PaddingMode) {
        self.encrypt = encrypt; self.key = key; self.iv = iv; self.mode = mode; self.padding = padding
    }
    func transformFinalBlock(_ bytes: [UInt8], _ offset: Int, _ count: Int) throws -> [UInt8] {
        guard mode == .cbc || mode == .ecb, padding == .pkcs7 || padding == .none else { throw NotSupportedException("Only CBC and ECB with PKCS7 or no padding are converted.") }
        guard [16, 24, 32].contains(key.count), mode == .ecb || iv.count == 16 else { throw CryptographicException("Specified key or initialization vector is not a valid size for this algorithm.") }
        var data = Array(bytes[offset..<(offset + count)])
        if encrypt && padding == .pkcs7 { let n = 16 - data.count % 16; data += [UInt8](repeating: UInt8(n), count: n) }
        if data.count % 16 != 0 { throw CryptographicException("The input data is not a complete block.") }
        if data.isEmpty { return [] }
        let size = data.count
        var out = [UInt8](repeating: 0, count: size), written = 0
        let status = CCCrypt(CCOperation(encrypt ? kCCEncrypt : kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(mode == .ecb ? kCCOptionECBMode : 0), key, key.count, iv, data, size, &out, size, &written)
        if Int(status) != Int(kCCSuccess) { throw CryptographicException("The encryption failed with code \(status).") }
        if encrypt || padding == .none { return out }
        guard let n = out.last, n >= 1, n <= 16, out.suffix(Int(n)).allSatisfy({ $0 == n }) else { throw CryptographicException("Padding is invalid and cannot be removed.") }
        return Array(out.dropLast(Int(n)))
    }
}

//## HashAlgorithmName
enum HashAlgorithmName { case sha1, sha256, sha384, sha512 }

//# pbkdf2 imports=CommonCrypto
static func pbkdf2(_ password: [UInt8], _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName, _ count: Int) throws -> [UInt8] {
    let kind = hash == .sha1 ? kCCPRFHmacAlgSHA1 : hash == .sha256 ? kCCPRFHmacAlgSHA256 : hash == .sha384 ? kCCPRFHmacAlgSHA384 : kCCPRFHmacAlgSHA512
    var out = [UInt8](repeating: 0, count: count)
    let status = CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), password.map { Int8(bitPattern: $0) }, password.count, salt, salt.count, CCPseudoRandomAlgorithm(kind), UInt32(rounds), &out, count)
    if Int(status) != Int(kCCSuccess) { throw CryptographicException("Making the key failed with code \(status).") }
    return out
}

//## Rfc2898DeriveBytes
/// Makes a key from a password.
class Rfc2898DeriveBytes {
    private let password: [UInt8], salt: [UInt8], rounds: Int, hash: HashAlgorithmName
    private var used = 0
    init(_ password: [UInt8], _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName = .sha1) {
        self.password = password; self.salt = salt; self.rounds = rounds; self.hash = hash
    }
    convenience init(_ password: String, _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName = .sha1) { self.init(Array(password.utf8), salt, rounds, hash) }
    /// The next bytes: calling it twice does not give the same ones.
    func getBytes(_ count: Int) throws -> [UInt8] {
        used += count
        return Array(try CS.pbkdf2(password, salt, rounds, hash, used).suffix(count))
    }
}
