// Converted from 10-files.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

class Program {

    static func main() throws {
        let dir: String = CS.path([NSTemporaryDirectory(), "cs2swift-test-\(CS.str(UUID()))"])
        //= try CS.createFolder(dir)
        try CS.createFolder(dir)
        let file: String = CS.path([dir, "a.txt"])
        //! its own folders
        try CS.writeText(file, "one\ntwo\n")
        try CS.appendText(file, "three")
        try print("\(CS.str(CS.fileExists(file))) \(CS.length(CS.readText(file))) \(CS.readLines(file).count) \(CS.str(CS.fileExists(dir))) \(CS.str(CS.folderExists(dir)))")
        for line in try CS.readLines(file) {
            print("\(line);", terminator: "")
        }
        print()
        try CS.writeLines(CS.path([dir, "b.log"]), ["x", "y"])
        try CS.copyFile(file, CS.path([dir, "c.txt"]))
        try CS.createFolder(CS.path([dir, "sub"]))
        try CS.moveFile(CS.path([dir, "c.txt"]), CS.path([dir, "sub", "d.txt"]))
        try print("\(CS.join(",", CS.orderBy(CS.select(CS.files(dir), { f in (f as NSString).lastPathComponent }), { f in f }).items)) \(CS.files(dir, "*.txt").count) \(CS.files(dir, "*.txt", deep: true).count) \(CS.folders(dir).count)")
        print("\(CS.fileExtension(file)) \(((file as NSString).lastPathComponent as NSString).deletingPathExtension) \((CS.changeExtension(file, ".md") as NSString).lastPathComponent) \(CS.str((file as NSString).deletingLastPathComponent == dir))")
        do {
            let w = try StreamWriter(file)
            defer { w.close() }
            w.write("a")
            w.write(String(1) + "\n")
            w.write("b" + "\n")
        }
        do {
            let r = try StreamReader(file)
            defer { r.close() }
            var line: String? = nil
            while CS.set(&line, r.readLine()) != nil {
                print("<\(line ?? "")>", terminator: "")
            }
            print()
        }
        do {
            _ = try CS.readText(CS.path([dir, "none"]))
        } catch is FileNotFoundException {
            print("not found")
        }
        try CS.writeBytes(file, ([65, 66] as [UInt8]))
        try print("\(CS.readText(file))\(CS.readBytes(file)[1])")
        try CS.deleteFile(file)
        try CS.deleteFolder(dir, true)
        print(CS.str(CS.folderExists(dir)))
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func path(_ parts: [String]) -> String {
        return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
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

    static func createFolder(_ path: String) throws {
        do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw IOException(error.localizedDescription) }
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
    }

    static func appendText(_ path: String, _ text: String) throws {
        try CS.writeText(path, (CS.fileExists(path) ? try CS.readText(path) : "") + text)
    }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
        let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
        if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    static func readLines(_ path: String) throws -> [String] { return CS.lines(try CS.readText(path)) }

    static func folderExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
    }

    static func writeLines(_ path: String, _ lines: [String]) throws { try CS.writeText(path, lines.map { $0 + "\n" }.joined()) }

    static func copyFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
        if CS.fileExists(to) && !overwrite { throw IOException("The file '" + to + "' already exists.") }
        try CS.writeBytes(to, try CS.readBytes(from))
    }

    static func moveFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
        if CS.fileExists(to) {
            if !overwrite { throw IOException("Cannot create a file when that file already exists.") }
            try CS.deleteFile(to)
        }
        do { try FileManager.default.moveItem(atPath: from, toPath: to) } catch { throw CS.fileError(from, error) }
    }

    static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

    static func orderBy<T, K: Comparable>(_ list: [T], _ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, key, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { try key($0) ? 1 : 0 }, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { CSTextKey(try key($0), how) }, descending)
    }

    static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
    static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

    static func files(_ folder: String, _ pattern: String = "*", deep: Bool = false) throws -> [String] {
        if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
        let names = deep ? try FileManager.default.subpathsOfDirectory(atPath: folder) : try FileManager.default.contentsOfDirectory(atPath: folder)
        let wanted = "^" + NSRegularExpression.escapedPattern(for: pattern).replacingOccurrences(of: "\\*", with: ".*").replacingOccurrences(of: "\\?", with: ".") + "$"
        return names.sorted().filter { ($0 as NSString).lastPathComponent.range(of: pattern == "*.*" ? "" : wanted, options: [.regularExpression, .caseInsensitive]) != nil || pattern == "*.*" }
            .map { (folder as NSString).appendingPathComponent($0) }.filter { CS.fileExists($0) }
    }

    static func folders(_ folder: String) throws -> [String] {
        if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
        return try FileManager.default.contentsOfDirectory(atPath: folder).sorted().map { (folder as NSString).appendingPathComponent($0) }.filter { CS.folderExists($0) }
    }

    static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

    static func changeExtension(_ path: String, _ new: String) -> String {
        return (path as NSString).deletingPathExtension + (new == "" || new.hasPrefix(".") ? new : "." + new)
    }

    static func set<T>(_ variable: inout T, _ value: T) -> T { variable = value; return value }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func deleteFile(_ path: String) throws {
        if !CS.fileExists(path) { return }
        do { try FileManager.default.removeItem(atPath: path) } catch { throw CS.fileError(path, error) }
    }

    static func deleteFolder(_ path: String, _ all: Bool) throws {
        if !CS.folderExists(path) { throw DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        let inside = try FileManager.default.contentsOfDirectory(atPath: path)
        if !all && !inside.isEmpty { throw IOException("The directory is not empty. : '" + path + "'") }
        try FileManager.default.removeItem(atPath: path)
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

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
    }

    static func lines(_ text: String) -> [String] {
        var all = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
        if all.last == "" { all.removeLast() }
        return all
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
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

    /// The order C# uses: text by the rules of the language, other things by size.
    static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
        if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
        return a < b
    }

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
    }

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
    }

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }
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

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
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

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}

/// An array with two dimensions: new int[3, 4].
struct CSGrid<T> {
    private(set) var items: [T]
    let rows: Int, columns: Int
    init(_ rows: Int, _ columns: Int, _ value: T) {
        items = Array(repeating: value, count: rows * columns)
        (self.rows, self.columns) = (rows, columns)
    }
    init(_ lines: [[T]]) {
        items = lines.flatMap { $0 }
        (rows, columns) = (lines.count, lines.first?.count ?? 0)
    }
    var count: Int { return items.count }
    subscript(_ row: Int, _ column: Int) -> T {
        get { precondition(column >= 0 && column < columns, "Index out of range"); return items[row * columns + column] }
        set { precondition(column >= 0 && column < columns, "Index out of range"); items[row * columns + column] = newValue }
    }
}

/// The result of OrderBy, which ThenBy can sort further.
struct CSOrdered<T> {
    let items: [T]
    private let ranks: [[Int]]
    init<K: Comparable>(_ list: [(T, [Int])], _ key: (T) throws -> K, _ descending: Bool) rethrows {
        // Every item gets a number for its place, the same one for equal keys, so that a next key can be added.
        let keys = try list.map { try key($0.0) }
        let sorted = keys.indices.sorted { CS.less(keys[$0], keys[$1]) }
        var (rank, all) = (0, list.map { $0.1 })
        for (n, i) in sorted.enumerated() {
            if n > 0 && CS.less(keys[sorted[n - 1]], keys[i]) { rank += 1 }
            all[i].append(descending ? -rank : rank)
        }
        let places = all.indices.sorted { all[$0] == all[$1] ? $0 < $1 : all[$0].lexicographicallyPrecedes(all[$1]) }
        items = places.map { list[$0].0 }
        ranks = places.map { all[$0] }
    }
    func thenBy<K: Comparable>(_ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), key, descending) }
    func thenBy(_ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), { CSTextKey(try key($0), how) }, descending) }
    func thenBy(_ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), { try key($0) ? 1 : 0 }, descending) }
}

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

/// Text to sort by, with its own rules.
struct CSTextKey: Comparable {
    let text: String, how: StringComparison
    init(_ text: String, _ how: StringComparison) { self.text = text; self.how = how }
    static func == (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) == 0 }
    static func < (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) < 0 }
}

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}
