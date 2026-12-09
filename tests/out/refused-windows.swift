// Converted from windows.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()
//
// NOT CONVERTED (look for TODO; each spot fails with an error if the app reaches it):
//   line 9: [DllImport]
//   line 9: MessageBeep (P/Invoke)
//   line 15: Environment.MachineName
//   line 16: Console.Read
//   line 18: Environment.Exit

import Foundation

class Program {

    // TODO: C# line 9: DllImport("user32.dll")
    //       This belongs to calls into Windows, which do not exist on an iPhone. Instead: Look for the same function in Foundation or UIKit.
    // TODO: C# line 9: [DllImport("user32.dll")] static extern bool MessageBeep(uint type);
    //       Functions in Windows DLLs (P/Invoke) do not exist on an iPhone. Instead: Look for the same function in Foundation or UIKit.
    static func messageBeep(_ type_: UInt32) throws -> Bool {
        return try CS.todo("MessageBeep (C# line 9)", as: Bool.self)
    }

    static func main() throws {
        // converted: fails at run time with a clear message
        try CSProcess.start("notepad.exe")
        // converted: kept in the settings of the app
        let key: RegistryKey? = RegistryKey.currentUser.openSubKey("Software")
        _ = try Program.messageBeep(0)
        //x Environment.MachineName: about the Windows PC
        // TODO: C# line 15: MachineName
        //       This is about the Windows PC, and has no meaning on an iPhone. Instead: Use UIDevice.current for the name and version of the phone.
        let name: String = try CS.todo("Environment.MachineName (C# line 15)", as: String.self)
        //x Console.Read: no console to type in
        // TODO: C# line 16: Console.Read()
        //       An iPhone app has no console to type in. Instead: Use a TextField in SwiftUI, and run the rest of the code from a Button.
        let line: Int = try CS.todo("Console.Read (C# line 16)", as: Int.self)
        print("still converted \(name)\(line)")
        //x Environment.Exit: must not close itself
        // TODO: C# line 18: Environment.Exit(1)
        //       An iPhone app must not close itself. Instead: Return from the method.
        try CS.todo("Environment.Exit (C# line 18)", as: Void.self)
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    /// Stands for C# that could not be converted. Fails when the app gets here.
    static func todo<T>(_ what: String, as type: T.Type) throws -> T {
        throw NotSupportedException("Not converted: " + what)
    }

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

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
    }

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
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

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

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

    static func guid(_ u: UUID, _ format: String) -> String {
        let t = u.uuidString.lowercased()
        switch format.lowercased() {
        case "n": return t.replacingOccurrences(of: "-", with: "")
        case "b": return "{" + t + "}"
        case "p": return "(" + t + ")"
        default: return t
        }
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

    /// Runs the program to the end at once; the output waits to be read.
    func start() throws -> Bool {
        let args = startInfo.argumentList.isEmpty ? CSPrograms.words(startInfo.arguments) : startInfo.argumentList
        processName = ((startInfo.fileName as NSString).lastPathComponent as NSString).deletingPathExtension
        if startInfo.redirectStandardInput && input == "" { }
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
    func beginOutputReadLine() throws {
        for l in lines(out) { for h in outputDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in outputDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    func beginErrorReadLine() throws {
        for l in lines(err) { for h in errorDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in errorDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    func waitForExit() { }
    func waitForExit(_ milliseconds: Int) -> Bool { return true }
    func kill() throws { if self === CSProcess.current { throw InvalidOperationException("An iPhone app cannot end itself.") } }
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
        case "waitforexit": return .some(args.isEmpty ? nil : true)
        case "kill": try kill(); return .some(nil)
        case "refresh", "close", "dispose": return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Handles", "WS", "CPU", "Id", "ProcessName"] }
}

// ---- WMI ----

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

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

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

final class ProcessStartInfo {
    var fileName = "", arguments = "", workingDirectory = "", verb = "", userName = ""
    var useShellExecute = false, createNoWindow = false, redirectStandardOutput = false, redirectStandardError = false, redirectStandardInput = false, errorDialog = false, loadUserProfile = false
    var standardOutputEncoding: String.Encoding? = nil, standardErrorEncoding: String.Encoding? = nil, standardInputEncoding: String.Encoding? = nil
    var windowStyle = ProcessWindowStyle.normal
    var argumentList = [String]()
    var environment = [String: String]()
    init(_ fileName: String = "", _ arguments: String = "") { self.fileName = fileName; self.arguments = arguments }
}

class StreamReader {
    private var rest: Substring
    init(_ path: String) throws { rest = Substring(try CS.readText(path)) }
    init(text: String) { rest = Substring(text) }
    var endOfStream: Bool { return rest.isEmpty }
    func readLine() -> String? {
        if rest.isEmpty { return nil }
        guard let end = rest.firstIndex(where: { $0 == "\n" || $0 == "\r\n" || $0 == "\r" }) else { defer { rest = "" }; return String(rest) }
        defer { rest = rest[rest.index(after: end)...] }
        return String(rest[..<end])
    }
    func readToEnd() -> String { defer { rest = "" }; return String(rest) }
    func close() { rest = "" }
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
        return ["curl", "cmd", "where", "hostname", "whoami"].contains(n) || isAddress(name)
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
    static func run(_ file: String, _ args: [String], _ input: String) throws -> (out: String, err: String, code: Int) {
        let n = ((file as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        if isAddress(file) { open(file); return ("", "", 0) }
        switch n {
        case "curl": return try curl(args)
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
        var head = false, include = false, timeout = 60.0, i = 0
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
            case "-w", "--write-out", "--retry", "-x", "--proxy", "-r", "--range": _ = next()
            default: if !a.hasPrefix("-") { address = a }
            }
            i += 1
        }
        guard let text = address, let url = URL(string: text.contains("://") ? text : "http://" + text) else { return ("", "curl: no URL specified\n", 2) }
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method ?? (head ? "HEAD" : body != nil ? "POST" : "GET")
        if body != nil && !headers.contains(where: { $0.0.lowercased() == "content-type" }) { request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type") }
        for (k, v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        request.httpBody = body
        let done = DispatchSemaphore(value: 0)
        let box = CSBox<(Data?, URLResponse?, Error?)>((nil, nil, nil))
        URLSession.shared.dataTask(with: request) { d, r, e in box.value = (d, r, e); done.signal() }.resume()
        done.wait()
        if let e = box.value.2 { return ("", "curl: " + e.localizedDescription + "\n", 6) }
        let data = box.value.0 ?? Data()
        var top = ""
        if let h = box.value.1 as? HTTPURLResponse, head || include {
            top = "HTTP/1.1 " + String(h.statusCode) + "\r\n" + h.allHeaderFields.map { CS.str($0.key) + ": " + CS.str($0.value) }.joined(separator: "\r\n") + "\r\n\r\n"
        }
        if let o = output { do { try data.write(to: URL(fileURLWithPath: o)) } catch { return ("", "curl: (23) " + error.localizedDescription + "\n", 23) }; return (top, "", 0) }
        return (top + (String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)), "", 0)
    }
}

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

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

class UnauthorizedAccessException: Exception, @unchecked Sendable { }

enum RegistryValueKind: Int, CSEnum {
    case none = -1, unknown = 0, string = 1, expandString = 2, binary = 3, dWord = 4, multiString = 7, qWord = 11
    var description: String {
        switch self { case .none: return "None"; case .unknown: return "Unknown"; case .string: return "String"; case .expandString: return "ExpandString"; case .binary: return "Binary"; case .dWord: return "DWord"; case .multiString: return "MultiString"; case .qWord: return "QWord" }
    }
}

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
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

enum ProcessWindowStyle { case normal, hidden, minimized, maximized }

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

#if canImport(UIKit)
import UIKit
enum CSApplication {
    static func open(_ url: URL) { UIApplication.shared.open(url) }
    /// false keeps the screen on.
    static func idle(_ allowed: Bool) { UIApplication.shared.isIdleTimerDisabled = !allowed }
}
#endif

/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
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

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}
