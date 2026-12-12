// Converted from 21-devtools.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main([])

import AVFoundation
import Foundation

class Program {
    private static var socket: ClientWebSocket = ClientWebSocket()
    private static var nextId: Int = 0

    private static func send(_ method: String, _ parameters: String = "{}") throws {
        Program.nextId += 1
        let json: String = "{\"id\":\(Program.nextId),\"method\":\"\(method)\",\"params\":\(parameters)}"
        var bytes = [UInt8](json.data(using: String.Encoding.utf8, allowLossyConversion: true) ?? Data())
        let part = CSArraySegment(get: { bytes }, set: { v in bytes = v })
        try CS.wait(Task<Void, Error> { [bytes] in try await Program.socket.send(part, WebSocketMessageType.text, true) })
    }

    private static func receive(_ waitMs: Int) throws -> String? {
        var buffer = [UInt8](repeating: 0, count: 65536)
        let message = MemoryStream()
        while true {
            let part = CSArraySegment(get: { buffer }, set: { v in buffer = v })
            let pending: Task<WebSocketReceiveResult, Error> = Task<WebSocketReceiveResult, Error> { [buffer] in try await Program.socket.receive(part) }
            if try !CS.wait(pending, waitMs) {
                return nil
            }
            let result: WebSocketReceiveResult = try CS.wait(pending)
            if result.messageType == WebSocketMessageType.close {
                throw Exception("The browser was closed.")
            }
            try message.write(buffer, 0, result.count)
            if result.endOfMessage {
                return CS.decode(message.bytes, String.Encoding.utf8)
            }
        }
    }

    private static func browser() throws -> String {
        let places: [String] = [
            "\(CS.environment("ProgramFiles") ?? "")\\Google\\Chrome\\Application\\chrome.exe",
            "\(CS.environment("ProgramFiles(x86)") ?? "")\\Microsoft\\Edge\\Application\\msedge.exe"
        ]
        for p in places {
            if CS.fileExists(p) {
                return p
            }
        }
        throw Exception("Could not find Chrome or Edge.")
    }

    private static func findRequest(_ page: String, _ pattern: String) throws -> String? {
        let profile: String = CS.path([NSTemporaryDirectory(), "devtools-\(CS.guid(UUID(), "N"))"])
        let info = try ProcessStartInfo(Program.browser(), "--remote-debugging-port=0 --user-data-dir=\"\(profile)\" --headless=new about:blank")
        let browser: CSProcess = try CSProcess.start(info)
        do {
            defer {
                Program.socket.dispose()
                try! browser.kill()
            }
            var port: String? = nil
            do {
                var i = 0
                while i < 50 && port == nil {
                    defer { i += 1 }
                    Thread.sleep(forTimeInterval: Double(100) / 1000)
                    let file: String = CS.path([profile, "DevToolsActivePort"])
                    if CS.fileExists(file) {
                        port = try CS.readLines(file)[0]
                    }
                }
            }
            if port == nil {
                throw Exception("The browser did not start.")
            }
            let request: HttpWebRequest = try HttpWebRequest(CS.url("http://127.0.0.1:\(port ?? "")/json/list")) as! HttpWebRequest
            var list: String
            do {
                let answer: HttpWebResponse = try request.response()
                defer { answer.close() }
                do {
                    let reader = try StreamReader(text: CS.rest(answer.stream()))
                    defer { reader.close() }
                    list = reader.readToEnd()
                }
            }
            let m: CSMatch = try CSRegex("\"webSocketDebuggerUrl\"\\s*:\\s*\"([^\"]+)\"").match(list)
            try CS.wait(Task<Void, Error> { [m] in try await Program.socket.connect(CS.url(m.groups[1].value)) }, 10000)
            try Program.send("Network.enable")
            try Program.send("Page.enable")
            try Program.send("Page.navigate", "{\"url\":\"\(page)\"}")
            let deadline: Date = Date().addingTimeInterval(30.0)
            while Date() < deadline {
                let msg: String? = try Program.receive(250)
                if msg == nil {
                    continue
                }
                let found: CSMatch = try CSRegex("\"url\"\\s*:\\s*\"(\(pattern)[^\"]*)\"").match(msg!)
                if CS.contains(msg!, "Network.requestWillBeSent") && found.success {
                    return found.groups[1].value
                }
                if CS.contains(msg!, "Page.loadEventFired") {
                    try Program.send("Runtime.evaluate", "{\"expression\":\"document.title\",\"returnByValue\":true}")
                }
            }
            return nil
        }
    }

    private static func save(_ tool: String, _ args: String) throws -> Int {
        let info = ProcessStartInfo(tool, args)
        info.useShellExecute = false
        info.redirectStandardOutput = true
        info.redirectStandardError = true
        let p: CSProcess = try CSProcess.start(info)
        while !p.standardOutput.endOfStream {
            let line: String? = p.standardOutput.readLine()
            let m: CSMatch = try CSRegex("\\[download\\]\\s+(\\d+(?:\\.\\d+)?)%").match(line!)
            if m.success {
                print("Progress: \(m.groups[1].value)%")
            }
        }
        p.waitForExit()
        return p.exitCode
    }

    static func main(_ args: [String]) throws {
        let stream: String? = try Program.findRequest("https://example.com/", "https://[^/]+/.*\\.m3u8")
        print("Stream: \(stream ?? "none")")
        if stream == nil {
            return
        }
        var code: Int = try Program.save("yt-dlp", "--newline -N 8 -o video.mp4 -- \(stream ?? "")")
        if code != 0 {
            code = try Program.save("ffmpeg", "-y -i \(stream ?? "") -c copy video.mp4")
        }
        print("Saved: \(CS.str(code == 0))")
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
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

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
    }

    static func environment(_ name: String) -> String? { return getenv(name).map { String(cString: $0) } }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
        let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
        if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

    static func path(_ parts: [String]) -> String {
        return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
    }

    static func guid(_ u: UUID, _ format: String) -> String {
        let t = u.uuidString.lowercased()
        switch format.lowercased() {
        case "n": return t.replacingOccurrences(of: "-", with: "")
        case "b": return "{" + t + "}"
        case "p": return "(" + t + ")"
        default: return t
        }
    }

    static func readLines(_ path: String) throws -> [String] { return CS.lines(try CS.readText(path)) }

    static func url(_ text: String) throws -> URL {
        // A full file path is a file:// address, as new Uri("C:\\...") or new Uri("/...") gives in .NET.
        if text.hasPrefix("/") || text.hasPrefix("\\\\") { return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/")) }
        if text.count > 2, text.dropFirst().hasPrefix(":"), text.first!.isLetter, ["\\", "/"].contains(text[text.index(text.startIndex, offsetBy: 2)]) {
            return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/"))
        }
        guard let u = URL(string: text), u.scheme != nil else { throw FormatException("Invalid URI: The format of the URI could not be determined.") }
        return u
    }

    /// What is left in a stream, as text.
    static func rest(_ stream: CSStream, _ encoding: String.Encoding = .utf8) throws -> String {
        let all = MemoryStream()
        try stream.copy(to: all)
        let text = CS.decode(all.bytes, encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(String.UnicodeScalarView(text.unicodeScalars.dropFirst())) : text
    }

    static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

    /// Any value as text, the way C# shows it: 1.0 is "1", true is "True", nil is "".
    static func str(_ value: Any?) -> String {
        guard let v = CS.plain(value) else { return "" }
        switch v {
        case let s as String: return s
        case let b as Bool: return b ? "True" : "False"
        case let d as Double: return CS.shortest("\(d)", 15)
        case let f as Float: return CS.shortest("\(f)", 7)
        case let d as Date: return CS.format(d, "G")
        case let t as TimeSpan: return t.description
        case let u as UUID: return u.uuidString.lowercased()
        case let u as URL: return u.absoluteString
        case let c as CustomStringConvertible: return c.description
        default: return String(describing: type(of: v))
        }
    }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
    }

    static func lines(_ text: String) -> [String] {
        var all = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
        if all.last == "" { all.removeLast() }
        return all
    }

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
    }

    static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
        let fold = CS.ignoresCase(comparison)
        return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
    }

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
    }

    /// Swift writes 1e+16 and 1.0, C# 1E+16 and 1.
    static func shortest(_ text: String, _ limit: Int) -> String {
        if text == "nan" { return "NaN" }
        if text.hasSuffix("inf") { return text.hasPrefix("-") ? "-∞" : "∞" }
        let minus = text.hasPrefix("-") ? "-" : ""
        let parts = (minus == "" ? text : String(text.dropFirst())).lowercased().components(separatedBy: "e")
        let number = parts[0].components(separatedBy: ".")
        let fraction = number.count > 1 && number[1] != "0" ? number[1] : ""
        var digits = number[0] + fraction
        var point = number[0].count + (parts.count > 1 ? Int(parts[1]) ?? 0 : 0)
        while digits.hasPrefix("0") && digits.count > 1 { digits.removeFirst(); point -= 1 }
        while digits.hasSuffix("0") && digits.count > 1 { digits.removeLast() }
        if digits == "0" { return minus + "0" }
        if point > limit || point < -4 {
            let e = point - 1
            return minus + String(digits.prefix(1)) + (digits.count > 1 ? "." + digits.dropFirst() : "") + "E" + (e < 0 ? "-" : "+") + String(format: "%02d", abs(e))
        }
        if point <= 0 { return minus + "0." + String(repeating: "0", count: -point) + digits }
        if digits.count <= point { return minus + digits + String(repeating: "0", count: point - digits.count) }
        return minus + digits.prefix(point) + "." + digits.dropFirst(point)
    }

    /// ToString with a format, for numbers, dates, times and enums.
    static func format(_ value: Any?, _ format: String) -> String {
        guard let v = CS.plain(value) else { return "" }
        if let d = v as? Date { return CS.formatDate(d, format) }
        if let t = v as? TimeSpan { return t.text(format) }
        if let u = v as? UUID { return CS.guid(u, format) }
        if let e = v as? any CSEnum { return format.lowercased() == "d" ? String(e.rawValue) : e.description }
        guard let digits = CS.exact(v), !format.isEmpty else { return CS.str(v) }
        let kind = format.first!
        guard kind.isLetter, let given = format.count == 1 ? -1 : Int(format.dropFirst()) else { return CS.customNumber(v, format) }
        let minus = digits.hasPrefix("-")
        func places(_ text: String, _ n: Int, _ group: Bool) -> String {
            let t = CS.roundText(text, n, even: v is Double || v is Float)
            let zero = !t.contains(where: { $0 != "0" && $0 != "." && $0 != "-" })
            let plain = t.hasPrefix("-") ? String(t.dropFirst()) : t
            return (t.hasPrefix("-") && !zero ? "-" : "") + (group ? CS.grouped(plain) : plain)
        }
        switch kind {
        case "F", "f": return places(digits, given < 0 ? 2 : given, false)
        case "N", "n": return places(digits, given < 0 ? 2 : given, true)
        case "P", "p": return places(CS.shifted(digits, 2), given < 0 ? 2 : given, true) + "%"
        case "C", "c":
            let t = places(digits, given < 0 ? 2 : given, true)
            return t.hasPrefix("-") ? "-$" + t.dropFirst() : "$" + t
        case "D", "d":
            let whole = minus ? String(digits.dropFirst()) : digits
            return (minus ? "-" : "") + String(repeating: "0", count: Swift.max(0, given - whole.count)) + whole
        case "X", "x":
            guard let n = CS.bits(v) else { return CS.str(v) }
            let h = String(n, radix: 16, uppercase: kind == "X")
            return String(repeating: "0", count: Swift.max(0, given - h.count)) + h
        case "E", "e":
            let t = String(format: "%.\(given < 0 ? 6 : given)e", Double(digits) ?? 0)
            let parts = t.components(separatedBy: "e")
            let e = Int(parts[1]) ?? 0
            return parts[0] + String(kind) + (e < 0 ? "-" : "+") + String(format: "%03d", abs(e))
        case "G", "g", "R", "r":
            if given <= 0 { return CS.str(v) }
            return CS.shortest(String(format: "%.\(given - 1)e", Double(digits) ?? 0), given)
        default: return format
        }
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func urlEncode(_ text: String) -> String {
        return text.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")) ?? text
    }

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

    static func find(_ s: [Unicode.Scalar], _ what: [Unicode.Scalar], from: Int, backwards: Bool = false) -> Int {
        let last = s.count - what.count
        if from < 0 || from > last { return -1 }
        let places = backwards ? Array((from...last).reversed()) : Array(from...last)
        for i in places where what.indices.allSatisfy({ s[i + $0] == what[$0] }) { return i }
        return -1
    }

    static func upper(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.uppercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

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

    /// A number with all its digits and without an exponent; nil for other things.
    static func exact(_ v: Any) -> String? {
        switch v {
        case let i as any BinaryInteger: return String(describing: i)
        case let d as Decimal: return CS.unpowered("\(d)")
        case let d as Double: return d.isFinite ? String(format: "%.40f", d) : nil
        case let f as Float: return f.isFinite ? String(format: "%.40f", Double(f)) : nil
        default: return nil
        }
    }

    /// Formats such as "0.00", "#,##0" and "000".
    static func customNumber(_ v: Any, _ format: String) -> String {
        let start = (v is Double || v is Float) ? CS.unpowered(CS.shortest(CS.str(v), 15)) : CS.exact(v) ?? "0"
        let sections = format.components(separatedBy: ";")
        let isZero = !start.contains(where: { $0 >= "1" && $0 <= "9" })
        var minus = start.hasPrefix("-") && !isZero
        var f = Array(sections[0])
        if isZero && sections.count > 2 { f = Array(sections[2]) }
        else if minus && sections.count > 1 && !sections[1].isEmpty { f = Array(sections[1]); minus = false }
        var (front, back, slots) = ("", "", [Character]())
        var i = 0
        while i < f.count {
            var literal: String?
            if f[i] == "\\" && i + 1 < f.count { literal = String(f[i + 1]); i += 1 }
            else if f[i] == "'" || f[i] == "\"", let end = f[(i + 1)...].firstIndex(of: f[i]) { literal = String(f[(i + 1)..<end]); i = end }
            else if "0#.,".contains(f[i]) { slots.append(f[i]) }
            else { literal = String(f[i]) }
            if let t = literal { if slots.isEmpty { front += t } else { back += t } }
            i += 1
        }
        if slots.isEmpty { return (minus ? "-" : "") + front }
        let percent = format.contains("%")
        let point = slots.firstIndex(of: ".") ?? slots.count
        let (left, right) = (slots[..<point], slots[point...].filter { $0 == "0" || $0 == "#" })
        let wanted = left.firstIndex(of: "0").map { z in left[z...].filter { $0 != "," }.count } ?? 0
        let needed = right.lastIndex(of: "0").map { $0 + 1 } ?? 0
        var text = CS.roundText(percent ? CS.shifted(start, 2) : start, right.count)
        if text.hasPrefix("-") { text.removeFirst() }
        var parts = text.components(separatedBy: ".")
        while parts.count > 1 && parts[1].count > needed && parts[1].hasSuffix("0") { parts[1].removeLast() }
        while parts[0].hasPrefix("0") && parts[0].count > wanted { parts[0].removeFirst() }
        while parts[0].count < wanted { parts[0] = "0" + parts[0] }
        let whole = left.contains(",") ? CS.grouped(parts[0]) : parts[0]
        let fraction = parts.count > 1 && !parts[1].isEmpty ? "." + parts[1] : ""
        let nothing = !(whole + fraction).contains(where: { $0 >= "1" && $0 <= "9" })
        return (minus && !nothing ? "-" : "") + front + whole + fraction + back
    }

    /// Rounds a written number. Exactly half goes away from zero; with "even" to the even digit, like a double with F, N, P or C in C#.
    static func roundText(_ text: String, _ places: Int, even: Bool = false) -> String {
        let minus = text.hasPrefix("-") ? "-" : ""
        let parts = (minus == "" ? text : String(text.dropFirst())).components(separatedBy: ".")
        let fraction = parts.count > 1 ? Array(parts[1]) : []
        var digits = Array(parts[0]) + (0..<places).map { $0 < fraction.count ? fraction[$0] : "0" }
        var up = fraction.count > places && fraction[places] >= "5"
        if up && even && fraction[places] == "5" && !fraction[(places + 1)...].contains(where: { $0 != "0" }), let last = digits.last { up = last.wholeNumberValue! % 2 == 1 }
        if up {
            var i = digits.count - 1
            while i >= 0 && digits[i] == "9" { digits[i] = "0"; i -= 1 }
            if i < 0 { digits.insert("1", at: 0) } else { digits[i] = Character(String(digits[i].wholeNumberValue! + 1)) }
        }
        let point = digits.count - places
        return minus + String(digits[..<point]) + (places > 0 ? "." + String(digits[point...]) : "")
    }

    /// 1234567.5 as 1,234,567.5
    static func grouped(_ text: String) -> String {
        let parts = text.components(separatedBy: ".")
        var out = ""
        for (i, c) in parts[0].enumerated() {
            if i > 0 && (parts[0].count - i) % 3 == 0 { out += "," }
            out.append(c)
        }
        return out + (parts.count > 1 ? "." + parts[1] : "")
    }

    /// Moves the point of a written number to the right, or to the left when negative.
    static func shifted(_ text: String, _ by: Int) -> String {
        let minus = text.hasPrefix("-") ? "-" : ""
        let parts = (minus == "" ? text : String(text.dropFirst())).components(separatedBy: ".")
        var (whole, fraction) = (parts[0], parts.count > 1 ? parts[1] : "")
        for _ in 0..<abs(by) {
            if by > 0 { whole.append(fraction.isEmpty ? "0" : fraction.removeFirst()) }
            else { fraction.insert(whole.isEmpty ? "0" : whole.removeLast(), at: fraction.startIndex) }
        }
        while whole.hasPrefix("0") && whole.count > 1 { whole.removeFirst() }
        return minus + (whole.isEmpty ? "0" : whole) + (fraction.isEmpty ? "" : "." + fraction)
    }

    static func bits(_ v: Any) -> UInt64? {
        if let i = v as? Int { return i < 0 && i >= Int(Int32.min) ? UInt64(UInt32(truncatingIfNeeded: i)) : UInt64(bitPattern: Int64(i)) }
        if let u = v as? UInt8 { return UInt64(u) }
        if let i = v as? any BinaryInteger { return UInt64(truncatingIfNeeded: i) }
        return nil
    }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
    }

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
    }

    static func folderExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
    }
}

/// A WebSocket, on URLSessionWebSocketTask. A message that does not fit in the buffer comes in several parts, as in .NET.
final class ClientWebSocket: @unchecked Sendable {
    private var socket: URLSessionWebSocketTask?
    private(set) var state = WebSocketState.none
    private var rest = [UInt8]()
    private var restIsText = true
    private var outgoing = [UInt8]()
    /// ws://127.0.0.1:port/devtools/... of the in-app browser that stands in for Chrome.
    private var local: CSDevToolsSession?

    func connect(_ url: URL) async throws {
        state = .connecting
        if let l = CSDevTools.connect(url) { local = l; state = .open; return }
        let s = URLSession.shared.webSocketTask(with: url)
        socket = s
        s.resume()
        // The task connects when it is first used: a ping says whether it worked.
        do {
            try await withCheckedThrowingContinuation { (done: CheckedContinuation<Void, Error>) in
                s.sendPing { e in if let e = e { done.resume(throwing: e) } else { done.resume() } }
            }
        } catch { state = .aborted; throw WebSocketException("Unable to connect to the remote server: " + error.localizedDescription) }
        state = .open
    }
    func receive(_ segment: CSArraySegment<UInt8>) async throws -> WebSocketReceiveResult {
        if let l = local, rest.isEmpty {
            guard let text = await l.next() else { state = .closeReceived; return WebSocketReceiveResult(0, .close, true) }
            rest = Array(text.utf8); restIsText = true
        }
        if local != nil {
            let n = Swift.min(segment.count, rest.count)
            segment.put(Array(rest.prefix(n)))
            rest.removeFirst(n)
            return WebSocketReceiveResult(n, .text, rest.isEmpty)
        }
        guard let s = socket else { throw InvalidOperationException("The WebSocket is not connected.") }
        if rest.isEmpty {
            do {
                switch try await s.receive() {
                case .string(let text): rest = Array(text.utf8); restIsText = true
                case .data(let data): rest = [UInt8](data); restIsText = false
                @unknown default: rest = []
                }
            } catch {
                if s.closeCode != .invalid { state = .closeReceived; return WebSocketReceiveResult(0, .close, true) }
                state = .aborted
                throw WebSocketException(error.localizedDescription)
            }
        }
        let n = Swift.min(segment.count, rest.count)
        segment.put(Array(rest.prefix(n)))
        rest.removeFirst(n)
        return WebSocketReceiveResult(n, restIsText ? .text : .binary, rest.isEmpty)
    }
    func send(_ segment: CSArraySegment<UInt8>, _ type: WebSocketMessageType, _ endOfMessage: Bool) async throws {
        guard state == .open, socket != nil || local != nil else { throw InvalidOperationException("The WebSocket is not connected.") }
        outgoing += segment.items
        if !endOfMessage { return }
        let all = outgoing
        outgoing = []
        if let l = local { if l.closed { state = .aborted; throw WebSocketException("The browser was closed.") }; l.send(String(decoding: all, as: UTF8.self)); return }
        guard let s = socket else { return }
        try await s.send(type == .text ? .string(String(decoding: all, as: UTF8.self)) : .data(Data(all)))
    }
    func close() async throws { socket?.cancel(with: .normalClosure, reason: nil); local = nil; state = .closed }
    func dispose() { socket?.cancel(); socket = nil; local = nil; if state != .none { state = .closed } }
}

/// ArraySegment: a part of an array. Swift arrays are values, so it reads and writes the variable it was made from.
final class CSArraySegment<T> {
    private let read: () -> [T]
    private let write: ([T]) -> Void
    let offset: Int
    let count: Int
    init() { read = { [] }; write = { _ in }; offset = 0; count = 0 }
    init(get: @escaping () -> [T], set: @escaping ([T]) -> Void, _ offset: Int = 0, _ count: Int? = nil) {
        read = get; write = set
        self.offset = offset
        self.count = count ?? Swift.max(0, get().count - offset)
    }
    var array: [T] { return read() }
    var items: [T] { let a = read(); return Array(a[Swift.min(offset, a.count)..<Swift.min(offset + count, a.count)]) }
    /// Writes items at the start of the part.
    func put(_ new: [T]) {
        var a = read()
        for (i, x) in new.prefix(count).enumerated() where offset + i < a.count { a[offset + i] = x }
        write(a)
    }
}

enum WebSocketMessageType: Int, CSEnum {
    case text, binary, close
    var description: String {
        switch self { case .text: return "Text"; case .binary: return "Binary"; case .close: return "Close" }
    }
}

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

final class WebSocketReceiveResult {
    let count: Int
    let messageType: WebSocketMessageType
    let endOfMessage: Bool
    init(_ count: Int, _ messageType: WebSocketMessageType, _ endOfMessage: Bool) { (self.count, self.messageType, self.endOfMessage) = (count, messageType, endOfMessage) }
}

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

final class ProcessStartInfo {
    var fileName = "", arguments = "", workingDirectory = "", verb = "", userName = ""
    var useShellExecute = false, createNoWindow = false, redirectStandardOutput = false, redirectStandardError = false, redirectStandardInput = false, errorDialog = false, loadUserProfile = false
    var standardOutputEncoding: String.Encoding? = nil, standardErrorEncoding: String.Encoding? = nil, standardInputEncoding: String.Encoding? = nil
    var windowStyle = ProcessWindowStyle.normal
    var argumentList = [String]()
    var environment = [String: String]()
    init(_ fileName: String = "", _ arguments: String = "") { self.fileName = fileName; self.arguments = arguments }
}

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

class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) {
        groups = CSGroups(result, text, count, aliases)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
    }
}

class CSRegex: CustomStringConvertible {
    private let regex: NSRegularExpression
    private let pattern: String
    /// C# lets two groups have one name, and names with _; Apple's regex does not. Each name lists its groups here.
    private var aliases = [String: [String]]()
    init(_ pattern: String, _ options: RegexOptions = []) throws {
        self.pattern = pattern
        var o: NSRegularExpression.Options = []
        if options.contains(.ignoreCase) { o.insert(.caseInsensitive) }
        if options.contains(.multiline) { o.insert(.anchorsMatchLines) }
        if options.contains(.singleline) { o.insert(.dotMatchesLineSeparators) }
        if options.contains(.ignorePatternWhitespace) { o.insert(.allowCommentsAndWhitespace) }
        var given = pattern as NSString
        let find = try! NSRegularExpression(pattern: "(?<!\\\\)\\(\\?<([A-Za-z_]\\w*)>")
        let found = find.matches(in: pattern, range: NSRange(location: 0, length: given.length))
        // Apple's names are letters and digits only, so every named group gets one of its own: csg1, csg2...
        var renames = [(NSRange, String)]()
        for (i, r) in found.enumerated() {
            let name = given.substring(with: r.range(at: 1)), own = "csg" + String(i + 1)
            aliases[name, default: []].append(own)
            renames.append((r.range(at: 1), own))
        }
        for (range, to) in renames.reversed() { given = given.replacingCharacters(in: range, with: to) as NSString }
        do { regex = try NSRegularExpression(pattern: given as String, options: o) } catch { throw ArgumentException("Invalid pattern '" + pattern + "'.") }
    }
    var description: String { return pattern }
    private func all(_ text: String) -> [NSTextCheckingResult] { return regex.matches(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) }
    func isMatch(_ text: String) -> Bool { return regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) != nil }
    func matches(_ text: String) -> [CSMatch] { return all(text).map { CSMatch($0, text, regex.numberOfCaptureGroups, aliases) } }
    func match(_ text: String) -> CSMatch {
        return CSMatch(regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)), text, regex.numberOfCaptureGroups, aliases)
    }
    /// Starts looking at a position. ^ and (?<=...) still see the text before it.
    func match(_ text: String, from start: Int) -> CSMatch {
        let (all, skip) = ((text as NSString).length, CS.slice(text, 0, start).utf16.count)
        return CSMatch(regex.firstMatch(in: text, options: [.withTransparentBounds, .withoutAnchoringBounds], range: NSRange(location: skip, length: all - skip)), text, regex.numberOfCaptureGroups, aliases)
    }
    /// The numbers of the groups without a name, then the names.
    var groupNames: [String] {
        let find = try! NSRegularExpression(pattern: "\\(\\?<([A-Za-z_]\\w*)>")
        let names = find.matches(in: pattern, range: NSRange(location: 0, length: (pattern as NSString).length)).map { (pattern as NSString).substring(with: $0.range(at: 1)) }
        var unique = [String]()
        for n in names where !unique.contains(n) { unique.append(n) }
        return (0...Swift.max(0, regex.numberOfCaptureGroups - names.count)).map { String($0) } + unique
    }
    func replace(_ text: String, _ change: (CSMatch) throws -> String) rethrows -> String {
        let ns = text as NSString
        var (out, at) = ("", 0)
        for r in all(text) {
            out += ns.substring(with: NSRange(location: at, length: r.range.location - at))
            out += try change(CSMatch(r, text, regex.numberOfCaptureGroups, aliases))
            at = r.range.location + r.range.length
        }
        return out + ns.substring(from: at)
    }
    /// $1, ${name}, $& and $$ mean the same as in C#.
    func replace(_ text: String, _ with: String) -> String {
        let f = Array(with)
        return replace(text) { m in
            var (out, i) = ("", 0)
            while i < f.count {
                guard f[i] == "$", i + 1 < f.count else { out.append(f[i]); i += 1; continue }
                if f[i + 1] == "$" { out += "$"; i += 2; continue }
                if f[i + 1] == "&" { out += m.value; i += 2; continue }
                if f[i + 1] == "{", let end = f[i...].firstIndex(of: "}") {
                    let name = String(f[(i + 2)..<end])
                    out += Int(name).map { m.groups[$0].value } ?? m.groups[name].value
                    i = end + 1
                    continue
                }
                var n = i + 1
                while n < f.count, f[n].isNumber, let g = Int(String(f[(i + 1)...n])), g < m.groups.count { n += 1 }
                if n == i + 1 { out += "$"; i += 1; continue }
                out += m.groups[Int(String(f[(i + 1)..<n]))!].value
                i = n
            }
            return out
        }
    }
    func split(_ text: String, _ count: Int = 0) -> [String] {
        let ns = text as NSString
        var (parts, at) = ([String](), 0)
        for (n, m) in matches(text).enumerated() where count <= 0 || n < count - 1 {
            parts.append(ns.substring(with: NSRange(location: at, length: m.start - at)))
            for g in 1..<Swift.max(1, m.groups.count) where m.groups[g].success { parts.append(m.groups[g].value) }
            at = m.start + (m.value as NSString).length
        }
        return parts + [ns.substring(from: at)]
    }
}

enum WebSocketState: Int, CSEnum {
    case none, connecting, open, closeSent, closeReceived, closed, aborted
    var description: String {
        switch self { case .none: return "None"; case .connecting: return "Connecting"; case .open: return "Open"; case .closeSent: return "CloseSent"; case .closeReceived: return "CloseReceived"; case .closed: return "Closed"; case .aborted: return "Aborted" }
    }
}

/// One WebSocket to the in-app browser: what the program sends goes to the browser, its answers wait here.
final class CSDevToolsSession: @unchecked Sendable {
    private let lock = NSLock()
    private var queue = [String]()
    private var waiting = [CheckedContinuation<String?, Never>]()
    private(set) var closed = false
    let handle: (CSDevToolsSession, String) -> Void
    init(_ handle: @escaping (CSDevToolsSession, String) -> Void) { self.handle = handle }

    /// A message for the program.
    func push(_ text: String) {
        lock.lock()
        if closed { lock.unlock(); return }
        if !waiting.isEmpty { let w = waiting.removeFirst(); lock.unlock(); w.resume(returning: text); return }
        queue.append(text)
        lock.unlock()
    }
    /// The next message for the program; nil once the browser is closed.
    func next() async -> String? {
        return await withCheckedContinuation { (c: CheckedContinuation<String?, Never>) in
            lock.lock()
            if !queue.isEmpty { let s = queue.removeFirst(); lock.unlock(); c.resume(returning: s); return }
            if closed { lock.unlock(); c.resume(returning: nil); return }
            waiting.append(c)
            lock.unlock()
        }
    }
    func send(_ text: String) { handle(self, text) }
    func close() {
        lock.lock(); closed = true; let w = waiting; waiting = []; lock.unlock()
        for c in w { c.resume(returning: nil) }
    }
}

#if canImport(WebKit)
import WebKit
#endif
/// The in-app stand-ins for Chrome and Edge, by their DevTools port.
enum CSDevTools {
    /// chrome.exe and msedge.exe "exist" in an iPhone app: starting one opens the in-app browser.
    static func isBrowser(_ file: String) -> Bool {
        let n = ((file.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        return ["chrome", "msedge", "chromium", "google-chrome", "brave"].contains(n)
    }
    #if canImport(WebKit)
    private static let lock = NSLock()
    private static var browsers = [Int: CSBrowser]()
    private static var nextPort = 9222
    static func browser(_ port: Int) -> CSBrowser? { lock.lock(); defer { lock.unlock() }; return browsers[port] }
    static func forget(_ port: Int) { lock.lock(); browsers[port] = nil; lock.unlock() }

    /// Starts the in-app browser with Chrome's command line: --remote-debugging-port, --user-data-dir and a first address.
    static func launch(_ args: [String]) throws -> CSBrowser {
        var port = 0, profile: String? = nil, first = "about:blank"
        for a in args {
            let v = a.split(separator: "=", maxSplits: 1).map(String.init)
            switch v[0].lowercased() {
            case "--remote-debugging-port": port = Int(v.count > 1 ? v[1] : "0") ?? 0
            case "--user-data-dir": profile = v.count > 1 ? v[1].trimmingCharacters(in: CharacterSet(charactersIn: "\"'")) : nil
            default: if !a.hasPrefix("-") { first = a }
            }
        }
        lock.lock()
        if port == 0 { while browsers[nextPort] != nil { nextPort += 1 }; port = nextPort; nextPort += 1 }
        let b = CSBrowser(port)
        browsers[port] = b
        lock.unlock()
        CSDevToolsHTTP.register()
        b.start(first)
        // Chrome writes the port it uses here.
        if let dir = profile {
            let folder = dir.replacingOccurrences(of: "\\", with: "/")
            try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
            try? (String(port) + "\n/devtools/browser/" + b.browserId).write(toFile: folder + "/DevToolsActivePort", atomically: true, encoding: .utf8)
        }
        return b
    }
    /// ws://127.0.0.1:port/devtools/...: a session with the in-app browser, or nil for a real address.
    static func connect(_ url: URL) -> CSDevToolsSession? {
        guard let host = url.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(host), let port = url.port, let b = browser(port), url.path.hasPrefix("/devtools/") else { return nil }
        return b.session()
    }
    #else
    static func launch(_ args: [String]) throws -> AnyObject { throw CSOtherException("This system has no WebKit for the in-app browser.") }
    static func connect(_ url: URL) -> CSDevToolsSession? { return nil }
    #endif
}

class WebSocketException: Exception, @unchecked Sendable { }

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}

protocol CSEnum: CaseIterable, CustomStringConvertible, Codable, Hashable, RawRepresentable, CSEnumValue where RawValue == Int { }
extension CSEnum {
    /// From its name, in any capitals, or its number.
    static func csParse(_ v: Any) throws -> Any {
        let text = CS.str(v).trimmingCharacters(in: .whitespaces)
        if let found = allCases.first(where: { $0.description.lowercased() == text.lowercased() }) { return found }
        if let n = Int(text) ?? (CS.plain(v) as? Int), let found = Self(rawValue: n) { return found }
        throw ArgumentException("Requested value '" + text + "' was not found in " + String(describing: Self.self) + ".")
    }
    var csNumber: Int { return rawValue }
}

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

enum ProcessWindowStyle { case normal, hidden, minimized, maximized }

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

class DataReceivedEventArgs: EventArgs {
    let data: String?
    init(_ data: String?) { self.data = data }
}

typealias EventHandler = (Any?, EventArgs) throws -> Void

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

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

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

#if canImport(WebKit)
import WebKit
#if canImport(UIKit)
import UIKit
#endif
/// The in-app browser: a hidden WKWebView that answers DevTools commands.
final class CSBrowser: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, @unchecked Sendable {
    let port: Int
    let browserId = UUID().uuidString.lowercased()
    let targetId = UUID().uuidString.replacingOccurrences(of: "-", with: "").uppercased()
    private var web: WKWebView?
    /// Windows the page opened (window.open, target=_blank): hidden too, and their requests are reported.
    private var popups = [WKWebView]()
    private let lock = NSLock()
    private var sessions = [CSDevToolsSession]()
    private var url = "about:blank", title = ""
    private var nextRequest = 1000
    private var navigation: (session: CSDevToolsSession, id: Any, sessionId: String?)?
    private var closed = false

    init(_ port: Int) { self.port = port }

    /// Every request of the page and its frames, reported to the app: fetch, XMLHttpRequest, WebSocket and loaded resources.
    private static let watch = """
    (function () {
      if (window.__csWatch) return; window.__csWatch = true;
      var post = function (u, type, method) {
        try { window.webkit.messageHandlers.csNetwork.postMessage({ url: String(new URL(String(u), location.href)), type: type, method: method || 'GET' }); } catch (e) { }
      };
      var f = window.fetch;
      if (f) window.fetch = function (input, options) {
        try { post(typeof input === 'string' || input instanceof URL ? input : input.url, 'Fetch', (options && options.method) || (input && input.method)); } catch (e) { }
        return f.apply(this, arguments);
      };
      var open = XMLHttpRequest.prototype.open;
      XMLHttpRequest.prototype.open = function (method, u) { post(u, 'XHR', method); return open.apply(this, arguments); };
      var W = window.WebSocket;
      if (W) {
        var S = function (u, protocols) { post(u, 'WebSocket'); return protocols === undefined ? new W(u) : new W(u, protocols); };
        S.prototype = W.prototype; S.CONNECTING = 0; S.OPEN = 1; S.CLOSING = 2; S.CLOSED = 3;
        window.WebSocket = S;
      }
      var beacon = navigator.sendBeacon;
      if (beacon) navigator.sendBeacon = function (u) { post(u, 'Ping', 'POST'); return beacon.apply(navigator, arguments); };
      try {
        new PerformanceObserver(function (list) {
          list.getEntries().forEach(function (e) {
            var t = e.initiatorType;
            post(e.name, t === 'xmlhttprequest' ? 'XHR' : t === 'fetch' ? 'Fetch' : t === 'script' ? 'Script' : t === 'img' ? 'Image' : t === 'css' || t === 'link' ? 'Stylesheet' : t === 'video' || t === 'audio' ? 'Media' : 'Other');
          });
        }).observe({ type: 'resource', buffered: true });
      } catch (e) { }
    })();
    """

    /// Makes the web view; WebKit wants the main thread.
    func start(_ first: String) {
        CSBrowser.onMain {
            let config = WKWebViewConfiguration()
            config.websiteDataStore = .nonPersistent()
            config.defaultWebpagePreferences.preferredContentMode = .desktop
            config.mediaTypesRequiringUserActionForPlayback = []
            #if canImport(UIKit)
            config.allowsInlineMediaPlayback = true
            #endif
            config.userContentController.add(self, name: "csNetwork")
            config.userContentController.addUserScript(WKUserScript(source: CSBrowser.watch, injectionTime: .atDocumentStart, forMainFrameOnly: false))
            let w = WKWebView(frame: CGRect(x: 0, y: 0, width: 1280, height: 800), configuration: config)
            w.navigationDelegate = self
            w.uiDelegate = self
            #if canImport(UIKit)
            // In a window, but too small to see: pages and their timers run as in a visible browser.
            let holder = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
            holder.clipsToBounds = true
            holder.isUserInteractionEnabled = false
            holder.addSubview(w)
            let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.windows.first }.first
            window?.addSubview(holder)
            window?.sendSubviewToBack(holder)
            #endif
            self.web = w
            if first != "about:blank", let u = URL(string: first) { w.load(URLRequest(url: u)) }
        }
    }
    static func onMain(_ work: @escaping () -> Void) {
        if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
    }

    func version() -> [String: Any] {
        return ["Browser": "Chrome/120.0.0.0 (in-app WebKit)", "Protocol-Version": "1.3", "User-Agent": "Mozilla/5.0 (Macintosh) AppleWebKit/605.1.15 (KHTML, like Gecko)",
                "V8-Version": "", "WebKit-Version": "605.1.15", "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/browser/" + browserId]
    }
    func target() -> [String: Any] {
        lock.lock(); defer { lock.unlock() }
        return ["description": "", "devtoolsFrontendUrl": "", "id": targetId, "title": title, "type": "page", "url": url,
                "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/page/" + targetId]
    }
    func session() -> CSDevToolsSession {
        let s = CSDevToolsSession { [weak self] s, text in self?.command(s, text) }
        lock.lock(); sessions.append(s); lock.unlock()
        return s
    }
    func load(_ address: String) {
        guard let u = URL(string: address) else { return }
        CSBrowser.onMain { self.web?.load(URLRequest(url: u)) }
    }

    /// Sends an event to every session.
    private func event(_ method: String, _ params: [String: Any]) {
        lock.lock(); let all = sessions; lock.unlock()
        guard let data = try? JSONSerialization.data(withJSONObject: ["method": method, "params": params]), let text = String(data: data, encoding: .utf8) else { return }
        for s in all { s.push(text) }
    }
    private func reply(_ s: CSDevToolsSession, _ id: Any, _ sessionId: String?, result: [String: Any]? = nil, error: String? = nil) {
        var m: [String: Any] = ["id": id]
        if let e = error { m["error"] = ["code": -32000, "message": e] } else { m["result"] = result ?? [String: Any]() }
        if let sid = sessionId { m["sessionId"] = sid }
        guard let data = try? JSONSerialization.data(withJSONObject: m), let text = String(data: data, encoding: .utf8) else { return }
        s.push(text)
    }
    private var now: Double { return Date().timeIntervalSince1970 }

    /// One DevTools command from the program.
    private func command(_ s: CSDevToolsSession, _ text: String) {
        guard let m = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any], let id = m["id"], let method = m["method"] as? String else { return }
        let p = m["params"] as? [String: Any] ?? [:], sid = m["sessionId"] as? String
        switch method {
        case "Page.navigate":
            guard let address = p["url"] as? String, let u = URL(string: address) else { reply(s, id, sid, error: "Cannot navigate to invalid URL"); return }
            lock.lock(); navigation = (s, id, sid); lock.unlock()
            CSBrowser.onMain {
                guard let w = self.web else { return }
                w.load(URLRequest(url: u))
                // The answer comes when the page starts to arrive, or fails.
            }
        case "Page.reload": CSBrowser.onMain { self.web?.reload() }; reply(s, id, sid)
        case "Page.stopLoading": CSBrowser.onMain { self.web?.stopLoading() }; reply(s, id, sid)
        case "Runtime.evaluate", "Runtime.callFunctionOn":
            var code = p["expression"] as? String ?? ""
            if method == "Runtime.callFunctionOn", let f = p["functionDeclaration"] as? String { code = "(" + f + ")()" }
            let wait = p["awaitPromise"] as? Bool ?? false
            CSBrowser.onMain {
                guard let w = self.web else { self.reply(s, id, sid, error: "The browser was closed."); return }
                let done: (Result<Any, Error>) -> Void = { r in
                    switch r {
                    case .success(let v): self.reply(s, id, sid, result: ["result": CSBrowser.remote(v)])
                    case .failure(let e):
                        let message = (e as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? e.localizedDescription
                        if message.contains("unsupported type") { self.reply(s, id, sid, result: ["result": ["type": "undefined"]]); return }
                        self.reply(s, id, sid, result: ["result": ["type": "object", "subtype": "error", "description": message],
                                                        "exceptionDetails": ["exceptionId": 1, "text": "Uncaught", "lineNumber": 0, "columnNumber": 0, "exception": ["type": "object", "subtype": "error", "description": message]]])
                    }
                }
                if wait { w.callAsyncJavaScript("return await (" + code + ")", arguments: [:], in: nil, in: .page) { done($0.map { $0 as Any }) } }
                else { w.evaluateJavaScript(code) { v, e in if let e = e { done(.failure(e)) } else { done(.success(v ?? NSNull())) } } }
            }
        case "Target.getTargets":
            reply(s, id, sid, result: ["targetInfos": [["targetId": targetId, "type": "page", "title": title, "url": url, "attached": true]]])
        case "Target.attachToTarget":
            reply(s, id, sid, result: ["sessionId": targetId])
        case "Target.createTarget":
            if let a = p["url"] as? String { load(a) }
            reply(s, id, sid, result: ["targetId": targetId])
        case "Browser.getVersion":
            let v = version()
            reply(s, id, sid, result: ["protocolVersion": "1.3", "product": v["Browser"] ?? "", "revision": "", "userAgent": v["User-Agent"] ?? "", "jsVersion": ""])
        case "Browser.close", "Target.closeTarget":
            reply(s, id, sid, result: method == "Target.closeTarget" ? ["success": true] : nil)
            close()
        case "Network.getResponseBody":
            reply(s, id, sid, error: "No resource with given identifier found")
        default:
            // Network.enable, Page.enable, Target.setAutoAttach and the like: nothing to change.
            reply(s, id, sid)
        }
    }

    /// A JavaScript value as DevTools describes it.
    static func remote(_ v: Any) -> [String: Any] {
        switch v {
        case is NSNull: return ["type": "object", "subtype": "null", "value": NSNull()]
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return ["type": "boolean", "value": n.boolValue] }
            return ["type": "number", "value": n, "description": n.stringValue]
        case let s as String: return ["type": "string", "value": s]
        case let a as [Any]: return ["type": "object", "subtype": "array", "value": a, "description": "Array(" + String(a.count) + ")"]
        case let d as [String: Any]: return ["type": "object", "value": d, "description": "Object"]
        default: return ["type": "undefined"]
        }
    }

    private func request(_ address: String, _ type: String, _ method: String, main: Bool) {
        lock.lock(); nextRequest += 1; let rid = String(nextRequest); if main { url = address }; lock.unlock()
        event("Network.requestWillBeSent", ["requestId": rid, "loaderId": rid, "documentURL": url, "frameId": targetId, "type": type,
                                            "request": ["url": address, "method": method, "headers": [String: Any]()], "timestamp": now, "wallTime": now, "initiator": ["type": "other"]])
    }

    // ---- what the page does ----

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let m = message.body as? [String: Any], let u = m["url"] as? String, u.hasPrefix("http") || u.hasPrefix("ws") else { return }
        request(u, m["type"] as? String ?? "Other", m["method"] as? String ?? "GET", main: false)
    }
    func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") {
            request(u, "Document", action.request.httpMethod ?? "GET", main: action.targetFrame?.isMainFrame ?? false)
        }
        decisionHandler(.allow)
    }
    func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if let r = response.response as? HTTPURLResponse, let u = r.url?.absoluteString {
            lock.lock(); nextRequest += 1; let rid = String(nextRequest); lock.unlock()
            var headers = [String: Any]()
            for (k, v) in r.allHeaderFields { headers[CS.str(k)] = CS.str(v) }
            event("Network.responseReceived", ["requestId": rid, "loaderId": rid, "frameId": targetId, "type": "Document", "timestamp": now,
                                               "response": ["url": u, "status": r.statusCode, "statusText": HTTPURLResponse.localizedString(forStatusCode: r.statusCode), "headers": headers, "mimeType": r.mimeType ?? ""]])
        }
        decisionHandler(.allow)
    }
    /// A new window, as Chrome would open a new tab. Its user script and message handler come with the configuration.
    func webView(_ w: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") { request(u, "Document", action.request.httpMethod ?? "GET", main: false) }
        let v = WKWebView(frame: w.frame, configuration: configuration)
        v.navigationDelegate = self
        v.uiDelegate = self
        w.superview?.addSubview(v)
        popups.append(v)
        return v
    }
    func webViewDidClose(_ w: WKWebView) {
        guard w !== web else { return }
        w.removeFromSuperview()
        popups.removeAll { $0 === w }
    }
    func webView(_ w: WKWebView, didCommit n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); let nav = navigation; navigation = nil; url = w.url?.absoluteString ?? url; lock.unlock()
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "loaderId": targetId]) }
        event("Page.frameNavigated", ["frame": ["id": targetId, "loaderId": targetId, "url": url, "securityOrigin": "", "mimeType": "text/html"]])
    }
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); title = w.title ?? ""; url = w.url?.absoluteString ?? url; lock.unlock()
        event("Page.domContentEventFired", ["timestamp": now])
        event("Page.loadEventFired", ["timestamp": now])
    }
    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    private func failed(_ e: Error) {
        lock.lock(); let nav = navigation; navigation = nil; lock.unlock()
        if (e as NSError).code == NSURLErrorCancelled { if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId]) }; return }
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "errorText": "net::ERR_FAILED (" + e.localizedDescription + ")"]) }
    }

    /// Ends the browser: its sessions get a Close.
    func close() {
        lock.lock(); if closed { lock.unlock(); return }; closed = true; let all = sessions; sessions = []; lock.unlock()
        for s in all { s.close() }
        CSDevTools.forget(port)
        CSBrowser.onMain {
            for p in self.popups { p.stopLoading(); p.removeFromSuperview() }
            self.popups = []
            self.web?.stopLoading()
            self.web?.configuration.userContentController.removeScriptMessageHandler(forName: "csNetwork")
            #if canImport(UIKit)
            self.web?.superview?.removeFromSuperview()
            #endif
            self.web = nil
        }
    }
}
#endif

final class ProcessModule {
    let fileName: String, moduleName: String
    init(_ fileName: String) { self.fileName = fileName; moduleName = (fileName as NSString).lastPathComponent }
    var fileVersionInfo: FileVersionInfo { return FileVersionInfo(fileName) }
}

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

/// A user name and password, sent with Basic authentication.
class NetworkCredential {
    var userName: String, password: String, domain: String
    init(_ userName: String? = nil, _ password: String? = nil, _ domain: String? = nil) { self.userName = userName ?? ""; self.password = password ?? ""; self.domain = domain ?? "" }
}

class WebException: InvalidOperationException, @unchecked Sendable {
    let response: HttpWebResponse?
    init(_ message: String, _ response: HttpWebResponse?) { self.response = response; super.init(message, nil) }
}

// ---- XML ----

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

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

class CSCapture: CustomStringConvertible {
    let success: Bool, value: String, index: Int, start: Int
    init(_ range: NSRange, _ text: String) {
        success = range.location != NSNotFound
        let ns = text as NSString
        value = success ? ns.substring(with: range) : ""
        start = success ? range.location : 0
        index = success ? ns.substring(to: range.location).unicodeScalars.count : 0
    }
    var length: Int { return value.unicodeScalars.count }
    var description: String { return value }
}

class CSGroups {
    private let result: NSTextCheckingResult?, text: String
    let count: Int
    private let aliases: [String: [String]]
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) { (self.result, self.text, self.count, self.aliases) = (result, text, result == nil ? 1 : count + 1, aliases) }
    private let none = NSRange(location: NSNotFound, length: 0)
    subscript(_ i: Int) -> CSCapture { return CSCapture(i >= 0 && i < count ? result?.range(at: i) ?? none : none, text) }
    subscript(_ name: String) -> CSCapture { if let i = Int(name) { return self[i] };
        // Of groups with the same name, the one that matched, as in C#.
        for n in aliases[name] ?? [name] { if let r = result?.range(withName: n), r.location != NSNotFound { return CSCapture(r, text) } }
        return CSCapture(none, text)
    }
}

struct RegexOptions: OptionSet {
    let rawValue: Int
    static let none: RegexOptions = []
    static let ignoreCase = RegexOptions(rawValue: 1)
    static let multiline = RegexOptions(rawValue: 2)
    static let compiled = RegexOptions(rawValue: 8)
    static let singleline = RegexOptions(rawValue: 16)
    static let ignorePatternWhitespace = RegexOptions(rawValue: 32)
    static let cultureInvariant = RegexOptions(rawValue: 512)
}

/// http://127.0.0.1:port/json/list and /json/version of the in-app browser, answered without the network.
final class CSDevToolsHTTP: URLProtocol {
    private static let once: Void = { _ = URLProtocol.registerClass(CSDevToolsHTTP.self) }()
    static func register() { _ = once }
    #if canImport(WebKit)
    private static func browser(_ r: URLRequest) -> CSBrowser? {
        guard let u = r.url, let h = u.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(h), let p = u.port, u.scheme?.lowercased() == "http" else { return nil }
        return CSDevTools.browser(p)
    }
    override class func canInit(with request: URLRequest) -> Bool { return browser(request) != nil }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() {
        guard let url = request.url, let b = CSDevToolsHTTP.browser(request) else { client?.urlProtocol(self, didFailWithError: URLError(.cannotConnectToHost)); return }
        let path = url.path.lowercased()
        var body: Any = [String: Any]()
        if path.hasPrefix("/json/version") { body = b.version() }
        else if path == "/json" || path.hasPrefix("/json/list") { body = [b.target()] }
        else if path.hasPrefix("/json/new") { if let q = url.query, !q.isEmpty { b.load(q.removingPercentEncoding ?? q) }; body = b.target() }
        else if path.hasPrefix("/json/activate") || path.hasPrefix("/json/close") { body = "Target is closing" }
        let data = (try? JSONSerialization.data(withJSONObject: body, options: [.fragmentsAllowed])) ?? Data()
        let answer = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json; charset=UTF-8"])!
        client?.urlProtocol(self, didReceive: answer, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }
    #else
    override class func canInit(with request: URLRequest) -> Bool { return false }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() { }
    #endif
    override func stopLoading() { }
}

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

enum SeekOrigin { case begin, current, end }

#if canImport(CommonCrypto)
import CommonCrypto
#endif
#if canImport(UIKit)
import UIKit
#endif
enum CSMediaDownload {
    struct Failure: Error { let message: String; init(_ m: String) { message = m } }

    #if canImport(UIKit)
    /// While a download runs, the screen stays on (a locked phone stops the app), and iOS gives a little more time
    /// if the app is put away. Nested downloads count.
    private static var busy = 0
    private static var task = UIBackgroundTaskIdentifier.invalid
    private static func awake(_ on: Bool) {
        let work = {
            busy += on ? 1 : -1
            if on && busy == 1 {
                UIApplication.shared.isIdleTimerDisabled = true
                task = UIApplication.shared.beginBackgroundTask(withName: "Download") {
                    UIApplication.shared.endBackgroundTask(task); task = .invalid
                }
            }
            if !on && busy == 0 {
                UIApplication.shared.isIdleTimerDisabled = false
                if task != .invalid { UIApplication.shared.endBackgroundTask(task); task = .invalid }
            }
        }
        if Thread.isMainThread { work() } else { DispatchQueue.main.sync(execute: work) }
    }
    /// Waits until the app is on the screen again (up to an hour).
    private static func waitUntilActive() {
        for _ in 0..<3600 {
            var active = false
            DispatchQueue.main.sync { active = UIApplication.shared.applicationState == .active }
            if active { return }
            Thread.sleep(forTimeInterval: 1)
        }
    }
    #else
    private static func awake(_ on: Bool) { }
    private static func waitUntilActive() { }
    #endif
    final class Options {
        // As yt-dlp does, a browser's user agent unless one is given: some servers turn away the app's own.
        var headers = ["User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"]
        var threads = 4
        var retries = 10
        var timeout = 30.0
        var output = ""
        var lines = [String]()
        let lock = NSLock()
        /// Each line as it is written, for a program that reads the output while the download runs.
        var onLine: ((String) -> Void)?
        func log(_ s: String) { lock.lock(); lines.append(s); lock.unlock(); onLine?(s) }
    }

    // ---- the command lines ----

    /// yt-dlp [options] URL: -o, -N, --concurrent-fragments, --add-header, --user-agent, --referer, --retries.
    static func ytDlp(_ args: [String], onLine: ((String) -> Void)? = nil) -> (out: String, err: String, code: Int) {
        let o = Options()
        o.onLine = onLine
        var input: String? = nil, i = 0, afterDashes = false
        let valued: Set<String> = ["--merge-output-format", "--remux-video", "--downloader", "--fragment-retries", "--retry-sleep", "--format", "-f",
                                   "--limit-rate", "-r", "--http-chunk-size", "--external-downloader", "--external-downloader-args", "--ffmpeg-location",
                                   "--cookies", "-P", "--paths", "--sleep-requests", "--throttled-rate", "--audio-format", "--recode-video", "--postprocessor-args"]
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            if afterDashes { input = a; i += 1; continue }
            switch a {
            case "--": afterDashes = true
            case "-o", "--output": o.output = next().replacingOccurrences(of: "%%", with: "%")
            case "-N", "--concurrent-fragments": o.threads = Int(next()) ?? o.threads
            case "--retries", "-R": o.retries = Int(next()) ?? o.retries
            case "--socket-timeout": o.timeout = Double(next()) ?? o.timeout
            case "--add-header":
                let h = next()
                if let c = h.firstIndex(of: ":") { o.headers[String(h[..<c]).trimmingCharacters(in: .whitespaces)] = String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces) }
            case "--user-agent": o.headers["User-Agent"] = next()
            case "--referer": o.headers["Referer"] = next()
            default:
                if valued.contains(a) { _ = next() }
                else if !a.hasPrefix("-") { input = a }
            }
            i += 1
        }
        guard let source = input else { return ("", "ERROR: You must provide at least one URL.\n", 2) }
        if o.output == "" || o.output.contains("%(") { o.output = "video.mp4" }
        return run(source, o, tool: "yt-dlp")
    }

    /// ffmpeg -i input [options] output, for copying a stream into a file (-c copy).
    static func ffmpeg(_ args: [String], onLine: ((String) -> Void)? = nil) -> (out: String, err: String, code: Int) {
        let o = Options()
        o.onLine = onLine
        var input: String? = nil, i = 0, last: String? = nil
        let valued: Set<String> = ["-loglevel", "-v", "-threads", "-protocol_whitelist", "-thread_queue_size", "-probesize", "-analyzeduration", "-f", "-c", "-c:v",
                                   "-c:a", "-codec", "-map", "-bsf:a", "-bsf:v", "-movflags", "-t", "-ss", "-to", "-rw_timeout", "-timeout", "-reconnect",
                                   "-reconnect_streamed", "-reconnect_delay_max", "-max_reload", "-http_persistent", "-allowed_extensions", "-fflags", "-b:v", "-b:a"]
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            switch a {
            case "-i": input = next()
            case "-user_agent": o.headers["User-Agent"] = next()
            case "-referer": o.headers["Referer"] = next()
            case "-headers":
                for line in next().components(separatedBy: "\n") {
                    let h = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let c = h.firstIndex(of: ":") { o.headers[String(h[..<c]).trimmingCharacters(in: .whitespaces)] = String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces) }
                }
            default:
                if valued.contains(a) { _ = next() } else if !a.hasPrefix("-") { last = a }
            }
            i += 1
        }
        guard let source = input, let out = last else { return ("", "At least one output file must be specified\n", 1) }
        o.output = out
        return run(source, o, tool: "ffmpeg")
    }

    private static func run(_ source: String, _ o: Options, tool: String) -> (out: String, err: String, code: Int) {
        do {
            try download(source, o)
            return (o.lines.joined(separator: "\n") + "\n", "", 0)
        } catch let f as Failure {
            return (o.lines.joined(separator: "\n") + "\n", (tool == "yt-dlp" ? "ERROR: " : "") + f.message + "\n", 1)
        } catch {
            return (o.lines.joined(separator: "\n") + "\n", (tool == "yt-dlp" ? "ERROR: " : "") + error.localizedDescription + "\n", 1)
        }
    }

    // ---- downloading ----

    /// The address or file as a URL: file:///..., C:\..., a path or http(s)://...
    static func url(_ s: String) -> URL {
        if let u = URL(string: s), let scheme = u.scheme, scheme.count > 1 { return u }
        return URL(fileURLWithPath: s.replacingOccurrences(of: "\\", with: "/"))
    }
    /// The bytes at an address, tried again a few times.
    static func fetch(_ u: URL, _ o: Options, range: String? = nil) throws -> Data {
        if u.isFileURL { return try Data(contentsOf: u) }
        var lastError = "no answer"
        for attempt in 0...max(0, o.retries) {
            if attempt > 0 { Thread.sleep(forTimeInterval: min(5, 0.5 * pow(2, Double(attempt - 1)))) }
            var r = URLRequest(url: u, timeoutInterval: o.timeout)
            for (k, v) in o.headers { r.setValue(v, forHTTPHeaderField: k) }
            if let range = range { r.setValue("bytes=" + range, forHTTPHeaderField: "Range") }
            let done = DispatchSemaphore(value: 0)
            let box = CSBox<(Data?, URLResponse?, Error?)>((nil, nil, nil))
            URLSession.shared.dataTask(with: r) { d, a, e in box.value = (d, a, e); done.signal() }.resume()
            done.wait()
            if let e = box.value.2 { lastError = e.localizedDescription; continue }
            if let h = box.value.1 as? HTTPURLResponse, !(200..<300).contains(h.statusCode) {
                lastError = "HTTP Error " + String(h.statusCode)
                if h.statusCode == 404 || h.statusCode == 403 || h.statusCode == 410 { break }
                continue
            }
            return box.value.0 ?? Data()
        }
        throw Failure("Unable to download " + u.absoluteString + ": " + lastError)
    }
    static func text(_ u: URL, _ o: Options) throws -> String {
        let d = try fetch(u, o)
        return String(data: d, encoding: .utf8) ?? String(decoding: d, as: UTF8.self)
    }

    /// Downloads many pieces, several at a time, and hands them on in order.
    static func pieces(_ list: [(URL, String?)], _ o: Options, _ label: String, _ each: (Int, Data) throws -> Void) throws {
        let batch = max(1, o.threads)
        var start = 0
        var lastShown = -1
        while start < list.count {
            let end = min(list.count, start + batch)
            var got = [Int: Data](), failed: Error? = nil
            let lock = NSLock(), group = DispatchGroup()
            for k in start..<end {
                group.enter()
                DispatchQueue.global().async {
                    do { let d = try fetch(list[k].0, o, range: list[k].1); lock.lock(); got[k] = d; lock.unlock() }
                    catch { lock.lock(); failed = error; lock.unlock() }
                    group.leave()
                }
            }
            group.wait()
            if let f = failed { throw f }
            for k in start..<end { try each(k, got[k] ?? Data()) }
            start = end
            let pct = Int(Double(start) * 1000 / Double(list.count))
            if pct / 10 != lastShown / 10 || start == list.count {
                lastShown = pct
                o.log(String(format: "[download] %5.1f%% of %@ (frag %d/%d)", Double(pct) / 10, label, start, list.count))
            }
        }
    }

    static func download(_ source: String, _ o: Options) throws {
        awake(true)
        defer { awake(false) }
        let u = url(source)
        let outURL = URL(fileURLWithPath: o.output.replacingOccurrences(of: "\\", with: "/"))
        try? FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        o.log("[generic] Extracting URL: " + source)
        let ext = u.pathExtension.lowercased()
        var head = ""
        if ["m3u8", "m3u", "mpd", ""].contains(ext) || u.isFileURL { head = (try? text(u, o)) ?? "" }
        let work = outURL.deletingLastPathComponent().appendingPathComponent(".part-" + UUID().uuidString)
        clean([outURL.deletingLastPathComponent()])
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        using(work, true)
        defer { try? FileManager.default.removeItem(at: work); using(work, false) }
        if head.hasPrefix("#EXTM3U") { try hls(head, u, o, work, outURL) }
        else if head.contains("<MPD") { try dash(head, u, o, work, outURL) }
        else {
            o.log("[download] Destination: " + outURL.path)
            let d = try fetch(u, o)
            try? FileManager.default.removeItem(at: outURL)
            try d.write(to: outURL)
            o.log("[download] 100% of " + size(d.count))
        }
        o.log("[download] Saved " + outURL.path)
    }
    static func size(_ n: Int) -> String { return String(format: "%.2fMiB", Double(n) / 1048576) }

    // ---- HLS ----

    private static func attributes(_ line: String) -> [String: String] {
        var r = [String: String](), key = "", value = "", inKey = true, quoted = false
        let body = line.split(separator: ":", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
        for c in body {
            if inKey { if c == "=" { inKey = false } else { key.append(c) } }
            else if c == "\"" { quoted.toggle() }
            else if c == "," && !quoted { r[key.trimmingCharacters(in: .whitespaces).uppercased()] = value; key = ""; value = ""; inKey = true }
            else { value.append(c) }
        }
        if !key.isEmpty { r[key.trimmingCharacters(in: .whitespaces).uppercased()] = value }
        return r
    }

    private static func hls(_ text: String, _ base: URL, _ o: Options, _ work: URL, _ out: URL) throws {
        var playlist = text, at = base
        var audio: URL? = nil
        if text.contains("#EXT-X-STREAM-INF") {
            // The best picture, and its audio if that comes apart.
            let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
            var best: (Int, URL, String?)? = nil
            var groups = [String: URL]()
            for (n, l) in lines.enumerated() {
                if l.hasPrefix("#EXT-X-MEDIA:") {
                    let a = attributes(l)
                    if a["TYPE"] == "AUDIO", let g = a["GROUP-ID"], let uri = a["URI"], let u = URL(string: uri, relativeTo: base) {
                        if groups[g] == nil || a["DEFAULT"] == "YES" { groups[g] = u.absoluteURL }
                    }
                }
                if l.hasPrefix("#EXT-X-STREAM-INF:") {
                    let a = attributes(l)
                    let bw = Int(a["BANDWIDTH"] ?? "0") ?? 0
                    if let next = lines[(n + 1)...].first(where: { !$0.isEmpty && !$0.hasPrefix("#") }), let u = URL(string: next, relativeTo: base), bw >= (best?.0 ?? -1) {
                        best = (bw, u.absoluteURL, a["AUDIO"])
                    }
                }
            }
            guard let b = best else { throw Failure("The HLS playlist has no streams.") }
            o.log("[info] Downloading format with bandwidth " + String(b.0))
            at = b.1
            playlist = try self.text(at, o)
            if let g = b.2 { audio = groups[g] }
        }
        let video = try hlsTrack(playlist, at, o, work, "video", "video")
        var tracks = [video]
        if let a = audio { tracks.append(try hlsTrack(try self.text(a, o), a, o, work, "audio", "audio")) }
        // One stream that was repacked is a whole MP4 file already: no second copy is needed.
        if tracks.count == 1, video.pathExtension == "mp4" {
            try? FileManager.default.removeItem(at: out)
            try FileManager.default.moveItem(at: video, to: out)
            return
        }
        try finish(tracks, o, work, out)
    }

    /// One media playlist into one file: .mp4 for fragmented MP4 pieces, or repacked from MPEG-TS.
    private static func hlsTrack(_ text: String, _ base: URL, _ o: Options, _ work: URL, _ name: String, _ label: String) throws -> URL {
        var list = [(URL, String?)]()
        var keys = [(method: String, key: URL?, iv: [UInt8]?)]()
        var initURL: URL? = nil, initRange: String? = nil
        var key: (method: String, key: URL?, iv: [UInt8]?) = ("NONE", nil, nil)
        var sequence = 0, range: String? = nil, lastEnd = 0
        var ivs = [Int]()
        for raw in text.components(separatedBy: .newlines) {
            let l = raw.trimmingCharacters(in: .whitespaces)
            if l.hasPrefix("#EXT-X-MEDIA-SEQUENCE:") { sequence = Int(l.dropFirst(22)) ?? 0 }
            else if l.hasPrefix("#EXT-X-KEY:") {
                let a = attributes(l)
                let iv = a["IV"].flatMap { hex($0) }
                key = (a["METHOD"] ?? "NONE", a["URI"].flatMap { URL(string: $0, relativeTo: base)?.absoluteURL }, iv)
                if key.method != "NONE" && key.method != "AES-128" { throw Failure("This stream is protected with " + key.method + " (DRM), which cannot be saved.") }
            }
            else if l.hasPrefix("#EXT-X-MAP:") {
                let a = attributes(l)
                initURL = a["URI"].flatMap { URL(string: $0, relativeTo: base)?.absoluteURL }
                if let r = a["BYTERANGE"] { let p = r.split(separator: "@"); if p.count == 2, let n = Int(p[0]), let s = Int(p[1]) { initRange = String(s) + "-" + String(s + n - 1) } }
            }
            else if l.hasPrefix("#EXT-X-BYTERANGE:") {
                let p = l.dropFirst(17).split(separator: "@")
                let n = Int(p[0]) ?? 0, s = p.count > 1 ? Int(p[1]) ?? lastEnd : lastEnd
                range = String(s) + "-" + String(s + n - 1); lastEnd = s + n
            }
            else if !l.isEmpty && !l.hasPrefix("#"), let u = URL(string: l, relativeTo: base) {
                list.append((u.absoluteURL, range)); keys.append(key); ivs.append(sequence); sequence += 1; range = nil
            }
        }
        if list.isEmpty { throw Failure("The HLS playlist has no pieces.") }
        o.log("[hlsnative] Total fragments: " + String(list.count))
        var keyCache = [URL: [UInt8]]()
        func decrypt(_ d: Data, _ k: Int) throws -> Data {
            let m = keys[k]
            guard m.method == "AES-128", let ku = m.key else { return d }
            if keyCache[ku] == nil { keyCache[ku] = [UInt8](try fetch(ku, o)) }
            var iv = m.iv ?? [UInt8](repeating: 0, count: 16)
            if m.iv == nil { var n = UInt64(ivs[k]).bigEndian; withUnsafeBytes(of: &n) { for (j, b) in $0.enumerated() { iv[8 + j] = b } } }
            return try aes128(d, keyCache[ku]!, iv)
        }
        var first = Data()
        if let iu = initURL { first = try fetch(iu, o, range: initRange) }
        let probe = try decrypt(try fetch(list[0].0, o, range: list[0].1), 0)
        let isTS = initURL == nil && CSTSRemux.start([UInt8](probe.prefix(65536))) != nil
        if isTS {
            let file = work.appendingPathComponent(name + ".mp4")
            let remux = try CSTSRemux(file)
            try pieces(list, o, label) { k, d in try remux.add(try decrypt(d, k)) }
            if !remux.otherSound.isEmpty { o.log("WARNING: The sound of this stream is not AAC, so the video is saved without it.") }
            try remux.finish()
            return file
        }
        let file = work.appendingPathComponent(name + ".m4s")
        FileManager.default.createFile(atPath: file.path, contents: first)
        let h = try FileHandle(forWritingTo: file)
        defer { try? h.close() }
        h.seekToEndOfFile()
        try pieces(list, o, label) { k, d in h.write(try decrypt(d, k)) }
        return file
    }

    private static func hex(_ s: String) -> [UInt8]? {
        var t = s.lowercased(); if t.hasPrefix("0x") { t.removeFirst(2) }
        var r = [UInt8](), i = t.startIndex
        while i < t.endIndex { let j = t.index(i, offsetBy: 2, limitedBy: t.endIndex) ?? t.endIndex; guard let b = UInt8(t[i..<j], radix: 16) else { return nil }; r.append(b); i = j }
        return r.count == 16 ? r : nil
    }
    private static func aes128(_ d: Data, _ key: [UInt8], _ iv: [UInt8]) throws -> Data {
        #if canImport(CommonCrypto)
        var out = [UInt8](repeating: 0, count: d.count + 16), moved = 0
        let status = d.withUnsafeBytes { p in CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding), key, key.count, iv, p.baseAddress, d.count, &out, out.count, &moved) }
        if status != kCCSuccess { throw Failure("A piece of the stream could not be decrypted.") }
        return Data(out.prefix(moved))
        #else
        throw Failure("This system cannot decrypt AES-128 streams.")
        #endif
    }

    // ---- DASH ----

    /// A small XML tree, enough for an MPD.
    final class Node {
        let name: String; var attributes: [String: String]; var children = [Node](); var text = ""; weak var parent: Node?
        init(_ name: String, _ attributes: [String: String]) { self.name = name; self.attributes = attributes }
        func all(_ n: String) -> [Node] { return children.filter { $0.name == n } }
        func first(_ n: String) -> Node? { return children.first { $0.name == n } }
        /// An attribute here or on a parent: SegmentTemplate and the like are inherited.
        func inherited(_ n: String) -> Node? { var p: Node? = self; while let x = p { if let f = x.first(n) { return f }; p = x.parent }; return nil }
    }
    private final class TreeMaker: NSObject, XMLParserDelegate {
        let root = Node("#root", [:]); var current: Node
        override init() { current = root }
        func parser(_ p: XMLParser, didStartElement e: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
            let n = Node(e.split(separator: ":").last.map(String.init) ?? e, a); n.parent = current; current.children.append(n); current = n
        }
        func parser(_ p: XMLParser, didEndElement e: String, namespaceURI: String?, qualifiedName: String?) { current = current.parent ?? root }
        func parser(_ p: XMLParser, foundCharacters s: String) { current.text += s }
    }
    /// PT1H2M3.5S in seconds.
    private static func seconds(_ s: String?) -> Double {
        guard let s = s?.uppercased(), s.hasPrefix("P") else { return 0 }
        var total = 0.0, number = "", time = false
        for c in s.dropFirst() {
            if c == "T" { time = true; continue }
            if c.isNumber || c == "." { number.append(c); continue }
            let v = Double(number) ?? 0; number = ""
            switch c { case "D": total += v * 86400; case "H": total += v * 3600; case "M": total += time ? v * 60 : v * 2592000; case "S": total += v; default: break }
        }
        return total
    }
    private static func fill(_ template: String, _ id: String, _ bandwidth: String, number: Int, time: Int) -> String {
        var r = template.replacingOccurrences(of: "$RepresentationID$", with: id).replacingOccurrences(of: "$Bandwidth$", with: bandwidth).replacingOccurrences(of: "$$", with: "$")
        for (name, value) in [("Number", number), ("Time", time)] {
            while let a = r.range(of: "$" + name) {
                guard let b = r[a.upperBound...].firstIndex(of: "$") else { break }
                let format = String(r[a.upperBound..<b])
                var v = String(value)
                if format.hasPrefix("%0"), let w = Int(format.dropFirst(2).dropLast()) { v = String(repeating: "0", count: max(0, w - v.count)) + v }
                r.replaceSubrange(a.lowerBound...b, with: v)
            }
        }
        return r
    }

    private static func dash(_ text: String, _ source: URL, _ o: Options, _ work: URL, _ out: URL) throws {
        let parser = XMLParser(data: Data(text.utf8)), maker = TreeMaker()
        parser.delegate = maker
        guard parser.parse(), let mpd = maker.root.first("MPD") else { throw Failure("The MPD manifest could not be read: " + (parser.parserError?.localizedDescription ?? "")) }
        guard let period = mpd.first("Period") else { throw Failure("The MPD manifest has no Period.") }
        if mpd.attributes["type"] == "dynamic" { throw Failure("Live DASH streams cannot be saved.") }
        let total = seconds(period.attributes["duration"] ?? mpd.attributes["mediaPresentationDuration"])
        func base(_ n: Node) -> URL {
            var chain = [String](); var p: Node? = n
            while let x = p { if let b = x.first("BaseURL")?.text.trimmingCharacters(in: .whitespacesAndNewlines), !b.isEmpty { chain.insert(b, at: 0) }; p = x.parent }
            var u = source
            for b in chain { u = URL(string: b, relativeTo: u)?.absoluteURL ?? u }
            return u
        }
        var tracks = [URL]()
        for kind in ["video", "audio"] {
            let sets = period.all("AdaptationSet").filter { s in
                let t = (s.attributes["contentType"] ?? s.attributes["mimeType"] ?? s.all("Representation").first?.attributes["mimeType"] ?? "").lowercased()
                return t.hasPrefix(kind)
            }
            let all = sets.flatMap { s in s.all("Representation") }
            // VP9, AV1 and Opus do not play on every iPhone: taken only when there is nothing else.
            let plays = all.filter { r in
                let codec = (r.attributes["codecs"] ?? r.parent?.attributes["codecs"] ?? "").lowercased()
                return !["vp8", "vp9", "vp08", "vp09", "av01", "opus", "vorbis"].contains { codec.hasPrefix($0) }
            }
            let reps = plays.isEmpty ? all : plays
            guard let rep = reps.max(by: { (Int($0.attributes["bandwidth"] ?? "0") ?? 0) < (Int($1.attributes["bandwidth"] ?? "0") ?? 0) }) else { continue }
            if rep.inherited("ContentProtection") != nil || rep.parent?.first("ContentProtection") != nil { throw Failure("This stream is protected with DRM, which cannot be saved.") }
            let id = rep.attributes["id"] ?? "", bw = rep.attributes["bandwidth"] ?? "0"
            let at = base(rep)
            var list = [(URL, String?)]()
            if let t = rep.inherited("SegmentTemplate") {
                let scale = Double(t.attributes["timescale"] ?? "1") ?? 1
                var number = Int(t.attributes["startNumber"] ?? "1") ?? 1
                if let i = t.attributes["initialization"], let u = URL(string: fill(i, id, bw, number: 0, time: 0), relativeTo: at) { list.append((u.absoluteURL, nil)) }
                let media = t.attributes["media"] ?? ""
                if let timeline = t.first("SegmentTimeline") {
                    var time = 0
                    for s in timeline.all("S") {
                        if let st = s.attributes["t"], let v = Int(st) { time = v }
                        let d = Int(s.attributes["d"] ?? "0") ?? 0
                        var repeats = Int(s.attributes["r"] ?? "0") ?? 0
                        if repeats < 0 { repeats = d > 0 ? Int(ceil((total * scale - Double(time)) / Double(d))) - 1 : 0 }
                        for _ in 0...max(0, repeats) {
                            if let u = URL(string: fill(media, id, bw, number: number, time: time), relativeTo: at) { list.append((u.absoluteURL, nil)) }
                            time += d; number += 1
                        }
                    }
                } else {
                    let d = Double(t.attributes["duration"] ?? "0") ?? 0
                    let count = d > 0 ? Int(ceil(total * scale / d)) : 0
                    for k in 0..<count { if let u = URL(string: fill(media, id, bw, number: number + k, time: Int(Double(k) * d)), relativeTo: at) { list.append((u.absoluteURL, nil)) } }
                }
            } else if let l = rep.inherited("SegmentList") {
                if let i = l.first("Initialization") {
                    let u = i.attributes["sourceURL"].flatMap { URL(string: $0, relativeTo: at)?.absoluteURL } ?? at
                    list.append((u, i.attributes["range"]))
                }
                for s in l.all("SegmentURL") {
                    let u = s.attributes["media"].flatMap { URL(string: $0, relativeTo: at)?.absoluteURL } ?? at
                    list.append((u, s.attributes["mediaRange"]))
                }
            } else {
                // One file for the whole track (SegmentBase).
                list.append((at, nil))
            }
            if list.isEmpty { continue }
            o.log("[dashsegments] Total fragments: " + String(list.count) + " (" + kind + ", " + bw + " bit/s)")
            let file = work.appendingPathComponent(kind + ".m4s")
            FileManager.default.createFile(atPath: file.path, contents: nil)
            let h = try FileHandle(forWritingTo: file)
            try pieces(list, o, kind) { _, d in h.write(d) }
            try? h.close()
            tracks.append(file)
        }
        if tracks.isEmpty { throw Failure("The MPD manifest has no video or audio.") }
        try finish(tracks, o, work, out)
    }

    // ---- into one MP4 ----

    /// The tracks into one MP4 without re-encoding; one track that is already MP4 is moved as it is if that fails.
    // ---- room on the phone ----

    /// The working folders of downloads running now.
    private static var working = Set<String>()
    private static let workingLock = NSLock()
    private static func using(_ folder: URL, _ on: Bool) {
        workingLock.lock(); if on { working.insert(folder.path) } else { working.remove(folder.path) }; workingLock.unlock()
    }
    /// Removes the working folders (.part-...) that a download stopped by iOS, a crash or a full phone left behind:
    /// each can hold a whole movie.
    static func clean(_ extra: [URL]) {
        var folders = extra
        if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { folders.append(d) }
        folders.append(URL(fileURLWithPath: NSTemporaryDirectory()))
        workingLock.lock(); let busy = working; workingLock.unlock()
        for folder in Set(folders.map { $0.standardizedFileURL }) {
            for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasPrefix(".part-") {
                let item = folder.appendingPathComponent(name)
                if !busy.contains(item.path) { try? FileManager.default.removeItem(at: item) }
            }
        }
    }
    /// The bytes free for the app on the phone.
    static func free(_ at: URL) -> Int64? {
        #if os(iOS)
        if let v = try? at.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage { return v }
        #endif
        if let v = try? at.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity { return Int64(v) }
        return nil
    }
    static func size(_ u: URL) -> Int64 { return Int64((try? u.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
    static func megabytes(_ n: Int64) -> String { return String(max(1, n / 1_000_000)) + " MB" }

    static func finish(_ tracks: [URL], _ o: Options, _ work: URL, _ out: URL) throws {
        o.log("[Merger] Merging formats into \"" + out.path + "\"")
        // Putting video and audio together writes a new file as big as both: check there is room first.
        if tracks.count > 1 {
            let needed = tracks.reduce(Int64(0)) { $0 + size($1) } + 50_000_000
            if let have = free(out.deletingLastPathComponent()), have < needed {
                throw Failure("The phone is too full to save the video: it needs about " + megabytes(needed - have) + " more free space. Free some space (Settings, General, iPhone Storage) and try again.")
            }
        }
        try? FileManager.default.removeItem(at: out)
        do { try merge(tracks, out) }
        catch {
            if tracks.count == 1, FileManager.default.fileExists(atPath: tracks[0].path) { try FileManager.default.moveItem(at: tracks[0], to: out); CSMp4Tag.fix(out); return }
            throw error
        }
    }
    static func merge(_ tracks: [URL], _ out: URL) throws {
        let total = tracks.reduce(Int64(0)) { $0 + size($1) }
        let mix = AVMutableComposition()
        for t in tracks {
            // A fragmented MP4 needs the .mp4 name for AVFoundation to read it.
            var file = t
            if t.pathExtension != "mp4" { file = t.deletingPathExtension().appendingPathExtension("mp4"); try? FileManager.default.removeItem(at: file); try FileManager.default.moveItem(at: t, to: file) }
            CSMp4Tag.fix(file)
            let asset = AVURLAsset(url: file)
            let range = CMTimeRange(start: .zero, duration: asset.duration)
            for source in asset.tracks where source.mediaType == .video || source.mediaType == .audio {
                guard let target = mix.addMutableTrack(withMediaType: source.mediaType, preferredTrackID: kCMPersistentTrackID_Invalid) else { continue }
                try target.insertTimeRange(range, of: source, at: .zero)
                target.preferredTransform = source.preferredTransform
            }
        }
        if mix.tracks.isEmpty { throw Failure("The downloaded stream has no video or audio that this phone can read.") }
        // iOS stops an export when the app goes to the background ("Operation Interrupted"): then it waits until
        // the app is back and tries again, so the download is not lost.
        for attempt in 1...5 {
            try? FileManager.default.removeItem(at: out)
            guard let export = AVAssetExportSession(asset: mix, presetName: AVAssetExportPresetPassthrough) else { throw Failure("The video could not be saved as MP4.") }
            export.outputURL = out
            export.outputFileType = .mp4
            export.shouldOptimizeForNetworkUse = true
            let done = DispatchSemaphore(value: 0)
            export.exportAsynchronously { done.signal() }
            done.wait()
            if export.status == .completed { return }
            let e = export.error as NSError?
            if e?.domain == AVFoundationErrorDomain && e?.code == -11807 {  // AVError.diskFull
                throw Failure("The phone is too full to save the video (it needs about " + megabytes(total) + " free while saving). Free some space (Settings, General, iPhone Storage) and try again.")
            }
            let interrupted = e?.domain == AVFoundationErrorDomain && e?.code == -11847  // AVError.operationInterrupted (iOS only by name)
            if !interrupted || attempt == 5 {
                var why = "unknown error"
                if let e = e { why = "\(e.localizedDescription) (\(e.domain) \(e.code))" }
                throw Failure("The video could not be saved as MP4: " + why)
            }
            waitUntilActive()
        }
    }
}

#if canImport(UIKit)
import UIKit
enum CSApplication {
    static func open(_ url: URL) { UIApplication.shared.open(url) }
    /// false keeps the screen on.
    static func idle(_ allowed: Bool) { UIApplication.shared.isIdleTimerDisabled = !allowed }
}
#endif

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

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

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

/// MPEG-TS (H.264 or HEVC video, AAC audio) into an MP4 file without re-encoding, a piece at a time.
/// It reads the stream itself and leaves the file to CSMp4Writer, so it does not depend on AVAssetWriter, which
/// gives up on a whole movie ("The operation could not be completed") when one time in the stream is not after the last.
final class CSTSRemux {
    private let out: CSMp4Writer
    private var pmt = -1, videoPid = -1, audioPid = -1, hevc = false
    private var pes = [Int: [UInt8]]()
    private var sets = [[UInt8]]()
    private var seenKey = false
    private var cut = [UInt8]()
    private var skip = 0
    /// Kinds of sound in the stream that are not AAC, and so are not in the file.
    private(set) var otherSound = [Int]()

    init(_ file: URL) throws { out = try CSMp4Writer(file) }

    /// Where the packets begin: each is 188 bytes and starts with 0x47. Some servers put other bytes before them.
    static func start(_ b: [UInt8], _ from: Int = 0) -> Int? {
        var i = from
        while i + 188 <= b.count {
            if b[i] == 0x47 && (i + 188 >= b.count || b[i + 188] == 0x47) && (i + 376 >= b.count || b[i + 376] == 0x47) { return i }
            i += 1
        }
        return nil
    }

    /// One piece of the stream.
    func add(_ d: Data) throws {
        let b = [UInt8](d)
        var i = 0
        while i + 188 <= b.count {
            if b[i] != 0x47 { guard let next = CSTSRemux.start(b, i) else { break }; i = next }
            packet(b, i)
            i += 188
        }
        try out.flush()
    }
    func finish() throws {
        for pid in Array(pes.keys) { if let p = pes[pid], !p.isEmpty { complete(pid, p) } }
        pes = [:]
        try out.flush()
        guard out.hasSamples else { throw CSMediaDownload.Failure("The stream has no H.264, HEVC or AAC that can be saved as MP4.") }
        if videoPid >= 0 && !seenKey { throw CSMediaDownload.Failure("The video in the stream has no picture to start from.") }
        try out.finish()
    }

    private func packet(_ b: [UInt8], _ from: Int) {
        let end = from + 188
        let start = b[from + 1] & 0x40 != 0
        let pid = Int(b[from + 1] & 0x1F) << 8 | Int(b[from + 2])
        let field = (b[from + 3] >> 4) & 3
        var at = from + 4
        if field == 2 || field == 3 { at += 1 + Int(b[from + 4]) }
        guard field == 1 || field == 3, at < end else { return }
        if pid == 0 || pid == pmt {
            guard start else { return }
            let s = at + 1 + Int(b[at])
            guard s + 12 <= end else { return }
            // Program Association Table: where the Program Map Table is.
            if pid == 0 { if b[s] == 0 { pmt = Int(b[s + 10] & 0x1F) << 8 | Int(b[s + 11]) }; return }
            guard b[s] == 2 else { return }
            let length = Int(b[s + 1] & 0x0F) << 8 | Int(b[s + 2])
            var k = s + 12 + (Int(b[s + 10] & 0x0F) << 8 | Int(b[s + 11]))
            let stop = min(end, s + 3 + length - 4)
            var video = -1, audio = -1, isHevc = false, other = [Int]()
            while k + 5 <= stop {
                let type = Int(b[k]), epid = Int(b[k + 1] & 0x1F) << 8 | Int(b[k + 2])
                if (type == 0x1B || type == 0x24) && video < 0 { video = epid; isHevc = type == 0x24 }
                else if type == 0x0F { if audio < 0 { audio = epid } }
                else if [0x03, 0x04, 0x11, 0x81, 0x87].contains(type) { other.append(type) }
                k += 5 + (Int(b[k + 3] & 0x0F) << 8 | Int(b[k + 4]))
            }
            // After a join the same video can go on under another number.
            if video >= 0 && video != videoPid && (videoPid < 0 || isHevc == hevc) { move(videoPid); videoPid = video; hevc = isHevc }
            if audio >= 0 && audio != audioPid { move(audioPid); audioPid = audio }
            if audioPid < 0 { otherSound = other }
            return
        }
        guard pid == videoPid || pid == audioPid else { return }
        if start {
            if let old = pes[pid], !old.isEmpty { complete(pid, old) }
            pes[pid] = Array(b[at..<end])
        } else if pes[pid] != nil { pes[pid]!.append(contentsOf: b[at..<end]) }
    }
    private func move(_ pid: Int) { if let old = pes.removeValue(forKey: pid), !old.isEmpty { complete(pid, old) } }

    private static func time(_ b: [UInt8], _ i: Int) -> Int64 {
        return Int64(b[i] & 0x0E) << 29 | Int64(b[i + 1]) << 22 | Int64(b[i + 2] & 0xFE) << 14 | Int64(b[i + 3]) << 7 | Int64(b[i + 4]) >> 1
    }

    /// A whole PES packet: one picture, or several AAC frames.
    private func complete(_ pid: Int, _ b: [UInt8]) {
        guard b.count > 9, b[0] == 0, b[1] == 0, b[2] == 1 else { return }
        let flags = b[7], body = 9 + Int(b[8])
        guard body <= b.count else { return }
        let hasTime = flags & 0x80 != 0 && body >= 14
        // A length that is given is kept to: what follows it is padding.
        let length = Int(b[4]) << 8 | Int(b[5])
        let stop = length > 0 ? min(b.count, 6 + length) : b.count
        guard body < stop else { return }
        if pid == audioPid { frames(Array(b[body..<stop]), hasTime ? CSTSRemux.time(b, 9) : nil); return }
        guard hasTime else { return }
        let pts = CSTSRemux.time(b, 9)
        picture(b, body, stop, pts, flags & 0x40 != 0 && body >= 19 ? CSTSRemux.time(b, 14) : pts)
    }

    private func picture(_ b: [UInt8], _ from: Int, _ to: Int, _ pts: Int64, _ dts: Int64) {
        // Annex B start codes into 4-byte lengths; what the decoder must know first goes to the header of the file.
        var units = [Range<Int>](), i = from, begin = -1
        func close(_ at: Int) { var e = at; while e > begin && b[e - 1] == 0 { e -= 1 }; if begin >= 0 && e > begin { units.append(begin..<e) } }
        while i + 3 <= to {
            if b[i + 2] > 1 { i += 3; continue }
            if b[i] == 0 && b[i + 1] == 0 && b[i + 2] == 1 { close(i); i += 3; begin = i } else { i += 1 }
        }
        close(to)
        var sample = [UInt8](), key = false, pictures = false
        sample.reserveCapacity(to - from + 16)
        for u in units {
            let type = hevc ? Int(b[u.lowerBound] >> 1) & 0x3F : Int(b[u.lowerBound] & 0x1F)
            if type == (hevc ? 35 : 9) { continue }
            if hevc ? (32...34).contains(type) : (type == 7 || type == 8) {
                let set = Array(b[u])
                if sets.contains(set) { continue }
                // Before the first picture they go to the header; a new one later stays with its picture.
                if !seenKey { sets.append(set); continue }
            } else if hevc ? type < 32 : (1...5).contains(type) { pictures = true }
            if hevc ? (16...21).contains(type) : type == 5 { key = true }
            // Open groups: an I picture with its settings before it is also a place to start.
            if !hevc && type == 6 && !key && CSTSRemux.recovery(b, u) { key = true }
            let n = u.count
            sample += [UInt8(n >> 24 & 255), UInt8(n >> 16 & 255), UInt8(n >> 8 & 255), UInt8(n & 255)]
            sample += b[u]
        }
        guard pictures else { return }
        if !seenKey {
            guard key, out.setVideo(hevc: hevc, sets: sets) else { return }
            seenKey = true
        }
        out.video(sample, pts: pts, dts: dts, key: key)
    }
    /// An SEI message that says the picture can be started from.
    private static func recovery(_ b: [UInt8], _ u: Range<Int>) -> Bool {
        var i = u.lowerBound + 1
        while i + 2 < u.upperBound {
            var type = 0, size = 0
            while i < u.upperBound && b[i] == 255 { type += 255; i += 1 }
            if i >= u.upperBound { return false }
            type += Int(b[i]); i += 1
            while i < u.upperBound && b[i] == 255 { size += 255; i += 1 }
            if i >= u.upperBound { return false }
            size += Int(b[i]); i += 1
            if type == 6 { return i < u.upperBound && b[i] & 0x80 != 0 }
            i += size
        }
        return false
    }

    private func frames(_ new: [UInt8], _ pts: Int64?) {
        // The last frame can go on in the next packet.
        let old = cut.count, body = cut + new
        cut = []
        var i = 0, time = pts
        while i + 7 <= body.count {
            let rate = Int(body[i + 2] >> 2) & 0x0F
            let length = Int(body[i + 3] & 3) << 11 | Int(body[i + 4]) << 3 | Int(body[i + 5] >> 5)
            let header = body[i + 1] & 1 == 1 ? 7 : 9
            guard body[i] == 0xFF, body[i + 1] & 0xF6 == 0xF0, rate < 13, length > header else { i += 1; continue }
            // The next frame must begin where this one ends; if not, these bytes only look like a beginning.
            if i + length + 1 < body.count && !(body[i + length] == 0xFF && body[i + length + 1] & 0xF6 == 0xF0) { i += 1; continue }
            if i + length > body.count { break }
            out.setAudio(objectType: Int(body[i + 2] >> 6) + 1, rate: rate, channels: Int(body[i + 2] & 1) << 2 | Int(body[i + 3] >> 6))
            if i >= old, let t = time { skip = out.audioTime(t); time = nil }
            if skip > 0 { skip -= 1 } else { out.audio(body[(i + header)..<(i + length)]) }
            i += length
        }
        if i < body.count { cut = Array(body[i...]); if cut.count > 8192 { cut = [] } }
    }
}

/// HEVC video in an MP4 is marked hev1 or hvc1. The video is the same, but Apple only plays hvc1.
/// This changes the mark in the file (4 bytes), as ffmpeg does with -tag:v hvc1.
enum CSMp4Tag {
    /// Gives back how many marks were changed.
    @discardableResult static func fix(_ file: URL) -> Int {
        guard let h = try? FileHandle(forUpdating: file) else { return 0 }
        defer { try? h.close() }
        guard let end = try? h.seekToEnd() else { return 0 }
        var at: UInt64 = 0, changed = 0
        // The boxes of the file: only the header (moov) is read, never the video itself.
        while at + 8 <= end {
            guard (try? h.seek(toOffset: at)) != nil, let head = try? h.read(upToCount: 16), head.count >= 8 else { break }
            let b = [UInt8](head)
            var size = number(b, 0, 4)
            if size == 1 { if b.count < 16 { break }; size = number(b, 8, 8) } else if size == 0 { size = end - at }
            if size < 8 || size > end - at { break }
            if name(b, 4) == "moov", size < 200_000_000 {
                guard (try? h.seek(toOffset: at)) != nil, let d = try? h.read(upToCount: Int(size)) else { break }
                for (place, tag) in marks([UInt8](d)) {
                    if (try? h.seek(toOffset: at + UInt64(place))) != nil, (try? h.write(contentsOf: Data(tag.utf8))) != nil { changed += 1 }
                }
            }
            at += size
        }
        return changed
    }
    private static func number(_ b: [UInt8], _ at: Int, _ count: Int) -> UInt64 { return b[at..<(at + count)].reduce(UInt64(0)) { ($0 & 0x00FF_FFFF_FFFF_FFFF) << 8 | UInt64($1) } }
    private static func name(_ b: [UInt8], _ at: Int) -> String { return String(decoding: b[at..<(at + 4)], as: UTF8.self) }
    /// Where the marks are in a moov box, and what they should be.
    static func marks(_ b: [UInt8]) -> [(Int, String)] {
        var found = [(Int, String)]()
        func boxes(_ from: Int, _ to: Int, _ each: (String, Int, Int) -> Void) {
            var i = from
            while i + 8 <= to {
                var size = Int(truncatingIfNeeded: number(b, i, 4)), header = 8
                if size == 1, i + 16 <= to { size = Int(truncatingIfNeeded: number(b, i + 8, 8)); header = 16 } else if size == 0 { size = to - i }
                if size < header || size > to - i { return }
                each(name(b, i + 4), i, header)
                i += size
            }
        }
        func length(_ i: Int, _ to: Int) -> Int { let n = Int(truncatingIfNeeded: number(b, i, 4)); return n == 0 ? to : n == 1 ? i + Int(truncatingIfNeeded: number(b, i + 8, 8)) : i + n }
        func inside(_ from: Int, _ to: Int) {
            boxes(from, to) { kind, i, header in
                let stop = Swift.min(to, length(i, to))
                if ["moov", "trak", "mdia", "minf", "stbl"].contains(kind) { inside(i + header, stop) }
                // stsd: 8 bytes, then the kinds of video or sound in the track.
                if kind == "stsd" {
                    boxes(i + header + 8, stop) { entry, e, _ in
                        if entry == "hev1" { found.append((e + 4, "hvc1")) }
                        if entry == "dvhe" { found.append((e + 4, "dvh1")) }
                    }
                }
            }
        }
        inside(0, b.count)
        return found
    }
}

/// Writes one video and one AAC track into an MP4 file. The samples go to the file as they come; the header comes last.
final class CSMp4Writer {
    private final class Track {
        var sizes = [UInt32](), steps = [UInt32](), shifts = [Int32](), keys = [UInt32]()
        var chunks = [(at: UInt64, count: UInt32)]()
        /// The time of the first and the last sample, in the time of the stream (1/90000 s) without its jumps.
        var first: Int64 = 0, last: Int64 = 0
        /// The latest time at which a picture is shown.
        var latest: Int64 = 0
        var offset: Int64?
        var seen = false
    }
    private static let rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]
    private let handle: FileHandle
    private var at: UInt64 = 0, dataStart: UInt64 = 0
    private var buffer = Data()
    private var lastTrack: Track?
    private let v = Track(), a = Track()
    private var offset: Int64 = 0
    private var videoEntry = [UInt8](), width = 0, height = 0
    private var sound: (objectType: Int, rate: Int, channels: Int)?
    private var ticks: Int64 = 0

    init(_ file: URL) throws {
        try? FileManager.default.removeItem(at: file)
        guard FileManager.default.createFile(atPath: file.path, contents: nil) else { throw CSMediaDownload.Failure("The video could not be saved: " + file.path + " cannot be made.") }
        handle = try FileHandle(forWritingTo: file)
        let head = CSMp4Writer.box("ftyp", Array("isom".utf8) + CSMp4Writer.n32(0x200) + Array("isomiso2mp41".utf8))
        dataStart = UInt64(head.count)
        // mdat with a 64-bit size, filled in at the end.
        buffer.append(contentsOf: head + CSMp4Writer.n32(1) + Array("mdat".utf8) + [UInt8](repeating: 0, count: 8))
        at = UInt64(buffer.count)
    }
    deinit { try? handle.close() }
    var hasSamples: Bool { return !v.sizes.isEmpty || !a.sizes.isEmpty }

    private func write(_ d: Data) throws {
        do { try handle.write(contentsOf: d) }
        catch {
            let e = error as NSError
            let under = (e.userInfo[NSUnderlyingErrorKey] as? NSError) ?? e
            if e.code == 640 || under.code == 28 { throw CSMediaDownload.Failure("The phone is too full to save the video. Free some space (Settings, General, iPhone Storage) and try again.") }
            throw CSMediaDownload.Failure("The video could not be saved: " + e.localizedDescription + " (" + e.domain + " " + String(e.code) + ")")
        }
    }
    func flush() throws {
        if !buffer.isEmpty { try write(buffer); buffer = Data() }
        lastTrack = nil
    }
    private func put(_ t: Track, _ d: ArraySlice<UInt8>) {
        if t === lastTrack { t.chunks[t.chunks.count - 1].count += 1 } else { t.chunks.append((at, 1)); lastTrack = t }
        buffer.append(contentsOf: d)
        at += UInt64(d.count)
        t.sizes.append(UInt32(d.count))
    }

    /// The time of the stream without its jumps: after an advertisement or a join it can begin again anywhere, and it
    /// starts at 0 again after 26 hours. Both tracks jump, but not at the same moment, so each changes over by itself.
    private func steady(_ raw: Int64, _ t: Track) -> Int64 {
        guard t.seen else { t.seen = true; t.offset = offset; return raw + offset }
        func near(_ o: Int64) -> Bool { let d = raw + o - t.last; return d > -90_000 && d < 900_000 }
        if let o = t.offset, near(o) { return raw + o }
        if !near(offset) { offset = t.last + 3000 - raw }
        t.offset = offset
        return raw + offset
    }

    func video(_ sample: [UInt8], pts: Int64, dts: Int64, key: Bool) {
        var shift = pts - dts
        if shift < -(1 << 32) { shift += 1 << 33 } else if shift > 1 << 32 { shift -= 1 << 33 }
        let start = !v.seen
        let wanted = steady(dts, v)
        // Each picture comes after the one before it, whatever the stream says; it is still shown at its own time.
        let time = start ? wanted : max(wanted, v.last + 1)
        if start { v.first = time } else { v.steps.append(UInt32(time - v.last)) }
        v.last = time
        v.shifts.append(Int32(clamping: shift + wanted - time))
        v.latest = start ? wanted + shift : max(v.latest, wanted + shift)
        if key { v.keys.append(UInt32(v.sizes.count + 1)) }
        put(v, sample[...])
    }

    /// The time of the next AAC frame. AAC frames follow each other without a gap, so it only matters when the stream
    /// left something out (then the last frame is made longer) or repeats something: gives back how many frames to skip.
    func audioTime(_ raw: Int64) -> Int {
        guard let s = sound else { return 0 }
        let start = !a.seen
        if !start { a.last = a.first + ticks * 90_000 / Int64(s.rate) }
        let time = steady(raw, a)
        if start { a.first = time; a.last = time; return 0 }
        let off = time - a.last
        if off > 4500, !a.steps.isEmpty { let n = off * Int64(s.rate) / 90_000; a.steps[a.steps.count - 1] += UInt32(n); ticks += n }
        return off < -4500 ? Int(-off * Int64(s.rate) / 90_000 / 1024) : 0
    }
    func audio(_ frame: ArraySlice<UInt8>) {
        guard a.seen else { return }
        a.steps.append(1024)
        ticks += 1024
        put(a, frame)
    }
    func setAudio(objectType: Int, rate: Int, channels: Int) { if sound == nil { sound = (objectType, CSMp4Writer.rates[rate], channels) } }

    // ---- the header ----

    private static func n16(_ n: Int) -> [UInt8] { return [UInt8(n >> 8 & 255), UInt8(n & 255)] }
    private static func n32(_ n: Int) -> [UInt8] { return [UInt8(n >> 24 & 255), UInt8(n >> 16 & 255), UInt8(n >> 8 & 255), UInt8(n & 255)] }
    private static func n64(_ n: UInt64) -> [UInt8] { return (0..<8).map { UInt8(n >> UInt64(56 - 8 * $0) & 255) } }
    private static func box(_ name: String, _ parts: [UInt8]...) -> [UInt8] {
        var r = n32(8 + parts.reduce(0) { $0 + $1.count }) + Array(name.utf8)
        for p in parts { r += p }
        return r
    }
    private static let matrix: [UInt8] = n32(0x10000) + n32(0) + n32(0) + n32(0) + n32(0x10000) + n32(0) + n32(0) + n32(0) + n32(0x40000000)

    func finish() throws {
        try flush()
        let end = at
        // The last picture stays as long as pictures do here.
        let usual = v.sizes.count > 1 ? max(1, (v.last - v.first) / Int64(v.sizes.count - 1)) : 3000
        if !v.sizes.isEmpty { v.steps.append(UInt32(usual)) }
        var tracks = [[UInt8]](), longest = 0
        // Both tracks begin at the first thing seen or heard.
        let videoStart = v.sizes.isEmpty ? Int64.max : v.first + Int64(v.shifts[0]), audioStart = a.sizes.isEmpty ? Int64.max : a.first
        let zero = min(videoStart, audioStart)
        if !v.sizes.isEmpty {
            let length = Int(v.last - v.first + usual), shown = max(1, Int(v.latest - videoStart + usual))
            tracks.append(trak(v, 1, scale: 90_000, length: length, shown: shown, wait: Int(videoStart - zero), from: max(0, Int(v.shifts[0])), entry: videoEntry, isVideo: true))
            longest = max(longest, shown + Int(videoStart - zero))
        }
        if !a.sizes.isEmpty, let s = sound {
            let shown = Int(ticks * 90_000 / Int64(s.rate))
            tracks.append(trak(a, 2, scale: s.rate, length: Int(ticks), shown: shown, wait: Int(audioStart - zero), from: 0, entry: audioEntry(s), isVideo: false))
            longest = max(longest, shown + Int(audioStart - zero))
        }
        let mvhd = CSMp4Writer.box("mvhd", CSMp4Writer.n32(0) + CSMp4Writer.n32(0) + CSMp4Writer.n32(0) + CSMp4Writer.n32(90_000) + CSMp4Writer.n32(longest),
                                   CSMp4Writer.n32(0x10000) + CSMp4Writer.n16(0x100) + [UInt8](repeating: 0, count: 10) + CSMp4Writer.matrix, [UInt8](repeating: 0, count: 24) + CSMp4Writer.n32(3))
        try write(Data(CSMp4Writer.box("moov", mvhd, tracks.flatMap { $0 })))
        do {
            try handle.seek(toOffset: dataStart + 8)
            try handle.write(contentsOf: Data(CSMp4Writer.n64(end - dataStart)))
            try handle.close()
        } catch { throw CSMediaDownload.Failure("The video could not be saved: " + error.localizedDescription) }
    }

    private func trak(_ t: Track, _ id: Int, scale: Int, length: Int, shown: Int, wait: Int, from: Int, entry: [UInt8], isVideo: Bool) -> [UInt8] {
        let n32 = CSMp4Writer.n32, n16 = CSMp4Writer.n16
        func box(_ name: String, _ d: [UInt8]) -> [UInt8] { return CSMp4Writer.box(name, d) }
        let tkhd = box("tkhd", n32(3) + n32(0) + n32(0) + n32(id) + n32(0) + n32(wait + shown) + n32(0) + n32(0) + n32(0) + n16(isVideo ? 0 : 0x100) + n16(0)
                       + CSMp4Writer.matrix + n32(isVideo ? width << 16 : 0) + n32(isVideo ? height << 16 : 0))
        var edits = [[UInt8]]()
        if wait > 0 { edits.append(n32(wait) + n32(0xFFFF_FFFF) + n32(0x10000)) }
        edits.append(n32(shown) + n32(from) + n32(0x10000))
        let edts = box("edts", box("elst", n32(0) + n32(edits.count) + edits.flatMap { $0 }))
        let mdhd = box("mdhd", n32(0) + n32(0) + n32(0) + n32(scale) + n32(length) + n16(0x55C4) + n16(0))
        let hdlr = box("hdlr", n32(0) + n32(0) + Array((isVideo ? "vide" : "soun").utf8) + [UInt8](repeating: 0, count: 12) + Array((isVideo ? "Video" : "Sound").utf8) + [0])
        let media = isVideo ? box("vmhd", n32(1) + n32(0) + n32(0)) : box("smhd", n32(0) + n32(0))
        let dinf = box("dinf", box("dref", n32(0) + n32(1) + box("url ", n32(1))))
        var stbl = box("stsd", n32(0) + n32(1) + entry)
        // Runs of the same value.
        func runs<T: Equatable>(_ all: [T], _ bytes: (T) -> [UInt8]) -> [UInt8] {
            var r = [UInt8](), count = 0, i = 0
            while i < all.count { var j = i; while j < all.count && all[j] == all[i] { j += 1 }; r += n32(j - i) + bytes(all[i]); count += 1; i = j }
            return n32(count) + r
        }
        stbl += box("stts", n32(0) + runs(t.steps) { n32(Int($0)) })
        if isVideo {
            // Version 1 also has times before the decoding time, which only a stream with broken times needs.
            if t.shifts.contains(where: { $0 != 0 }) { stbl += box("ctts", n32(t.shifts.contains { $0 < 0 } ? 0x0100_0000 : 0) + runs(t.shifts) { n32(Int($0)) }) }
            if t.keys.count < t.sizes.count { stbl += box("stss", n32(0) + n32(t.keys.count) + t.keys.flatMap { n32(Int($0)) }) }
        }
        var groups = [UInt8](), count = 0, before: UInt32 = 0
        for (i, c) in t.chunks.enumerated() where c.count != before { groups += n32(i + 1) + n32(Int(c.count)) + n32(1); count += 1; before = c.count }
        stbl += box("stsc", n32(0) + n32(count) + groups)
        stbl += box("stsz", n32(0) + n32(0) + n32(t.sizes.count) + t.sizes.flatMap { n32(Int($0)) })
        stbl += box("co64", n32(0) + n32(t.chunks.count) + t.chunks.flatMap { CSMp4Writer.n64($0.at) })
        return box("trak", tkhd + edts + box("mdia", mdhd + hdlr + box("minf", media + dinf + box("stbl", stbl))))
    }

    private func audioEntry(_ s: (objectType: Int, rate: Int, channels: Int)) -> [UInt8] {
        let n32 = CSMp4Writer.n32, n16 = CSMp4Writer.n16
        let index = CSMp4Writer.rates.firstIndex(of: s.rate) ?? 4
        let config: [UInt8] = [UInt8(s.objectType << 3 | index >> 1), UInt8((index & 1) << 7 | s.channels << 3)]
        let total = a.sizes.reduce(0) { $0 + Int($1) }, rate = Int(Int64(total) * 8 * Int64(s.rate) / max(1, ticks))
        let decoder: [UInt8] = [0x04, UInt8(13 + 2 + config.count), 0x40, 0x15, 0, 0, 0] + n32(rate) + n32(rate) + [0x05, UInt8(config.count)] + config
        let es: [UInt8] = [0x03, UInt8(3 + decoder.count + 3)] + n16(2) + [0] + decoder + [0x06, 1, 2]
        return CSMp4Writer.box("mp4a", [UInt8](repeating: 0, count: 6) + n16(1) + n32(0) + n32(0) + n16(s.channels == 0 ? 2 : s.channels == 7 ? 8 : s.channels) + n16(16) + n32(0) + n32(s.rate < 65536 ? s.rate << 16 : 0),
                               CSMp4Writer.box("esds", n32(0) + es))
    }

    /// The description of the video from its parameter sets; false when they are not all there yet.
    func setVideo(hevc: Bool, sets: [[UInt8]]) -> Bool {
        func of(_ type: Int) -> [[UInt8]] { return sets.filter { hevc ? Int($0[0] >> 1) & 0x3F == type : Int($0[0] & 0x1F) == type } }
        let n16 = CSMp4Writer.n16
        func list(_ l: [[UInt8]]) -> [UInt8] { return l.flatMap { n16($0.count) + $0 } }
        var config: [UInt8], shape = [UInt8]()
        if hevc {
            let vps = of(32), sps = of(33), pps = of(34)
            guard !vps.isEmpty, !pps.isEmpty, let s = sps.first, let p = Bits.hevc(s) else { return false }
            (width, height) = (p.width, p.height)
            config = [1] + p.profile + [0xF0, 0, 0xFC, UInt8(0xFC | p.chroma), UInt8(0xF8 | p.luma), UInt8(0xF8 | p.colour), 0, 0, UInt8(p.layers << 3 | p.nested << 2 | 3), 3]
            for (type, l) in [(32, vps), (33, sps), (34, pps)] { config += [UInt8(0x80 | type)] + n16(l.count) + list(l) }
        } else {
            let sps = of(7), pps = of(8)
            guard !pps.isEmpty, let s = sps.first, s.count > 4, let p = Bits.h264(s) else { return false }
            (width, height) = (p.width, p.height)
            config = [1, s[1], s[2], s[3], 0xFF, UInt8(0xE0 | min(31, sps.count))] + list(sps) + [UInt8(min(255, pps.count))] + list(pps)
            if [100, 110, 122, 144, 244].contains(s[1]) { config += [UInt8(0xFC | p.chroma), UInt8(0xF8 | p.luma), UInt8(0xF8 | p.colour), 0] }
            if p.across != p.down { shape = CSMp4Writer.box("pasp", CSMp4Writer.n32(p.across) + CSMp4Writer.n32(p.down)) }
        }
        videoEntry = CSMp4Writer.box(hevc ? "hvc1" : "avc1", [UInt8](repeating: 0, count: 6) + n16(1) + [UInt8](repeating: 0, count: 16) + n16(width) + n16(height),
                                     CSMp4Writer.n32(0x480000) + CSMp4Writer.n32(0x480000) + CSMp4Writer.n32(0) + n16(1) + [UInt8](repeating: 0, count: 32) + n16(24) + n16(0xFFFF),
                                     CSMp4Writer.box(hevc ? "hvcC" : "avcC", config), shape)
        return true
    }

    /// Reads a parameter set bit by bit.
    private struct Bits {
        private let b: [UInt8]
        private var i = 0
        /// Without the 3 that keeps a start code from appearing inside (0 0 3).
        private init(_ unit: [UInt8]) {
            var r = [UInt8](), zeros = 0
            for x in unit { if zeros >= 2 && x == 3 { zeros = 0; continue }; zeros = x == 0 ? zeros + 1 : 0; r.append(x) }
            b = r
        }
        private var over: Bool { return i > b.count * 8 }
        private mutating func u(_ n: Int) -> Int {
            var r = 0
            for _ in 0..<n { let bit = i >> 3 < b.count ? Int(b[i >> 3] >> UInt8(7 - i & 7)) & 1 : 0; r = r << 1 | bit; i += 1 }
            return r
        }
        private mutating func ue() -> Int { var z = 0; while u(1) == 0 && z < 32 && !over { z += 1 }; return (1 << z) - 1 + u(z) }
        private mutating func se() -> Int { let k = ue(); return k & 1 == 1 ? (k + 1) / 2 : -(k / 2) }

        static func h264(_ unit: [UInt8]) -> (width: Int, height: Int, chroma: Int, luma: Int, colour: Int, across: Int, down: Int)? {
            var r = Bits(unit), chroma = 1, luma = 0, colour = 0, planes = 0
            _ = r.u(8)
            let profile = r.u(8)
            _ = r.u(16); _ = r.ue()
            if [100, 110, 122, 244, 44, 83, 86, 118, 128, 138, 139, 134, 135].contains(profile) {
                chroma = r.ue()
                if chroma == 3 { planes = r.u(1) }
                luma = r.ue(); colour = r.ue(); _ = r.u(1)
                if r.u(1) == 1 {
                    for k in 0..<(chroma == 3 ? 12 : 8) where r.u(1) == 1 {
                        var last = 8, next = 8
                        for _ in 0..<(k < 6 ? 16 : 64) { if next != 0 { next = (last + r.se() + 256) % 256 }; if next != 0 { last = next } }
                    }
                }
            }
            _ = r.ue()
            let order = r.ue()
            if order == 0 { _ = r.ue() } else if order == 1 { _ = r.u(1); _ = r.se(); _ = r.se(); let n = r.ue(); if n > 255 { return nil }; for _ in 0..<n { _ = r.se() } }
            _ = r.ue(); _ = r.u(1)
            let w = r.ue() + 1, h = r.ue() + 1, frames = r.u(1)
            if frames == 0 { _ = r.u(1) }
            _ = r.u(1)
            var crop = [0, 0, 0, 0]
            if r.u(1) == 1 { crop = [r.ue(), r.ue(), r.ue(), r.ue()] }
            let kind = planes == 1 ? 0 : chroma
            let x = kind == 1 || kind == 2 ? 2 : 1, y = (kind == 1 ? 2 : 1) * (2 - frames)
            let width = w * 16 - x * (crop[0] + crop[1]), height = h * 16 * (2 - frames) - y * (crop[2] + crop[3])
            var across = 1, down = 1
            if r.u(1) == 1 && r.u(1) == 1 {
                let known = [(1, 1), (1, 1), (12, 11), (10, 11), (16, 11), (40, 33), (24, 11), (20, 11), (32, 11), (80, 33), (18, 11), (15, 11), (64, 33), (160, 99), (4, 3), (3, 2), (2, 1)]
                let k = r.u(8)
                if k == 255 { across = r.u(16); down = r.u(16) } else if k < known.count { (across, down) = known[k] }
                if across == 0 || down == 0 { across = 1; down = 1 }
            }
            guard !r.over, width > 0, height > 0, width < 65536, height < 65536, chroma < 4, luma < 8, colour < 8 else { return nil }
            return (width, height, chroma, luma, colour, across, down)
        }

        static func hevc(_ unit: [UInt8]) -> (width: Int, height: Int, profile: [UInt8], chroma: Int, luma: Int, colour: Int, layers: Int, nested: Int)? {
            var r = Bits(unit)
            guard r.b.count > 16 else { return nil }
            _ = r.u(20)
            let sub = r.u(3), nested = r.u(1), profile = Array(r.b[3..<15])
            _ = r.u(96)
            if sub > 0 {
                var has = [(Int, Int)]()
                for _ in 0..<sub { has.append((r.u(1), r.u(1))) }
                for _ in sub..<8 { _ = r.u(2) }
                for (p, l) in has { if p == 1 { _ = r.u(88) }; if l == 1 { _ = r.u(8) } }
            }
            _ = r.ue()
            let chroma = r.ue()
            var planes = 0
            if chroma == 3 { planes = r.u(1) }
            var width = r.ue(), height = r.ue()
            if r.u(1) == 1 {
                let c = [r.ue(), r.ue(), r.ue(), r.ue()], kind = planes == 1 ? 0 : chroma
                width -= (kind == 1 || kind == 2 ? 2 : 1) * (c[0] + c[1]); height -= (kind == 1 ? 2 : 1) * (c[2] + c[3])
            }
            let luma = r.ue(), colour = r.ue()
            guard !r.over, width > 0, height > 0, width < 65536, height < 65536, chroma < 4, luma < 8, colour < 8 else { return nil }
            return (width, height, profile, chroma, luma, colour, sub + 1, nested)
        }
    }
}

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}
