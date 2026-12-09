// Converted from 07-regex.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

class Program {

    static func main() throws {
        let text = "Order 66 on 2024-05-04, order 7 on 2023-12-31"
        //= CSRegex("\\d{4}-\\d\\d-\\d\\d").isMatch(text)
        try print("\(CS.str(CSRegex("\\d{4}-\\d\\d-\\d\\d").isMatch(text))) \(CS.str(CSRegex("^order").isMatch(text))) \(CS.str(CSRegex("^order", RegexOptions.ignoreCase).isMatch(text)))")
        let m: CSMatch = try CSRegex("(\\d{4})-(?<month>\\d\\d)").match(text)
        print("\(CS.str(m.success)) \(m.value) \(m.index) \(m.length) \(m.groups[1].value) \(m.groups["month"].value) \(m.groups.count)")
        for item in try CSRegex("order (\\d+)", RegexOptions.ignoreCase).matches(text) {
            let x = item
            print("\(x.groups[1].value) ", terminator: "")
        }
        try print(String(CSRegex("\\d+").matches(text).count))
        try print("\(CSRegex("\\d+").replace(text, "#")) \(CSRegex("(\\w) (\\w)").replace("a b", "$2-$1"))")
        try print(CSRegex("\\d").replace("3 and 4", { x in try String(CS.parseInt(x.value) * 2) }))
        try print("\(CSRegex("\\d+").split("a1b22c").joined(separator: "|")) \(NSRegularExpression.escapedPattern(for: "a.b"))")
        let word = try CSRegex("\\b[a-z]+\\b", RegexOptions.ignoreCase.union(RegexOptions.compiled))
        print("\(word.matches("One two 3").count) \(word.replace("One 2", "_")) \(CS.str(word.isMatch("12"))) \(CS.str(word.match("12").success))")
        try print(CS.str(CSRegex("\\d").match("none").value == ""))
        do {
            _ = try CSRegex("(")
        } catch is ArgumentException {
            print("bad pattern")
        }
        try print(CSRegex("(?<n>\\d)").replace("price: 5", "${n}0 $$"))
        // One name for two groups, as C# allows: the one that matched counts.
        let two: CSMatch = try CSRegex("^https://(?:a\\.cc/(?<full>api/(?<rest>\\w+))|b\\.cc/(?<full>api/(?<rest>\\w+)))$").match("https://b.cc/api/xyz")
        try print("\(CS.str(two.success)) \(two.groups["full"].value) \(two.groups["rest"].value) \(CSRegex("(?<x>a)\\d|(?<x>b)\\d").replace("a1 b2", "${x}!"))")
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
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

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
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

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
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

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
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

class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) {
        groups = CSGroups(result, text, count, aliases)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
    }
}

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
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

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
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
