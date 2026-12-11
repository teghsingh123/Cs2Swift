// Stand-ins for parts of Windows that iPhones do not have: the registry, other programs, WMI and some thread tools.
// They behave like the Windows parts where a phone can, and fail with a clear message where it cannot.

//## CSDynamic
/// An object whose properties and methods can be found by name while the app runs, as PowerShell does with .NET objects.
/// Names arrive in lower case.
protocol CSDynamic: AnyObject {
    /// nil: there is no such property. .some(nil): the property is null.
    func csGet(_ name: String) -> Any??
    /// false: there is no such property, or it cannot be changed.
    func csSet(_ name: String, _ value: Any?) throws -> Bool
    /// nil: there is no such method.
    func csCall(_ name: String, _ args: [Any?]) throws -> Any??
    /// The names of the properties worth showing.
    var csNames: [String] { get }
}
extension CSDynamic {
    func csSet(_ name: String, _ value: Any?) throws -> Bool { return false }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? { return nil }
    var csNames: [String] { return [] }
}

//## CSStatic
/// A type whose static methods can be called by name.
protocol CSStatic {
    static func csCallStatic(_ name: String, _ args: [Any?]) throws -> Any??
    static func csGetStatic(_ name: String) -> Any??
}
extension CSStatic {
    static func csGetStatic(_ name: String) -> Any?? { return nil }
}

// ---- the registry ----

//## RegistryValueKind
enum RegistryValueKind: Int, CSEnum {
    case none = -1, unknown = 0, string = 1, expandString = 2, binary = 3, dWord = 4, multiString = 7, qWord = 11
    var description: String {
        switch self { case .none: return "None"; case .unknown: return "Unknown"; case .string: return "String"; case .expandString: return "ExpandString"; case .binary: return "Binary"; case .dWord: return "DWord"; case .multiString: return "MultiString"; case .qWord: return "QWord" }
    }
}

//## RegistryKey
/// The registry of Windows, kept in the settings of this app (UserDefaults). It starts empty: the keys of Windows itself are not there.
final class RegistryKey: CSDynamic, CustomStringConvertible {
    static let currentUser = RegistryKey("HKEY_CURRENT_USER")
    static let localMachine = RegistryKey("HKEY_LOCAL_MACHINE")
    static let classesRoot = RegistryKey("HKEY_CLASSES_ROOT")
    static let users = RegistryKey("HKEY_USERS")
    static let currentConfig = RegistryKey("HKEY_CURRENT_CONFIG")
    private static let roots = ["hkey_current_user", "hkey_local_machine", "hkey_classes_root", "hkey_users", "hkey_current_config"]
    private static let lock = NSLock()
    private static let place = "CSRegistry"

    let name: String
    private let writable: Bool
    init(_ name: String, writable: Bool = true) { self.name = name; self.writable = writable }
    var description: String { return name }

    /// Every key: its path in lower case -> "": its name as written, "v:name": [value, kind, name as written].
    private static var store: [String: [String: Any]] {
        get { return UserDefaults.standard.dictionary(forKey: place) as? [String: [String: Any]] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: place) }
    }
    private var key: String { return name.lowercased() }
    private func child(_ sub: String) -> String { let s = sub.trimmingCharacters(in: CharacterSet(charactersIn: "\\/")).replacingOccurrences(of: "/", with: "\\"); return s == "" ? name : name + "\\" + s }
    private static func exists(_ path: String) -> Bool { let k = path.lowercased(); return roots.contains(k) || store[k] != nil }
    private func node() -> [String: Any] { return RegistryKey.store[key] ?? ["": name] }
    private func save(_ n: [String: Any]) throws {
        if !writable { throw UnauthorizedAccessException("Cannot write to the registry key " + name + ".") }
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store; all[key] = n; RegistryKey.store = all
    }

    func openSubKey(_ sub: String, _ write: Bool = false) -> RegistryKey? {
        let path = child(sub)
        return RegistryKey.exists(path) ? RegistryKey(path, writable: write) : nil
    }
    func createSubKey(_ sub: String, _ write: Bool = true) -> RegistryKey {
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store, path = name
        for part in sub.split(whereSeparator: { $0 == "\\" || $0 == "/" }) {
            path += "\\" + part
            if all[path.lowercased()] == nil && !RegistryKey.roots.contains(path.lowercased()) { all[path.lowercased()] = ["": path] }
        }
        RegistryKey.store = all
        return RegistryKey(path, writable: true)
    }
    func getSubKeyNames() -> [String] {
        let start = key + "\\"
        return RegistryKey.store.compactMap { k, v -> String? in
            guard k.hasPrefix(start), !k.dropFirst(start.count).contains("\\") else { return nil }
            return (v[""] as? String).map { String($0.split(separator: "\\").last ?? "") }
        }.sorted { $0.lowercased() < $1.lowercased() }
    }
    func getValueNames() -> [String] { return node().compactMap { k, v in k.hasPrefix("v:") ? (v as? [Any])?[2] as? String : nil }.sorted { $0.lowercased() < $1.lowercased() } }
    func getValue(_ n: String?, _ otherwise: Any? = nil) -> Any? {
        guard let entry = node()["v:" + (n ?? "").lowercased()] as? [Any] else { return otherwise }
        if let d = entry[0] as? Data { return [UInt8](d) }
        return entry[0]
    }
    func getValueKind(_ n: String?) throws -> RegistryValueKind {
        guard let entry = node()["v:" + (n ?? "").lowercased()] as? [Any] else { throw IOException("The value " + (n ?? "") + " does not exist.") }
        return RegistryValueKind(rawValue: entry[1] as? Int ?? 0) ?? .unknown
    }
    func setValue(_ n: String?, _ value: Any?, _ kind: RegistryValueKind = .unknown) throws {
        var v: Any = CS.str(value), k = kind
        switch CS.plain(value) {
        case let x as Int: v = x; if k == .unknown { k = .dWord }
        case let x as Int64: v = Int(x); if k == .unknown { k = .qWord }
        case let x as [UInt8]: v = Data(x); if k == .unknown { k = .binary }
        case let x as [String]: v = x; if k == .unknown { k = .multiString }
        case let x as [Any]: v = x.map { CS.str($0) }; if k == .unknown { k = .multiString }
        default: if k == .unknown { k = .string }
        }
        var n2 = node(); n2["v:" + (n ?? "").lowercased()] = [v, k.rawValue, n ?? ""]; try save(n2)
    }
    func deleteValue(_ n: String, _ mustExist: Bool = true) throws {
        var n2 = node()
        if n2.removeValue(forKey: "v:" + n.lowercased()) == nil { if mustExist { throw ArgumentException("The value " + n + " does not exist.") }; return }
        try save(n2)
    }
    func deleteSubKey(_ sub: String, _ mustExist: Bool = true) throws {
        guard let k = openSubKey(sub, true) else { if mustExist { throw ArgumentException("The key " + sub + " does not exist.") }; return }
        if k.subKeyCount > 0 { throw InvalidOperationException("The key " + k.name + " has subkeys. Use DeleteSubKeyTree.") }
        try deleteSubKeyTree(sub, mustExist)
    }
    func deleteSubKeyTree(_ sub: String, _ mustExist: Bool = true) throws {
        if !writable { throw UnauthorizedAccessException("Cannot write to the registry key " + name + ".") }
        let path = child(sub).lowercased()
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store
        if all[path] == nil { if mustExist { throw ArgumentException("The key " + sub + " does not exist.") }; return }
        for k in all.keys where k == path || k.hasPrefix(path + "\\") { all.removeValue(forKey: k) }
        RegistryKey.store = all
    }
    var subKeyCount: Int { return getSubKeyNames().count }
    var valueCount: Int { return getValueNames().count }
    func close() { }
    func flush() { }

    func csGet(_ n: String) -> Any?? {
        switch n {
        case "name": return .some(name)
        case "subkeycount": return .some(subKeyCount)
        case "valuecount": return .some(valueCount)
        default: return nil
        }
    }
    func csCall(_ n: String, _ args: [Any?]) throws -> Any?? {
        let a = args.map { CS.str($0) }
        switch (n, args.count) {
        case ("getsubkeynames", 0): return .some(getSubKeyNames())
        case ("getvaluenames", 0): return .some(getValueNames())
        case ("getvalue", 1): return .some(getValue(a[0]))
        case ("getvalue", 2): return .some(getValue(a[0], args[1]))
        case ("setvalue", 2): try setValue(a[0], args[1]); return .some(nil)
        case ("opensubkey", _): return .some(openSubKey(a[0], args.count > 1 && args[1] as? Bool == true))
        case ("createsubkey", _): return .some(createSubKey(a[0]))
        case ("deletevalue", _): try deleteValue(a[0], false); return .some(nil)
        case ("deletesubkeytree", _): try deleteSubKeyTree(a[0], false); return .some(nil)
        case ("close", 0), ("dispose", 0): return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Name", "SubKeyCount", "ValueCount"] }
}

// ---- other programs ----

//## ProcessWindowStyle
enum ProcessWindowStyle { case normal, hidden, minimized, maximized }

//## ProcessStartInfo
final class ProcessStartInfo {
    var fileName = "", arguments = "", workingDirectory = "", verb = "", userName = ""
    var useShellExecute = false, createNoWindow = false, redirectStandardOutput = false, redirectStandardError = false, redirectStandardInput = false, errorDialog = false, loadUserProfile = false
    var standardOutputEncoding: String.Encoding? = nil, standardErrorEncoding: String.Encoding? = nil, standardInputEncoding: String.Encoding? = nil
    var windowStyle = ProcessWindowStyle.normal
    var argumentList = [String]()
    var environment = [String: String]()
    init(_ fileName: String = "", _ arguments: String = "") { self.fileName = fileName; self.arguments = arguments }
}

//## DataReceivedEventArgs
class DataReceivedEventArgs: EventArgs {
    let data: String?
    init(_ data: String?) { self.data = data }
}

//## FileVersionInfo
/// What Windows reads from a program file; on the phone it comes from the app itself.
final class FileVersionInfo: CSDynamic {
    let fileName: String
    init(_ fileName: String) { self.fileName = fileName }
    static func getVersionInfo(_ fileName: String) -> FileVersionInfo { return FileVersionInfo(fileName) }
    private func info(_ key: String) -> String { return Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "" }
    var companyName: String { return "" }
    var fileDescription: String { return info("CFBundleDisplayName") == "" ? info("CFBundleName") : info("CFBundleDisplayName") }
    var productName: String { return info("CFBundleName") }
    var fileVersion: String { return info("CFBundleVersion") }
    var productVersion: String { return info("CFBundleShortVersionString") }
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "filename": return .some(fileName)
        case "companyname": return .some(companyName)
        case "filedescription": return .some(fileDescription)
        case "productname": return .some(productName)
        case "fileversion": return .some(fileVersion)
        case "productversion": return .some(productVersion)
        default: return nil
        }
    }
    var csNames: [String] { return ["FileName", "FileVersion", "ProductVersion", "ProductName", "FileDescription"] }
}

//## ProcessModule
final class ProcessModule {
    let fileName: String, moduleName: String
    init(_ fileName: String) { self.fileName = fileName; moduleName = (fileName as NSString).lastPathComponent }
    var fileVersionInfo: FileVersionInfo { return FileVersionInfo(fileName) }
}

//## CSPrograms
/// The few programs an iPhone app can still "run": they are done inside the app.
enum CSPrograms {
    /// Programs that work. Everything else fails with a clear message.
    static func knows(_ name: String) -> Bool {
        let n = ((name as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        return ["curl", "cmd", "where", "hostname", "whoami", "yt-dlp", "yt-dlp_x86", "ffmpeg"].contains(n) || isAddress(name) || CSDevTools.isBrowser(name)
    }
    static func isAddress(_ s: String) -> Bool { return s.range(of: "^(https?|mailto|tel|sms|maps|file):", options: [.regularExpression, .caseInsensitive]) != nil }

    /// Splits a Windows command line into its arguments.
    static func words(_ line: String) -> [String] {
        var all = [String](), cur = "", quoted = false, any = false
        for c in line {
            if c == "\"" { quoted.toggle(); any = true }
            else if c == " " && !quoted { if any || cur != "" { all.append(cur) }; cur = ""; any = false }
            else { cur.append(c) }
        }
        if any || cur != "" { all.append(cur) }
        return all
    }

    /// Runs a program and gives its output, its errors and its exit code.
    /// yt-dlp and ffmpeg run a long time, and write their progress line by line while they do.
    static func isLong(_ file: String) -> Bool {
        return ["yt-dlp", "yt-dlp_x86", "ffmpeg"].contains(((file.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased())
    }
    static func run(_ file: String, _ args: [String], _ input: String, onLine: ((String) -> Void)? = nil) throws -> (out: String, err: String, code: Int) {
        let r = try inside(file, args, input, onLine)
        if r.code != 0 { failed(file, args, r) }
        return r
    }
    /// A program that fails also writes why to programs.txt in Documents (File Sharing): a program that hides its errors still leaves them there.
    private static func failed(_ file: String, _ args: [String], _ r: (out: String, err: String, code: Int)) {
        guard let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let log = folder.appendingPathComponent("programs.txt")
        let text = "--- " + ISO8601DateFormatter().string(from: Date()) + "  " + file + " " + args.joined(separator: " ") + "\nexit code " + String(r.code) + "\n" + r.err + (r.err.hasSuffix("\n") || r.err.isEmpty ? "" : "\n") + String(r.out.suffix(2000)) + "\n"
        if !FileManager.default.fileExists(atPath: log.path) { FileManager.default.createFile(atPath: log.path, contents: nil) }
        if let h = try? FileHandle(forWritingTo: log) { h.seekToEndOfFile(); h.write(Data(text.utf8)); try? h.close() }
    }
    private static func inside(_ file: String, _ args: [String], _ input: String, _ onLine: ((String) -> Void)?) throws -> (out: String, err: String, code: Int) {
        let n = ((file as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        if isAddress(file) { open(file); return ("", "", 0) }
        switch n {
        case "curl": return try curl(args)
        // Downloads a stream and saves it as MP4, inside the app (see CSMediaDownload).
        case "yt-dlp", "yt-dlp_x86": return CSMediaDownload.ytDlp(args, onLine: onLine)
        case "ffmpeg": return CSMediaDownload.ffmpeg(args, onLine: onLine)
        case "hostname": return (ProcessInfo.processInfo.hostName + "\n", "", 0)
        case "whoami": return (NSUserName() + "\n", "", 0)
        case "where": return ("", "INFO: Could not find files for the given pattern(s).\n", 1)
        case "cmd":
            var a = args
            if let first = a.first, first.lowercased() == "/c" || first.lowercased() == "/k" { a.removeFirst() }
            guard let command = a.first?.lowercased() else { return ("", "", 0) }
            a.removeFirst()
            switch command {
            case "echo": return (a.joined(separator: " ") + "\n", "", 0)
            case "mklink":
                let options = a.filter { $0.hasPrefix("/") }.map { $0.lowercased() }, paths = a.filter { !$0.hasPrefix("/") }
                guard paths.count == 2 else { return ("", "The syntax of the command is incorrect.\n", 1) }
                do {
                    if options.contains("/h") { try FileManager.default.linkItem(atPath: paths[1], toPath: paths[0]) }
                    else { try FileManager.default.createSymbolicLink(atPath: paths[0], withDestinationPath: paths[1]) }
                    return ("symbolic link created for " + paths[0] + " <<===>> " + paths[1] + "\n", "", 0)
                } catch { return ("", error.localizedDescription + "\n", 1) }
            default: return ("", "'" + command + "' cannot run on an iPhone.\n", 1)
            }
        default:
            throw CSOtherException("An iPhone app cannot start other programs, so \"" + file + "\" did not run. Do the work in the app itself.")
        }
    }

    /// Opens a web page, a mail address or a file in the app that shows it.
    static func open(_ address: String) {
        #if canImport(UIKit)
        guard let url = URL(string: address) ?? URL(string: address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else { return }
        DispatchQueue.main.async { CSApplication.open(url) }
        #endif
    }

    /// curl, done with URLSession: -X, -H, -d, --data-raw, --data-binary, -o, -A, -u, -I, -i, -L, -s, -k, -m and the address.
    static func curl(_ args: [String]) throws -> (out: String, err: String, code: Int) {
        var method: String? = nil, headers = [(String, String)](), body: Data? = nil, output: String? = nil, address: String? = nil
        var writeOut: String? = nil
        var head = false, include = false, fail = false, timeout = 60.0, i = 0
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            switch a {
            case "-X", "--request": method = next()
            case "-H", "--header":
                let h = next()
                if let c = h.firstIndex(of: ":") { headers.append((String(h[..<c]).trimmingCharacters(in: .whitespaces), String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces))) }
            case "-d", "--data", "--data-raw", "--data-binary", "--data-ascii", "--json":
                let d = next()
                if a == "--json" { headers.append(("Content-Type", "application/json")) }
                if d.hasPrefix("@") && a != "--data-raw" { body = FileManager.default.contents(atPath: String(d.dropFirst())) } else { body = Data(d.utf8) }
            case "-o", "--output": output = next()
            case "-A", "--user-agent": headers.append(("User-Agent", next()))
            case "-e", "--referer": headers.append(("Referer", next()))
            case "-b", "--cookie": headers.append(("Cookie", next()))
            case "-u", "--user": headers.append(("Authorization", "Basic " + Data(next().utf8).base64EncodedString()))
            case "-m", "--max-time", "--connect-timeout": timeout = Double(next()) ?? timeout
            case "-I", "--head": head = true
            case "-i", "--include": include = true
            case "-f", "--fail", "--fail-with-body": fail = true
            // --doh-url: an app uses the DNS of the phone; iOS has no per-request DNS over HTTPS.
            case "-w", "--write-out": writeOut = next()
            case "--retry", "--retry-delay", "--retry-max-time", "-x", "--proxy", "-r", "--range", "--doh-url", "--resolve", "--connect-to", "--interface",
                 "--cacert", "-E", "--cert", "--key", "-c", "--cookie-jar", "--limit-rate", "--max-redirs", "-T", "--upload-file", "-F", "--form": _ = next()
            default: if !a.hasPrefix("-") { address = a }
            }
            i += 1
        }
        guard let text = address, let url = URL(string: text.contains("://") ? text : "http://" + text) else { return ("", "curl: no URL specified\n", 2) }
        let started = Date()
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method ?? (head ? "HEAD" : body != nil ? "POST" : "GET")
        if body != nil && !headers.contains(where: { $0.0.lowercased() == "content-type" }) { request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type") }
        for (k, v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        request.httpBody = body
        let done = DispatchSemaphore(value: 0)
        let box = CSBox<(Data?, URLResponse?, Error?)>((nil, nil, nil))
        URLSession.shared.dataTask(with: request) { d, r, e in box.value = (d, r, e); done.signal() }.resume()
        done.wait()
        let data = box.value.0 ?? Data()
        // -w: printed after the body, also when the request failed, as curl does.
        func written() -> String {
            guard let w = writeOut else { return "" }
            let h = box.value.1 as? HTTPURLResponse
            let code = h.map { String($0.statusCode) } ?? "000"
            let vars: [String: String] = ["http_code": code, "response_code": code, "url_effective": h?.url?.absoluteString ?? url.absoluteString,
                                          "content_type": h?.mimeType ?? "", "size_download": String(data.count), "time_total": String(format: "%.6f", Date().timeIntervalSince(started)),
                                          "remote_ip": "", "redirect_url": "", "num_redirects": "0", "scheme": url.scheme?.uppercased() ?? ""]
            var out = w.replacingOccurrences(of: "\\n", with: "\n").replacingOccurrences(of: "\\r", with: "\r").replacingOccurrences(of: "\\t", with: "\t")
            for (k, v) in vars { out = out.replacingOccurrences(of: "%{" + k + "}", with: v) }
            return out
        }
        if let e = box.value.2 { return (written(), "curl: " + e.localizedDescription + "\n", 6) }
        if fail, let h = box.value.1 as? HTTPURLResponse, h.statusCode >= 400 { return (written(), "curl: (22) The requested URL returned error: " + String(h.statusCode) + "\n", 22) }
        var top = ""
        if let h = box.value.1 as? HTTPURLResponse, head || include {
            top = "HTTP/1.1 " + String(h.statusCode) + "\r\n" + h.allHeaderFields.map { CS.str($0.key) + ": " + CS.str($0.value) }.joined(separator: "\r\n") + "\r\n\r\n"
        }
        if let o = output { do { try data.write(to: URL(fileURLWithPath: o)) } catch { return ("", "curl: (23) " + error.localizedDescription + "\n", 23) }; return (top + written(), "", 0) }
        return (top + (String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)) + written(), "", 0)
    }
}

//## CSApplication
#if canImport(UIKit)
import UIKit
enum CSApplication {
    static func open(_ url: URL) { UIApplication.shared.open(url) }
    /// false keeps the screen on.
    static func idle(_ allowed: Bool) { UIApplication.shared.isIdleTimerDisabled = !allowed }
}
#endif

//## CSBox
/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}

//## CSProcess
/// A program. An iPhone app is the only program it can see; a few others are done inside the app (see CSPrograms).
final class CSProcess: CSDynamic {
    static let current = CSProcess(Int(ProcessInfo.processInfo.processIdentifier), ProcessInfo.processInfo.processName)
    var startInfo = ProcessStartInfo()
    let id: Int
    var processName: String
    var exitCode = 0
    private(set) var hasExited = false
    var enableRaisingEvents = false
    var standardOutput = StreamReader(text: "")
    var standardError = StreamReader(text: "")
    private var input = "", out = "", err = ""
    lazy var standardInput = StreamWriter(put: { [unowned self] in self.input += $0 }, save: { }, done: { })
    var outputDataReceived = [(Any?, DataReceivedEventArgs) throws -> Void]()
    var errorDataReceived = [(Any?, DataReceivedEventArgs) throws -> Void]()
    var exited = [EventHandler]()
    let startTime = Date()

    init(_ id: Int, _ name: String) { self.id = id; processName = name }
    convenience init() { self.init(0, "") }

    static func getCurrentProcess() -> CSProcess { return current }
    static func getProcesses() -> [CSProcess] { return [current] }
    static func getProcessesByName(_ name: String) -> [CSProcess] { return name.lowercased() == current.processName.lowercased() ? [current] : [] }
    static func getProcessById(_ id: Int) throws -> CSProcess {
        if id == current.id { return current }
        throw ArgumentException("Process with an Id of " + String(id) + " is not running.")
    }
    @discardableResult static func start(_ info: ProcessStartInfo) throws -> CSProcess { let p = CSProcess(); p.startInfo = info; _ = try p.start(); return p }
    @discardableResult static func start(_ file: String, _ arguments: String = "") throws -> CSProcess { return try start(ProcessStartInfo(file, arguments)) }

    /// The in-app browser that stands in for Chrome or Edge, while it runs.
    private var browser: AnyObject?

    /// Runs the program to the end at once; the output waits to be read.
    func start() throws -> Bool {
        let args = startInfo.argumentList.isEmpty ? CSPrograms.words(startInfo.arguments) : startInfo.argumentList
        processName = ((startInfo.fileName.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension
        // chrome.exe and msedge.exe: a hidden browser in the app, controlled through DevTools like the real one.
        if CSDevTools.isBrowser(startInfo.fileName) {
            browser = try CSDevTools.launch(args)
            hasExited = false
            return true
        }
        if startInfo.redirectStandardInput && input == "" { }
        // yt-dlp and ffmpeg with their output read: they run beside the app, and each line can be read as it comes,
        // so a progress bar moves while they download.
        if startInfo.redirectStandardOutput && CSPrograms.isLong(startInfo.fileName) {
            let o = StreamReader(pipe: ()), e = StreamReader(pipe: ())
            standardOutput = o
            standardError = startInfo.redirectStandardError ? e : StreamReader(text: "")
            hasExited = false
            let file = startInfo.fileName, given = input, showErrors = startInfo.redirectStandardError, done = DispatchSemaphore(value: 0)
            ended = done
            Thread.detachNewThread { [self] in
                var r: (out: String, err: String, code: Int)
                do { r = try CSPrograms.run(file, args, given, onLine: { o.feed($0 + "\n") }) }
                catch { r = ("", CS.exception(error).message + "\n", 1) }
                self.out = r.out; self.err = r.err
                if showErrors { e.feed(r.err) } else if r.err != "" { print(r.err, terminator: "") }
                self.exitCode = r.code
                self.hasExited = true
                o.finish(); e.finish()
                done.signal()
                for h in self.exited { try? h(self, EventArgs()) }
            }
            return true
        }
        let r = try CSPrograms.run(startInfo.fileName, args, input)
        (out, err, exitCode) = r
        if !startInfo.redirectStandardOutput { if r.out != "" { print(r.out, terminator: "") } }
        if !startInfo.redirectStandardError { if r.err != "" { print(r.err, terminator: "") } }
        standardOutput = StreamReader(text: startInfo.redirectStandardOutput ? r.out : "")
        standardError = StreamReader(text: startInfo.redirectStandardError ? r.err : "")
        hasExited = true
        for h in exited { try h(self, EventArgs()) }
        return true
    }
    private func lines(_ text: String) -> [String] { var l = text.components(separatedBy: "\n").map { $0.hasSuffix("\r") ? String($0.dropLast()) : $0 }; if l.last == "" { l.removeLast() }; return l }
    /// Set while yt-dlp or ffmpeg runs beside the app: signalled when it ends.
    private var ended: DispatchSemaphore?
    func beginOutputReadLine() throws {
        if ended != nil { read(standardOutput, outputDataReceived); return }
        for l in lines(out) { for h in outputDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in outputDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    func beginErrorReadLine() throws {
        if ended != nil { read(standardError, errorDataReceived); return }
        for l in lines(err) { for h in errorDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in errorDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    /// Raises the event for each line while the program runs, then once with null at the end.
    private func read(_ from: StreamReader, _ handlers: [(Any?, DataReceivedEventArgs) throws -> Void]) {
        Thread.detachNewThread { [self] in
            while let l = from.readLine() { for h in handlers { try? h(self, DataReceivedEventArgs(l)) } }
            for h in handlers { try? h(self, DataReceivedEventArgs(nil)) }
        }
    }
    func waitForExit() { if let d = ended { d.wait(); d.signal() } }
    func waitForExit(_ milliseconds: Int) -> Bool {
        guard let d = ended else { return true }
        if d.wait(timeout: .now() + .milliseconds(max(0, milliseconds))) == .timedOut { return false }
        d.signal(); return true
    }
    func kill() throws {
        if self === CSProcess.current { throw InvalidOperationException("An iPhone app cannot end itself.") }
        #if canImport(WebKit)
        (browser as? CSBrowser)?.close()
        #endif
        if browser != nil { browser = nil; hasExited = true; exitCode = -1 }
    }
    func kill(_ entireProcessTree: Bool) throws { try kill() }
    func close() { }
    func refresh() { }
    var responding: Bool { return true }
    var mainWindowTitle: String { return "" }
    var mainModule: ProcessModule { return ProcessModule(Bundle.main.executablePath ?? processName) }
    var workingSet64: Int { return CSProcess.memory() }
    var privateMemorySize64: Int { return CSProcess.memory() }
    var pagedMemorySize64: Int { return CSProcess.memory() }
    var virtualMemorySize64: Int { return CSProcess.memory() }
    var nonpagedSystemMemorySize64: Int { return 0 }
    var handleCount: Int { return 0 }
    var totalProcessorTime: TimeSpan { return TimeSpan(Double(clock()) / Double(CLOCKS_PER_SEC)) }
    var threads: [Any] { return [] }
    /// The memory the app uses, in bytes.
    static func memory() -> Int {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<natural_t>.size)
        let ok = withUnsafeMutablePointer(to: &info) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count) } }
        return ok == KERN_SUCCESS ? Int(info.resident_size) : 0
    }

    func csGet(_ n: String) -> Any?? {
        switch n {
        case "id": return .some(id)
        case "processname", "name": return .some(processName)
        case "exitcode": return .some(exitCode)
        case "hasexited": return .some(hasExited)
        case "starttime": return .some(startTime)
        case "workingset64", "workingset", "ws", "privatememorysize64", "pagedmemorysize64", "pm", "virtualmemorysize64", "vm": return .some(workingSet64)
        case "nonpagedsystemmemorysize64", "npm", "handlecount", "handles": return .some(0)
        case "totalprocessortime": return .some(totalProcessorTime)
        case "cpu": return .some(totalProcessorTime.totalSeconds)
        case "mainmodule": return .some(mainModule)
        case "path": return .some(mainModule.fileName)
        case "mainwindowtitle": return .some(mainWindowTitle)
        case "responding": return .some(true)
        case "standardoutput": return .some(standardOutput)
        case "standarderror": return .some(standardError)
        case "startinfo": return .some(startInfo)
        default: return nil
        }
    }
    func csCall(_ n: String, _ args: [Any?]) throws -> Any?? {
        switch n {
        case "waitforexit" where browser != nil: return .some(args.isEmpty ? nil : false)
        case "waitforexit": return .some(args.isEmpty ? nil : true)
        case "kill": try kill(); return .some(nil)
        case "refresh", "close", "dispose": return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Handles", "WS", "CPU", "Id", "ProcessName"] }
}

// ---- WMI ----

//## CimType
enum CimType { case none, sInt8, uInt8, sInt16, uInt16, sInt32, uInt32, sInt64, uInt64, real32, real64, boolean, string, dateTime, reference, char16, object }

//## PropertyData
final class PropertyData {
    let name: String, value: Any?
    init(_ name: String, _ value: Any?) { self.name = name; self.value = value }
    var type: CimType {
        switch value {
        case is Date: return .dateTime
        case is Int: return .sInt64
        case is Double: return .real64
        case is Bool: return .boolean
        default: return .string
        }
    }
}

//## ManagementObject
final class ManagementObject: CSDynamic {
    let className: String
    let properties: [PropertyData]
    init(_ className: String, _ properties: [PropertyData]) { self.className = className; self.properties = properties }
    var path: String { return "\\\\" + ProcessInfo.processInfo.hostName + "\\root\\cimv2:" + className }
    subscript(_ name: String) -> Any? { return properties.first { $0.name.lowercased() == name.lowercased() }?.value }
    func csGet(_ n: String) -> Any?? { if let p = properties.first(where: { $0.name.lowercased() == n }) { return .some(p.value) }; return nil }
    var csNames: [String] { return properties.map { $0.name } }
    func dispose() { }
}

//## ManagementObjectSearcher
/// WMI, answered with facts about the phone. Win32_OperatingSystem, Win32_ComputerSystem, Win32_Processor and
/// Win32_LogicalDisk give one object each; other classes give none. A WHERE in the query is not used.
final class ManagementObjectSearcher {
    let scope: String, query: String
    init(_ query: String) { scope = "root\\cimv2"; self.query = query }
    init(_ scope: String, _ query: String) { self.scope = scope; self.query = query }
    func get() -> [ManagementObject] {
        let words = query.split(separator: " ").map(String.init)
        guard let from = words.firstIndex(where: { $0.lowercased() == "from" }), from + 1 < words.count else { return [] }
        let name = words[from + 1]
        let p = ProcessInfo.processInfo
        var all = [(String, Any?)]()
        switch name.lowercased() {
        case "win32_operatingsystem":
            let v = p.operatingSystemVersion
            all = [("Caption", "iOS " + String(v.majorVersion) + "." + String(v.minorVersion)), ("Version", String(v.majorVersion) + "." + String(v.minorVersion) + "." + String(v.patchVersion)),
                   ("BuildNumber", p.operatingSystemVersionString), ("Manufacturer", "Apple Inc."), ("OSArchitecture", "64-bit"), ("CSName", p.hostName),
                   ("TotalVisibleMemorySize", Int(p.physicalMemory / 1024)), ("FreePhysicalMemory", Int(p.physicalMemory / 1024) - CSProcess.memory() / 1024),
                   ("LastBootUpTime", Date(timeIntervalSinceNow: -p.systemUptime)), ("LocalDateTime", Date()), ("NumberOfProcesses", 1)]
        case "win32_computersystem":
            all = [("Name", p.hostName), ("Manufacturer", "Apple Inc."), ("Model", ManagementObjectSearcher.machine()), ("TotalPhysicalMemory", Int(p.physicalMemory)),
                   ("NumberOfProcessors", 1), ("NumberOfLogicalProcessors", p.activeProcessorCount), ("UserName", NSUserName())]
        case "win32_processor":
            all = [("Name", ManagementObjectSearcher.machine()), ("Manufacturer", "Apple Inc."), ("NumberOfCores", p.processorCount), ("NumberOfLogicalProcessors", p.activeProcessorCount),
                   ("Architecture", 12), ("LoadPercentage", 0)]
        case "win32_logicaldisk":
            let a = (try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())) ?? [:]
            all = [("DeviceID", "/"), ("Size", (a[.systemSize] as? NSNumber)?.intValue ?? 0), ("FreeSpace", (a[.systemFreeSize] as? NSNumber)?.intValue ?? 0), ("FileSystem", "APFS"), ("DriveType", 3)]
        default: return []
        }
        return [ManagementObject(name, all.map { PropertyData($0.0, $0.1) })]
    }
    func dispose() { }
    /// The model of the phone, such as iPhone15,2.
    static func machine() -> String {
        var u = utsname()
        uname(&u)
        return withUnsafeBytes(of: &u.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }
}

//## ManagementDateTimeConverter
enum ManagementDateTimeConverter {
    /// 20240305142233.000000+060
    static func toDateTime(_ text: String) throws -> Date {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMddHHmmss"
        guard text.count >= 14, let d = f.date(from: String(text.prefix(14))) else { throw ArgumentException("The value " + text + " is not a WMI date.") }
        return d
    }
    /// 00000001223344.000000:000 is 1 day, 22:33:44.
    static func toTimeSpan(_ text: String) throws -> TimeSpan {
        let digits = Array(text.prefix(14)).compactMap { Int(String($0)) }
        guard digits.count == 14 else { throw ArgumentException("The value " + text + " is not a WMI interval.") }
        let n = { (a: Int, b: Int) in digits[a..<b].reduce(0) { $0 * 10 + $1 } }
        return TimeSpan(Double(n(0, 8)) * 86400 + Double(n(8, 10)) * 3600 + Double(n(10, 12)) * 60 + Double(n(12, 14)))
    }
}

// ---- threads ----

//## CSWaitable
/// A Swift Task that code can wait for by name: $task.Wait(1000), $task.Result.
protocol CSWaitable {
    @discardableResult func csWait(_ milliseconds: Int?) throws -> Bool
    func csResult() throws -> Any?
}
extension Task: CSWaitable where Failure == Error {
    @discardableResult func csWait(_ milliseconds: Int?) throws -> Bool {
        if let ms = milliseconds { return try CS.wait(self, ms) }
        _ = try CS.wait(self)
        return true
    }
    func csResult() throws -> Any? { return try CS.wait(self) }
}

//## BlockingCollection
/// A queue that one thread fills and another empties, waiting when it is empty.
final class BlockingCollection<T>: Sequence, @unchecked Sendable {
    private var items = [T]()
    private var done = false
    private let signal = NSCondition()
    init() { }
    func add(_ item: T) throws {
        signal.lock(); defer { signal.unlock() }
        if done { throw InvalidOperationException("The collection has been marked as complete with regards to additions.") }
        items.append(item); signal.signal()
    }
    func completeAdding() { signal.lock(); done = true; signal.broadcast(); signal.unlock() }
    var isCompleted: Bool { signal.lock(); defer { signal.unlock() }; return done && items.isEmpty }
    var isAddingCompleted: Bool { signal.lock(); defer { signal.unlock() }; return done }
    var count: Int { signal.lock(); defer { signal.unlock() }; return items.count }
    /// The next item, waiting for one; nil once CompleteAdding was called and nothing is left.
    func take() -> T? {
        signal.lock(); defer { signal.unlock() }
        while items.isEmpty && !done { signal.wait() }
        return items.isEmpty ? nil : items.removeFirst()
    }
    func tryTake(_ item: inout T) -> Bool {
        signal.lock(); defer { signal.unlock() }
        if items.isEmpty { return false }
        item = items.removeFirst(); return true
    }
    func tryTake(_ item: inout T?) -> Bool {
        var got: T? = nil
        signal.lock(); defer { signal.unlock() }
        if items.isEmpty { return false }
        got = items.removeFirst(); item = got; return true
    }
    func getConsumingEnumerable() -> BlockingCollection<T> { return self }
    func makeIterator() -> AnyIterator<T> { return AnyIterator { self.take() } }
    func dispose() { }
}

//## TaskCompletionSource
/// A task that something else finishes, with SetResult or SetException.
final class TaskCompletionSource<T>: @unchecked Sendable {
    private var result: Result<T, Error>?
    private var waiting = [CheckedContinuation<T, Error>]()
    private let lock = NSLock()
    init() { }
    private func finish(_ r: Result<T, Error>) -> Bool {
        lock.lock()
        if result != nil { lock.unlock(); return false }
        result = r
        let all = waiting; waiting = []
        lock.unlock()
        for w in all { w.resume(with: r) }
        return true
    }
    func setResult(_ value: T) throws { if !finish(.success(value)) { throw InvalidOperationException("The task was already finished.") } }
    func setException(_ error: Error) throws { if !finish(.failure(error)) { throw InvalidOperationException("The task was already finished.") } }
    func setCanceled() throws { try setException(OperationCanceledException()) }
    @discardableResult func trySetResult(_ value: T) -> Bool { return finish(.success(value)) }
    @discardableResult func trySetException(_ error: Error) -> Bool { return finish(.failure(error)) }
    @discardableResult func trySetCanceled() -> Bool { return finish(.failure(OperationCanceledException())) }
    var value: T { get async throws {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<T, Error>) in
            lock.lock()
            if let r = result { lock.unlock(); c.resume(with: r) } else { waiting.append(c); lock.unlock() }
        }
    } }
    var task: Task<T, Error> { return Task { try await self.value } }
}

// ---- small types ----

//## IPAddress
struct IPAddress: Hashable, CustomStringConvertible {
    let text: String
    init(_ text: String) { self.text = text }
    static let loopback = IPAddress("127.0.0.1"), any = IPAddress("0.0.0.0"), ipv6Loopback = IPAddress("::1")
    static func parse(_ s: String) throws -> IPAddress { var a = IPAddress.any; if !tryParse(s, &a) { throw FormatException("An invalid IP address was specified.") }; return a }
    static func tryParse(_ s: String?, _ a: inout IPAddress) -> Bool {
        guard let s = s?.trimmingCharacters(in: .whitespaces) else { return false }
        var v4 = in_addr(), v6 = in6_addr()
        if inet_pton(AF_INET, s, &v4) == 1 || inet_pton(AF_INET6, s, &v6) == 1 { a = IPAddress(s); return true }
        return false
    }
    static func tryParse(_ s: String?, _ a: inout IPAddress?) -> Bool {
        var found = IPAddress.any
        if !tryParse(s, &found) { return false }
        a = found; return true
    }
    var description: String { return text }
}

//## DataColumn
final class DataColumn {
    let columnName: String
    init(_ columnName: String) { self.columnName = columnName }
}

//## DataTable
/// A small table of rows and named columns. There is no database behind it.
final class DataTable {
    var tableName = ""
    var columns = [DataColumn]()
    var rows = [DataRow]()
    init(_ name: String = "") { tableName = name }
    func newRow() -> DataRow { return DataRow(self) }
}

//## DataRow
final class DataRow: CSDynamic {
    let table: DataTable
    private var values = [String: Any]()
    init(_ table: DataTable) { self.table = table }
    subscript(_ name: String) -> Any? {
        get { return values[name.lowercased()] }
        set { values[name.lowercased()] = newValue ?? DBNull.value }
    }
    func csGet(_ n: String) -> Any?? { return table.columns.contains { $0.columnName.lowercased() == n } ? .some(values[n]) : nil }
    var csNames: [String] { return table.columns.map { $0.columnName } }
}

//## CSFormattable
/// Values that can be written with a format, as IFormattable in C#.
protocol CSFormattable { }
extension Int: CSFormattable { }
extension Int64: CSFormattable { }
extension Int32: CSFormattable { }
extension UInt8: CSFormattable { }
extension UInt32: CSFormattable { }
extension UInt64: CSFormattable { }
extension Double: CSFormattable { }
extension Float: CSFormattable { }
extension Decimal: CSFormattable { }
extension Date: CSFormattable { }
extension TimeSpan: CSFormattable { }

//## CSEnumValue
/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

//## CSMath
/// The Math class as a value, for code that calls its methods by name.
enum CSMath { }

//# formatted
/// IFormattable.ToString(format, provider).
static func formatted(_ value: Any, _ format: String?) -> String { return format == nil || format == "" ? CS.str(value) : CS.format(value, format!) }

//# parseEnumType
/// Enum.Parse(typeof(X), text): X must be an enum of the program, or one of the helpers.
static func parseEnumType(_ t: Any.Type, _ text: String, _ ignoreCase: Bool = true) throws -> Any {
    guard let e = t as? CSEnumValue.Type else { throw ArgumentException("Type provided must be an Enum.") }
    return try e.csParse(text)
}

//# typeIs isInstance isAssignable isArrayType isEnumType elementType wrappedType
/// Type checks while the app runs: IsInstanceOfType, IsAssignableFrom, IsValueType, IsArray, IsEnum.
static func isInstance(_ v: Any?, _ t: Any.Type) -> Bool {
    guard let v = CS.plain(v) else { return false }
    func check<T>(_: T.Type) -> Bool { return v is T }
    return _openExistential(t, do: check)
}
static func isAssignable(_ a: Any.Type, to b: Any.Type) -> Bool {
    func outer<B>(_: B.Type) -> Bool {
        func inner<A>(_: A.Type) -> Bool { return A.self is B.Type }
        return _openExistential(a, do: inner)
    }
    return a == b || _openExistential(b, do: outer)
}
static func isArrayType(_ t: Any.Type) -> Bool { return t is CSArrayType.Type }
static func isEnumType(_ t: Any.Type) -> Bool { return t is CSEnumValue.Type }
static func elementType(_ t: Any.Type) -> Any.Type? { return (t as? CSArrayType.Type)?.csElement }
static func wrappedType(_ t: Any.Type) -> Any.Type? { return (t as? CSOptionalType.Type)?.csWrapped }

//# keepAwake
/// SetThreadExecutionState: ES_DISPLAY_REQUIRED (2) or ES_SYSTEM_REQUIRED (1) with ES_CONTINUOUS keeps the screen on.
static func keepAwake(_ flags: Int) -> Int {
    #if canImport(UIKit)
    let on = flags & 3 != 0
    DispatchQueue.main.async { CSApplication.idle(!on) }
    #endif
    return 0x80000000
}

//# interlocked exchange compareExchange interlockLock
/// Interlocked: one lock for all of them, so that two threads never change the number at the same time.
static let interlockLock = NSLock()
@discardableResult static func interlocked<T: Numeric>(_ n: inout T, add: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; n += add; return n }
@discardableResult static func exchange<T>(_ n: inout T, _ value: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; n = value; return old }
@discardableResult static func compareExchange<T: Equatable>(_ n: inout T, _ value: T, _ comparand: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; if n == comparand { n = value }; return old }

//# wait
/// Task.Result and Task.Wait(): waits on this thread. Do not use it on the main thread for work that needs the main thread.
static func wait<T>(_ task: Task<T, Error>) throws -> T {
    let done = DispatchSemaphore(value: 0)
    let box = CSBox<Result<T, Error>?>(nil)
    Task.detached { do { box.value = .success(try await task.value) } catch { box.value = .failure(error) }; done.signal() }
    done.wait()
    return try box.value!.get()
}
static func wait<T>(_ task: Task<T, Error>, _ milliseconds: Int) throws -> Bool {
    let done = DispatchSemaphore(value: 0)
    Task.detached { _ = try? await task.value; done.signal() }
    return done.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
}

//# consoleColor consoleBackground
/// Console.ForegroundColor and BackgroundColor: kept, but the text in the app has no colors.
static var consoleColor = ConsoleColor.gray
static var consoleBackground = ConsoleColor.black
