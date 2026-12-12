// Dates, files, HTTP, JSON and tasks. See runtime-core.swift for how this file works.

// ---- dates and times ----

//# date
static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
    return Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
}

//# difference
static func difference(_ a: Date, _ b: Date) -> TimeSpan {
    // C# does not count the hour that summer time skips.
    let (za, zb) = (TimeZone.current.secondsFromGMT(for: a), TimeZone.current.secondsFromGMT(for: b))
    return TimeSpan(a.timeIntervalSince(b) + Double(za - zb))
}

//# addDays
static func addDays(_ d: Date, _ days: Double) -> Date {
    let whole = days.rounded(.towardZero)
    return Calendar.current.date(byAdding: .day, value: Int(whole), to: d)!.addingTimeInterval((days - whole) * 86400)
}

//# addTimes
static func addTimes(_ times: [TimeSpan]) -> TimeSpan { return TimeSpan(times.reduce(0) { $0 + $1.totalSeconds }) }

//# daysInMonth
static func daysInMonth(_ year: Int, _ month: Int) -> Int { return Calendar.current.range(of: .day, in: .month, for: CS.date(year, month, 1))!.count }

//# formatDate
static func formatDate(_ d: Date, _ format: String) -> String {
    let standard = ["d": "M/d/yyyy", "D": "dddd, MMMM d, yyyy", "t": "h:mm tt", "T": "h:mm:ss tt", "g": "M/d/yyyy h:mm tt", "G": "M/d/yyyy h:mm:ss tt", "": "M/d/yyyy h:mm:ss tt",
                    "f": "dddd, MMMM d, yyyy h:mm tt", "F": "dddd, MMMM d, yyyy h:mm:ss tt", "s": "yyyy-MM-ddTHH:mm:ss", "u": "yyyy-MM-dd HH:mm:ssZ", "o": "yyyy-MM-ddTHH:mm:ss.fffffffzzz", "O": "yyyy-MM-ddTHH:mm:ss.fffffffzzz",
                    "M": "MMMM d", "m": "MMMM d", "Y": "MMMM yyyy", "y": "MMMM yyyy"]
    let f = Array(standard[format] ?? (format.hasPrefix("%") ? String(format.dropFirst()) : format))
    let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday], from: d)
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    let days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    func two(_ n: Int, _ count: Int) -> String { return count > 1 && n < 10 ? "0" + String(n) : String(n) }
    var (out, i) = ("", 0)
    while i < f.count {
        let k = f[i]
        if k == "\\" && i + 1 < f.count { out.append(f[i + 1]); i += 2; continue }
        if k == "'" || k == "\"", let end = f[(i + 1)...].firstIndex(of: k) { out += String(f[(i + 1)..<end]); i = end + 1; continue }
        var n = 1
        while i + n < f.count && f[i + n] == k { n += 1 }
        let hour = c.hour!
        switch k {
        case "y": out += n > 2 ? String(format: "%0\(n)d", c.year!) : two(c.year! % 100, n)
        case "M": out += n == 3 ? String(months[c.month! - 1].prefix(3)) : n > 3 ? months[c.month! - 1] : two(c.month!, n)
        case "d": out += n == 3 ? String(days[c.weekday! - 1].prefix(3)) : n > 3 ? days[c.weekday! - 1] : two(c.day!, n)
        case "H": out += two(hour, n)
        case "h": out += two(hour % 12 == 0 ? 12 : hour % 12, n)
        case "m": out += two(c.minute!, n)
        case "s": out += two(c.second!, n)
        case "f", "F": out += String(String(format: "%09d", c.nanosecond!).prefix(n))
        case "t": out += String((hour < 12 ? "AM" : "PM").prefix(n))
        case "z":
            let z = TimeZone.current.secondsFromGMT(for: d) / 60
            out += (z < 0 ? "-" : "+") + two(abs(z) / 60, n) + (n > 2 ? ":" + two(abs(z) % 60, 2) : "")
        default: out += String(repeating: String(k), count: n)
        }
        i += n
    }
    return out
}

//# parseDate
static func parseDate(_ text: String, _ format: String? = nil) throws -> Date {
    let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let reader = DateFormatter()
    reader.locale = Locale(identifier: "en_US_POSIX")
    reader.isLenient = false
    if let f = format {
        // Swift writes the weekday as E and AM/PM as a.
        reader.dateFormat = f.replacingOccurrences(of: "dddd", with: "EEEE").replacingOccurrences(of: "ddd", with: "EEE").replacingOccurrences(of: "tt", with: "a").replacingOccurrences(of: "f", with: "S").replacingOccurrences(of: "T", with: "'T'")
        if let d = reader.date(from: t) { return d }
    } else {
        let iso = ISO8601DateFormatter()
        if let d = iso.date(from: t) { return d }
        iso.formatOptions.insert(.withFractionalSeconds)
        if let d = iso.date(from: t) { return d }
        for day in ["yyyy-M-d", "M/d/yyyy", "yyyy/M/d", "MMMM d, yyyy", "MMM d, yyyy", "d MMMM yyyy", "d MMM yyyy"] {
            for time in ["", " H:mm", " H:mm:ss", " h:mm a", " h:mm:ss a", "'T'HH:mm", "'T'HH:mm:ss", "'T'HH:mm:ss.SSS"] {
                reader.dateFormat = day + time
                if let d = reader.date(from: t) { return d }
            }
        }
    }
    throw FormatException("String '" + text + "' was not recognized as a valid DateTime.")
}

//# guid
static func guid(_ u: UUID, _ format: String) -> String {
    let t = u.uuidString.lowercased()
    switch format.lowercased() {
    case "n": return t.replacingOccurrences(of: "-", with: "")
    case "b": return "{" + t + "}"
    case "p": return "(" + t + ")"
    default: return t
    }
}

//# parseGuid
static func parseGuid(_ text: String) throws -> UUID {
    var t = text.trimmingCharacters(in: CharacterSet(charactersIn: " {}()"))
    if t.count == 32 {
        let c = Array(t)
        t = [c[0..<8], c[8..<12], c[12..<16], c[16..<20], c[20..<32]].map { String($0) }.joined(separator: "-")
    }
    guard let u = UUID(uuidString: t) else { throw FormatException("Unrecognized Guid format.") }
    return u
}

//## TimeSpan
struct TimeSpan: Hashable, Comparable, Codable, CustomStringConvertible {
    let totalSeconds: Double
    init(_ seconds: Double) { totalSeconds = (seconds * 10_000_000).rounded() / 10_000_000 }
    var totalMilliseconds: Double { return totalSeconds * 1000 }
    private var whole: Int { return Int(totalSeconds.rounded(.towardZero)) }
    var days: Int { return whole / 86400 }
    var hours: Int { return whole / 3600 % 24 }
    var minutes: Int { return whole / 60 % 60 }
    var seconds: Int { return whole % 60 }
    private var ticks: Int { return Int((totalSeconds * 10_000_000).rounded()) }
    var milliseconds: Int { return ticks / 10_000 % 1000 }
    static func < (a: TimeSpan, b: TimeSpan) -> Bool { return a.totalSeconds < b.totalSeconds }
    var description: String {
        let part = abs(ticks % 10_000_000)
        return (totalSeconds < 0 ? "-" : "") + (days != 0 ? "\(abs(days))." : "") + String(format: "%02d:%02d:%02d", abs(hours), abs(minutes), abs(seconds)) + (part > 0 ? String(format: ".%07d", part) : "")
    }
    func text(_ format: String) -> String {
        if format == "c" || format == "" { return description }
        let f = Array(format.hasPrefix("%") ? String(format.dropFirst()) : format)
        var (out, i) = ("", 0)
        while i < f.count {
            if f[i] == "\\" && i + 1 < f.count { out.append(f[i + 1]); i += 2; continue }
            if f[i] == "'", let end = f[(i + 1)...].firstIndex(of: "'") { out += String(f[(i + 1)..<end]); i = end + 1; continue }
            var n = 1
            while i + n < f.count && f[i + n] == f[i] { n += 1 }
            let values: [Character: Int] = ["d": days, "h": hours, "m": minutes, "s": seconds]
            if let v = values[f[i]] { out += String(format: "%0\(n)d", abs(v)) }
            else if f[i] == "f" || f[i] == "F" { out += String(String(format: "%07d", abs(ticks % 10_000_000)).prefix(n)) }
            else { out += String(repeating: String(f[i]), count: n) }
            i += n
        }
        return out
    }
}

//## DayOfWeek
enum DayOfWeek: Int, CSEnum {
    case sunday, monday, tuesday, wednesday, thursday, friday, saturday
    var description: String { return ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][rawValue] }
}

//## Stopwatch
class Stopwatch {
    private var saved = 0.0
    private var since: Double?
    private var now: Double { return ProcessInfo.processInfo.systemUptime }
    var isRunning: Bool { return since != nil }
    var elapsed: TimeSpan { return TimeSpan(saved + (since.map { now - $0 } ?? 0)) }
    func start() { if since == nil { since = now } }
    func stop() { saved = elapsed.totalSeconds; since = nil }
    func reset() { saved = 0; since = nil }
    func restart() { saved = 0; since = now }
    static func startNew() -> Stopwatch { let s = Stopwatch(); s.start(); return s }
}

// ---- files ----

//# fileError
static func fileError(_ path: String, _ error: Error) -> Exception {
    let folder = (path as NSString).deletingLastPathComponent
    if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
    if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
    return IOException(error.localizedDescription)
}

//# readBytes
static func readBytes(_ path: String) throws -> [UInt8] {
    do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
}

//# readText
static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
    let text = CS.decode(try CS.readBytes(path), encoding)
    return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
}

//# readLines
static func readLines(_ path: String) throws -> [String] { return CS.lines(try CS.readText(path)) }

//# lines
static func lines(_ text: String) -> [String] {
    var all = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
    if all.last == "" { all.removeLast() }
    return all
}

//# writeBytes
static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
    do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
}

//# writeText
static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
    try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
}

//# writeLines
static func writeLines(_ path: String, _ lines: [String]) throws { try CS.writeText(path, lines.map { $0 + "\n" }.joined()) }

//# appendText
static func appendText(_ path: String, _ text: String) throws {
    try CS.writeText(path, (CS.fileExists(path) ? try CS.readText(path) : "") + text)
}

//# fileExists
static func fileExists(_ path: String?) -> Bool {
    var folder: ObjCBool = false
    guard let p = path else { return false }
    // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
    let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
    if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
    return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
}

//# folderExists
static func folderExists(_ path: String?) -> Bool {
    var folder: ObjCBool = false
    guard let p = path else { return false }
    return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
}

//# deleteFile
static func deleteFile(_ path: String) throws {
    if !CS.fileExists(path) { return }
    do { try FileManager.default.removeItem(atPath: path) } catch { throw CS.fileError(path, error) }
}

//# copyFile
static func copyFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
    if CS.fileExists(to) && !overwrite { throw IOException("The file '" + to + "' already exists.") }
    try CS.writeBytes(to, try CS.readBytes(from))
}

//# moveFile
static func moveFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
    if CS.fileExists(to) {
        if !overwrite { throw IOException("Cannot create a file when that file already exists.") }
        try CS.deleteFile(to)
    }
    do { try FileManager.default.moveItem(atPath: from, toPath: to) } catch { throw CS.fileError(from, error) }
}

//# fileDate
static func fileDate(_ path: String) throws -> Date {
    do { return try FileManager.default.attributesOfItem(atPath: path)[.modificationDate] as? Date ?? Date.distantPast } catch { throw CS.fileError(path, error) }
}

//# createFolder
static func createFolder(_ path: String) throws {
    do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw IOException(error.localizedDescription) }
}

//# deleteFolder
static func deleteFolder(_ path: String, _ all: Bool) throws {
    if !CS.folderExists(path) { throw DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
    let inside = try FileManager.default.contentsOfDirectory(atPath: path)
    if !all && !inside.isEmpty { throw IOException("The directory is not empty. : '" + path + "'") }
    try FileManager.default.removeItem(atPath: path)
}

//# files
static func files(_ folder: String, _ pattern: String = "*", deep: Bool = false) throws -> [String] {
    if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
    let names = deep ? try FileManager.default.subpathsOfDirectory(atPath: folder) : try FileManager.default.contentsOfDirectory(atPath: folder)
    let wanted = "^" + NSRegularExpression.escapedPattern(for: pattern).replacingOccurrences(of: "\\*", with: ".*").replacingOccurrences(of: "\\?", with: ".") + "$"
    return names.sorted().filter { ($0 as NSString).lastPathComponent.range(of: pattern == "*.*" ? "" : wanted, options: [.regularExpression, .caseInsensitive]) != nil || pattern == "*.*" }
        .map { (folder as NSString).appendingPathComponent($0) }.filter { CS.fileExists($0) }
}

//# folders
static func folders(_ folder: String) throws -> [String] {
    if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
    return try FileManager.default.contentsOfDirectory(atPath: folder).sorted().map { (folder as NSString).appendingPathComponent($0) }.filter { CS.folderExists($0) }
}

//# path
static func path(_ parts: [String]) -> String {
    return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
}

//# fileExtension
static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

//# changeExtension
static func changeExtension(_ path: String, _ new: String) -> String {
    return (path as NSString).deletingPathExtension + (new == "" || new.hasPrefix(".") ? new : "." + new)
}

//# tempFile
static func tempFile() -> String {
    let path = NSTemporaryDirectory() + UUID().uuidString + ".tmp"
    _ = FileManager.default.createFile(atPath: path, contents: nil)
    return path
}

//# folder
static func folder(_ f: SpecialFolder) -> String {
    let place: FileManager.SearchPathDirectory = f == .applicationData || f == .commonApplicationData ? .applicationSupportDirectory : f == .localApplicationData ? .cachesDirectory : .documentDirectory
    let path = NSSearchPathForDirectoriesInDomains(place, .userDomainMask, true)[0]
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

//## SpecialFolder
enum SpecialFolder { case desktop, desktopDirectory, myDocuments, personal, applicationData, localApplicationData, commonApplicationData, myPictures, myMusic, myVideos, userProfile }

//## StreamReader
class StreamReader {
    private var rest: Substring
    init(_ path: String) throws { rest = Substring(try CS.readText(path)) }
    init(text: String) { rest = Substring(text) }
    // A pipe from a program still running: reading waits for more text, as it does from a real process.
    private var open = false
    private let more = NSCondition()
    init(pipe: ()) { rest = ""; open = true }
    /// More text from the program.
    func feed(_ text: String) { more.lock(); rest += text; more.broadcast(); more.unlock() }
    /// The program has ended: nothing more comes.
    func finish() { more.lock(); open = false; more.broadcast(); more.unlock() }
    private static func isEnd(_ c: Character) -> Bool { return c == "\n" || c == "\r\n" || c == "\r" }
    var endOfStream: Bool {
        more.lock(); defer { more.unlock() }
        while open && rest.isEmpty { more.wait() }
        return rest.isEmpty
    }
    func readLine() -> String? {
        more.lock(); defer { more.unlock() }
        while open && !rest.contains(where: StreamReader.isEnd) { more.wait() }
        if rest.isEmpty { return nil }
        guard let end = rest.firstIndex(where: StreamReader.isEnd) else { defer { rest = "" }; return String(rest) }
        defer { rest = rest[rest.index(after: end)...] }
        return String(rest[..<end])
    }
    func readToEnd() -> String {
        more.lock(); defer { more.unlock() }
        while open { more.wait() }
        defer { rest = "" }
        return String(rest)
    }
    func close() { more.lock(); rest = ""; more.unlock() }
}

//## StreamWriter
class StreamWriter {
    private var put: ((String) -> Void)?
    private let save: () -> Void, done: () -> Void
    init(put: @escaping (String) -> Void, save: @escaping () -> Void, done: @escaping () -> Void) { self.put = put; self.save = save; self.done = done }
    convenience init(_ path: String, _ append: Bool = false) throws {
        if !append || !CS.fileExists(path) { try CS.writeText(path, "") }
        let file = FileHandle(forWritingAtPath: path)
        file?.seekToEndOfFile()
        self.init(put: { file?.write(Data($0.utf8)) }, save: { file?.synchronizeFile() }, done: { file?.closeFile() })
    }
    func write(_ text: String) { put?(text) }
    func flush() { if put != nil { save() } }
    func close() { if put != nil { put = nil; done() } }
    deinit { close() }
}

// ---- HTTP ----

//# url
static func url(_ text: String) throws -> URL {
    // A full file path is a file:// address, as new Uri("C:\\...") or new Uri("/...") gives in .NET.
    if text.hasPrefix("/") || text.hasPrefix("\\\\") { return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/")) }
    if text.count > 2, text.dropFirst().hasPrefix(":"), text.first!.isLetter, ["\\", "/"].contains(text[text.index(text.startIndex, offsetBy: 2)]) {
        return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/"))
    }
    guard let u = URL(string: text), u.scheme != nil else { throw FormatException("Invalid URI: The format of the URI could not be determined.") }
    return u
}

//# query
static func query(_ u: URL) -> String { return u.query.map { "?" + $0 } ?? "" }

//# urlEncode
static func urlEncode(_ text: String) -> String {
    return text.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")) ?? text
}

//# urlDecode
static func urlDecode(_ text: String) -> String { return text.removingPercentEncoding ?? text }

//# htmlEncode
static func htmlEncode(_ text: String) -> String {
    return [("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;")].reduce(text) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
}

//## HttpClient
class HttpClient {
    var timeout = TimeSpan(100)
    var baseAddress: URL?
    let headers = HttpHeaders()
    func close() { }
    func getString(_ address: String) async throws -> String { return try await checked(address).readAsString() }
    func getBytes(_ address: String) async throws -> [UInt8] { return try await checked(address).readAsBytes() }
    private func checked(_ address: String) async throws -> HttpContent {
        let answer = try await send("GET", address, nil)
        try answer.ensureSuccessStatusCode()
        return answer.content
    }
    func send(_ method: String, _ address: String, _ content: HttpContent?) async throws -> HttpResponseMessage {
        let request = HttpRequestMessage(method, address)
        request.content = content
        return try await send(request)
    }
    func send(_ message: HttpRequestMessage) async throws -> HttpResponseMessage {
        guard let url = URL(string: message.address, relativeTo: baseAddress), url.host != nil else { throw InvalidOperationException("An invalid request URI was provided.") }
        var request = URLRequest(url: url)
        request.httpMethod = message.method
        request.timeoutInterval = timeout.totalSeconds
        if let c = message.content { request.httpBody = Data(c.bytes); request.setValue(c.type, forHTTPHeaderField: "Content-Type") }
        for (name, value) in headers.all + message.headers.all { request.setValue(value, forHTTPHeaderField: name) }
        do {
            let (data, answer) = try await URLSession.shared.data(for: request)
            return HttpResponseMessage(data, answer as! HTTPURLResponse)
        } catch let e as URLError where e.code == .timedOut || e.code == .cancelled {
            throw OperationCanceledException("The request was canceled due to the configured HttpClient.Timeout of " + CS.str(timeout.totalSeconds) + " seconds elapsing.")
        } catch { throw HttpRequestException(error.localizedDescription) }
    }
}

//## HttpRequestMessage
class HttpRequestMessage {
    let method: String, address: String
    var content: HttpContent?
    let headers = HttpHeaders()
    init(_ method: String, _ address: String) { (self.method, self.address) = (method, address) }
}

//## HttpResponseMessage
class HttpResponseMessage {
    let content: HttpContent, statusCode: HttpStatusCode, headers = HttpHeaders()
    init(_ data: Data, _ answer: HTTPURLResponse) {
        content = HttpContent(bytes: [UInt8](data))
        statusCode = HttpStatusCode(answer.statusCode)
        for (name, value) in answer.allHeaderFields { headers.add("\(name)", "\(value)") }
    }
    var isSuccessStatusCode: Bool { return (200...299).contains(statusCode.rawValue) }
    var reasonPhrase: String { return HTTPURLResponse.localizedString(forStatusCode: statusCode.rawValue).capitalized }
    @discardableResult func ensureSuccessStatusCode() throws -> HttpResponseMessage {
        if isSuccessStatusCode { return self }
        let e = HttpRequestException("Response status code does not indicate success: \(statusCode.rawValue) (\(reasonPhrase)).")
        e.statusCode = statusCode
        throw e
    }
}

//## HttpContent
class HttpContent {
    let bytes: [UInt8], type: String
    init(_ text: String, type: String = "text/plain") { bytes = Array(text.utf8); self.type = type + "; charset=utf-8" }
    init(bytes: [UInt8]) { self.bytes = bytes; type = "application/octet-stream" }
    init<S: Sequence>(form: S) where S.Element == (key: String, value: String) {
        bytes = Array(form.map { CS.urlEncode($0.key) + "=" + CS.urlEncode($0.value) }.joined(separator: "&").utf8)
        type = "application/x-www-form-urlencoded"
    }
    func readAsString() async throws -> String { return String(decoding: bytes, as: UTF8.self) }
    func readAsBytes() async throws -> [UInt8] { return bytes }
}

//## HttpHeaders
class HttpHeaders {
    private(set) var all = [(String, String)]()
    func add(_ name: String, _ value: String) { all.append((name, value)) }
    @discardableResult func tryAdd(_ name: String, _ value: String) -> Bool { add(name, value); return true }
    func contains(_ name: String) -> Bool { return all.contains { $0.0.lowercased() == name.lowercased() } }
    @discardableResult func remove(_ name: String) -> Bool { let found = contains(name); all.removeAll { $0.0.lowercased() == name.lowercased() }; return found }
    func clear() { all = [] }
    var authorization: AuthenticationHeaderValue? {
        didSet { _ = remove("Authorization"); if let a = authorization { add("Authorization", a.description) } }
    }
}

//## AuthenticationHeaderValue
class AuthenticationHeaderValue: CustomStringConvertible {
    let scheme: String, parameter: String?
    init(_ scheme: String, _ parameter: String?) { (self.scheme, self.parameter) = (scheme, parameter) }
    var description: String { return scheme + (parameter.map { " " + $0 } ?? "") }
}

//## HttpStatusCode
struct HttpStatusCode: RawRepresentable, Hashable, CustomStringConvertible {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    init(_ code: Int) { rawValue = code }
    static let ok = HttpStatusCode(200), created = HttpStatusCode(201), accepted = HttpStatusCode(202), noContent = HttpStatusCode(204)
    static let movedPermanently = HttpStatusCode(301), found = HttpStatusCode(302), notModified = HttpStatusCode(304)
    static let badRequest = HttpStatusCode(400), unauthorized = HttpStatusCode(401), forbidden = HttpStatusCode(403), notFound = HttpStatusCode(404)
    static let methodNotAllowed = HttpStatusCode(405), requestTimeout = HttpStatusCode(408), conflict = HttpStatusCode(409), tooManyRequests = HttpStatusCode(429)
    static let internalServerError = HttpStatusCode(500), badGateway = HttpStatusCode(502), serviceUnavailable = HttpStatusCode(503), gatewayTimeout = HttpStatusCode(504)
    var description: String {
        if rawValue == 200 { return "OK" }
        return HTTPURLResponse.localizedString(forStatusCode: rawValue).capitalized.replacingOccurrences(of: " ", with: "")
    }
}

// ---- JSON ----

//# toJson
static func toJson<T: Encodable>(_ value: T, _ options: JsonSerializerOptions?) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = options?.writeIndented == true ? [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes] : [.sortedKeys, .withoutEscapingSlashes]
    encoder.dateEncodingStrategy = .custom { d, e in var c = e.singleValueContainer(); try c.encode(CS.format(d, "s")) }
    if options?.camelCase == true { encoder.keyEncodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: false) } }
    do { return String(decoding: try encoder.encode(value), as: UTF8.self) } catch { throw JsonException("The object could not be written as JSON: \(error)") }
}

//# fromJson
static func fromJson<T: Decodable>(_ text: String, _ type: T.Type, _ options: JsonSerializerOptions?) throws -> T {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { d in try CS.parseDate(try d.singleValueContainer().decode(String.self)) }
    // The keys in the Swift type have the C# names, which usually start with a capital.
    if options?.camelCase == true || options?.propertyNameCaseInsensitive == true { decoder.keyDecodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: true) } }
    do { return try decoder.decode(type, from: Data(text.utf8)) } catch { throw JsonException("The JSON value could not be converted to \(type): \(error)") }
}

//## CSJsonKey
struct CSJsonKey: CodingKey {
    let stringValue: String
    let intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue; intValue = nil }
    init?(intValue: Int) { stringValue = String(intValue); self.intValue = intValue }
    init(_ name: String, upper: Bool) { stringValue = (upper ? name.prefix(1).uppercased() : name.prefix(1).lowercased()) + name.dropFirst(); intValue = nil }
}

//## JsonSerializerOptions
class JsonSerializerOptions {
    var writeIndented = false
    var propertyNameCaseInsensitive = false
    var camelCase = false
}

//## JsonValueKind
enum JsonValueKind: CustomStringConvertible {
    case undefined, object, array, string, number, `true`, `false`, null
    var description: String {
        switch self {
        case .undefined: return "Undefined"
        case .object: return "Object"
        case .array: return "Array"
        case .string: return "String"
        case .number: return "Number"
        case .true: return "True"
        case .false: return "False"
        case .null: return "Null"
        }
    }
}

//## CSJsonProperty
struct CSJsonProperty {
    let name: String, value: CSJson
}

//## CSJson
/// Any JSON value, for JsonDocument and for objects without a class.
indirect enum CSJson: Codable, CustomStringConvertible {
    case null, bool(Bool), number(Double), text(String), array([CSJson]), fields([(key: String, value: CSJson)])

    /// For new { Name = "x" }: a JSON object from any values.
    static func object(_ pairs: [(String, Any?)]) -> CSJson { return .fields(pairs.map { (key: $0.0, value: CSJson.from($0.1)) }) }
    static func from(_ value: Any?) -> CSJson {
        guard let v = CS.plain(value) else { return .null }
        switch v {
        case let j as CSJson: return j
        case let b as Bool: return .bool(b)
        case let s as String: return .text(s)
        case let d as Double: return .number(d)
        case let f as Float: return .number(Double(f))
        case let d as Decimal: return .number(CS.double(d))
        case let i as any BinaryInteger: return .number(Double(i))
        case let e as any CSEnum: return .number(Double(e.rawValue))
        case let d as Date: return .text(CS.format(d, "s"))
        case let list as [Any?]: return .array(list.map { CSJson.from($0) })
        case let d as [String: Any?]: return .fields(d.sorted { $0.key < $1.key }.map { (key: $0.key, value: CSJson.from($0.value)) })
        case let e as any Encodable: return (try? CSJson.parse(try CS.toJson(e, nil))) ?? .null
        default: return .text(CS.str(v))
        }
    }
    static func parse(_ text: String) throws -> CSJson { return try CS.fromJson(text, CSJson.self, nil) }

    init(from decoder: Decoder) throws {
        if let c = try? decoder.container(keyedBy: CSJsonKey.self) {
            self = .fields(try c.allKeys.sorted { $0.stringValue < $1.stringValue }.map { (key: $0.stringValue, value: try c.decode(CSJson.self, forKey: $0)) })
            return
        }
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let b = try? c.decode(Bool.self) { self = .bool(b) }
        else if let n = try? c.decode(Double.self) { self = .number(n) }
        else if let s = try? c.decode(String.self) { self = .text(s) }
        else { self = .array(try c.decode([CSJson].self)) }
    }
    func encode(to encoder: Encoder) throws {
        if case .fields(let f) = self {
            var c = encoder.container(keyedBy: CSJsonKey.self)
            for (key, value) in f { try c.encode(value, forKey: CSJsonKey(stringValue: key)!) }
            return
        }
        var c = encoder.singleValueContainer()
        switch self {
        case .bool(let b): try c.encode(b)
        case .number(let n): if let i = Int(exactly: n) { try c.encode(i) } else { try c.encode(n) }
        case .text(let s): try c.encode(s)
        case .array(let a): try c.encode(a)
        default: try c.encodeNil()
        }
    }

    var valueKind: JsonValueKind {
        switch self {
        case .null: return .null
        case .bool(let b): return b ? .true : .false
        case .number: return .number
        case .text: return .string
        case .array: return .array
        case .fields: return .object
        }
    }
    private func wrong(_ wanted: String) -> Exception { return InvalidOperationException("The requested operation requires an element of type '" + wanted + "', but the target element has type '" + valueKind.description + "'.") }
    func property(_ name: String) -> CSJson? { if case .fields(let f) = self { return f.first { $0.key == name }?.value }; return nil }
    func getProperty(_ name: String) throws -> CSJson {
        guard case .fields = self else { throw wrong("Object") }
        guard let v = property(name) else { throw KeyNotFoundException("The given key '" + name + "' was not present in the dictionary.") }
        return v
    }
    func tryGetProperty(_ name: String, _ value: inout CSJson) -> Bool {
        guard let v = property(name) else { return false }
        value = v
        return true
    }
    func getString() throws -> String? {
        if case .null = self { return nil }
        if case .text(let s) = self { return s }
        throw wrong("String")
    }
    func getDouble() throws -> Double { if case .number(let n) = self { return n }; throw wrong("Number") }
    func getInt() throws -> Int {
        guard let i = Int(exactly: try getDouble()) else { throw FormatException("The number is not a whole number.") }
        return i
    }
    func getBoolean() throws -> Bool { if case .bool(let b) = self { return b }; throw wrong("Boolean") }
    func enumerateArray() throws -> [CSJson] { if case .array(let a) = self { return a }; throw wrong("Array") }
    func enumerateObject() throws -> [CSJsonProperty] { if case .fields(let f) = self { return f.map { CSJsonProperty(name: $0.key, value: $0.value) } }; throw wrong("Object") }
    var description: String {
        if case .text(let s) = self { return s }
        if case .null = self { return "" }
        if case .bool(let b) = self { return b ? "True" : "False" }
        return (try? CS.toJson(self, nil)) ?? ""
    }
}

// ---- tasks ----

//# later
static func later<T>(_ work: @escaping () throws -> T) async throws -> T { return try await Task.detached { try work() }.value }

//# delay
static func delay(_ milliseconds: Int, _ token: CancellationToken) async throws {
    let end = Date().addingTimeInterval(Double(milliseconds) / 1000)
    while Date() < end {
        try token.throwIfCancellationRequested()
        try await Task.sleep(nanoseconds: UInt64(Swift.max(0, Swift.min(0.05, end.timeIntervalSinceNow)) * 1_000_000_000))
    }
    try token.throwIfCancellationRequested()
}

//# whenAll
static func whenAll<T>(_ tasks: [Task<T, Error>]) async throws -> [T] {
    var results = [T]()
    for task in tasks { results.append(try await task.value) }
    return results
}
static func whenAll(_ tasks: [Task<Void, Error>]) async throws { for task in tasks { try await task.value } }

//# quiet
static func quiet(_ work: @escaping () throws -> Void) -> () -> Void { return { try! work() } }

//## CancellationTokenSource
class CancellationTokenSource: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    init() { }
    init(milliseconds: Int) { cancelAfter(milliseconds) }
    var isCancellationRequested: Bool { lock.lock(); defer { lock.unlock() }; return stopped }
    var token: CancellationToken { return CancellationToken(self) }
    func cancel() { lock.lock(); stopped = true; lock.unlock() }
    func cancelAfter(_ milliseconds: Int) { DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(milliseconds)) { self.cancel() } }
}

//## CancellationToken
struct CancellationToken: Sendable {
    private let source: CancellationTokenSource?
    init(_ source: CancellationTokenSource? = nil) { self.source = source }
    var isCancellationRequested: Bool { return source?.isCancellationRequested ?? false }
    func throwIfCancellationRequested() throws { if isCancellationRequested { throw OperationCanceledException() } }
}

//# inputLine
/// What the user types. In an iPhone project App.swift has its own readLine, with a box on the screen.
static func inputLine() -> String? { return readLine() }

//# inputKey
static func inputKey() -> ConsoleKeyInfo { return ConsoleKeyInfo(keyChar: CS.inputLine()?.unicodeScalars.first ?? "\r") }

//## ConsoleKeyInfo
struct ConsoleKeyInfo {
    let keyChar: Unicode.Scalar
}
