// Converted from 04-text.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

class Program {

    static func main() throws {
        var s = "  Hello, World  "
        print("[\(s.trimmingCharacters(in: .whitespacesAndNewlines))][\(CS.trim(s, nil, end: false))][\(CS.trim(s, nil, start: false))]\(CS.length(s))")
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
        //! C# throws an error
        print("\(s.uppercased())\(s.lowercased())\(CS.substring(s, 7))\(CS.substring(s, 0, 5))")
        print("\(CS.indexOf(s, "o")) \(CS.indexOf(s, String("o"), from: 5)) \(CS.lastIndexOf(s, "o")) \(CS.indexOf(s, "x")) \(CS.indexOf(s, "WORLD", comparison: StringComparison.ordinalIgnoreCase))")
        print("\(CS.str(CS.contains(s, "World"))) \(CS.str(CS.startsWith(s, "Hell"))) \(CS.str(CS.endsWith(s, "ld"))) \(CS.str(CS.startsWith(s, "HELLO", StringComparison.ordinalIgnoreCase)))")
        //= .replacingOccurrences(of: "l", with: "L")
        print("\(s.replacingOccurrences(of: "l", with: "L"))\(s.replacingOccurrences(of: String("o"), with: String("0")))\(CS.insert(s, 5, "!"))\(CS.slice(s, 0, 5))\(CS.remove(s, 0, 7))")
        print("\(CS.split("a,b,,c", [","], options: StringSplitOptions.none).joined(separator: "|")) \(CS.split("a,b,,c", [","], options: StringSplitOptions.none).count) \(CS.split("a, b;c", ([",", ";"] as [Unicode.Scalar]), options: StringSplitOptions.removeEmptyEntries).joined(separator: "|"))")
        print("\(CS.split("one--two--three", texts: ["--"], options: StringSplitOptions.none).joined(separator: "|")) \(CS.split(" x  y ", [" "], options: StringSplitOptions.removeEmptyEntries).joined(separator: "|"))")
        print("\(CS.padLeft("7", 3, "0"))[\(CS.padRight("ab", 5))]\(CS.padLeft("ab", 4))")
        print("\(CS.at(s, 0)) \(CS.at(s, CS.length(s) - 1)) \(CS.at(s, CS.length(s) - 2)) \(CS.slice(s, 0, 4)) \(CS.slice(s, 7, CS.length(s)))")
        print("\(CS.str(CS.isNullOrEmpty(""))) \(CS.str(CS.isNullOrWhiteSpace("  "))) \(CS.str(CS.isNullOrEmpty(nil))) \(CS.str("" == ""))")
        print("\(CS.compare("a", "b", .currentCulture)) \(CS.compare("b", "a", .currentCulture)) \(CS.str(CS.compare("A", "a", StringComparison.ordinalIgnoreCase) == 0)) \(CS.str("x" == "x"))")
        print("\(String(repeating: String("-"), count: 5))\(CS.str("a") + CS.str("b"))\(CS.text((["x", "y"] as [Unicode.Scalar])))")
        print("\(CS.length("a\r\nb")) \(CS.length("a\tb")) \(CS.length("é")) \(String("a"))\(65)")
        print("\(CS.trim("xxabcxx", ["x"]))\(CS.trim("path/", ["/"], start: false))\(CS.lastIndexOf("a.b.c", String(".")))")
        let c: Unicode.Scalar = "b"
        print("\(CS.str(c.properties.isAlphabetic)) \(CS.str(("5" as Unicode.Scalar).properties.numericType == .decimal)) \(CS.str(c.properties.isUppercase)) \(CS.upper(c)) \(CS.str((" " as Unicode.Scalar).properties.isWhitespace)) \(CS.str(CS.isLetterOrDigit("_"))) \(Int(c.value) - 97) \(CS.str(c > "a"))")
        var reversed = ""
        for x in "abc".unicodeScalars {
            reversed = "\(x)\(reversed)"
        }
        var letters: [Unicode.Scalar] = Array("hello".unicodeScalars)
        letters[0] = "J"
        print("\(reversed)\(CS.text(letters))")
        let sb = StringBuilder()
        sb.append("a").append(String(1)).append("c").append(CS.str(2.5)).append("\n").append(CS.formatText("{0}-{1}", [1, "x"]))
        sb.insert(0, ">").replace("a", "b")
        sb.length -= 1
        print("\(sb.text.replacingOccurrences(of: "\r", with: ""))\(CS.at(sb.text, 0))")
        sb.clear()
        print(String(sb.length))
        //= CS.parseInt("42")
        try print("\(CS.str(Double(CS.parseInt("42")) + CS.parseDouble("2.5"))) \(CS.parseInt("7")) \(Int(2.5.rounded(.toNearestOrEven))) \(Int(3.5.rounded(.toNearestOrEven))) \(CS.parseInt("ff", radix: 16))")
        var n: Int = 0
        try print("\(CS.str(CS.tryParse("12", &n))) \(n) \(CS.str(CS.tryParse("x", &n))) \(n) \(CS.str(CS.parseBool("True"))) \(CS.str(CS.parseDecimal("1.25")))")
        if let big = CS.toDouble("1,234.5") {
            print(CS.str(big))
        }
        print("\(CS.format(1234567.891, "N2")) \(CS.format(1234.5, "F0")) \(CS.format(0.256, "P1")) \(CS.format(42, "D5")) \(CS.format(255, "X")) \(CS.format(255, "x4")) \(CS.format(1234.5, "C"))")
        print("\(CS.format(2.5, "F0")) \(CS.format(0.125, "F2")) \(CS.format(1234.5678, "#,##0.00")) \(CS.format(5, "000")) \(CS.format(0.5, "#.##")) \(CS.format(12.0, "0.##")) \(CS.format(0.1234, "0.0%")) \(CS.format(-5.5, "N1")) \(CS.format(12345.678, "E2"))")
        print("\(CS.formatText("{0} {1:F1} {0} {2,6}|", ["a", 1.25, 42]))\(CS.formatText("{{}}", []))")
        print(CS.formatText("{0} and {1}", [1, "two"]))
        try print("\(String(10, radix: 2)) \(Data([UInt8]("hi".data(using: String.Encoding.utf8, allowLossyConversion: true) ?? Data())).base64EncodedString()) \(CS.decode(CS.fromBase64("aGk="), String.Encoding.utf8)) \([UInt8]("é".data(using: String.Encoding.utf8, allowLossyConversion: true) ?? Data()).count)")
        print("no line", terminator: "")
        print()
        print("\(CS.str(true)) x\(CS.str(1.0)) \(CS.str(3)) \(CS.str(Decimal(string: "1.15")!))")
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func trim(_ s: String, _ chars: [Unicode.Scalar]?, start: Bool = true, end: Bool = true) -> String {
        var u = Substring(s).unicodeScalars
        func out(_ c: Unicode.Scalar) -> Bool { return chars == nil || chars!.isEmpty ? c.properties.isWhitespace : chars!.contains(c) }
        while start, let c = u.first, out(c) { u.removeFirst() }
        while end, let c = u.last, out(c) { u.removeLast() }
        return String(u)
    }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func substring(_ s: String, _ start: Int) -> String { return CS.slice(s, start, CS.length(s)) }
    static func substring(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, start, start + count) }

    static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
        let fold = CS.ignoresCase(comparison)
        return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
    }

    static func lastIndexOf(_ s: String, _ what: String) -> Int { return CS.find(Array(s.unicodeScalars), Array(what.unicodeScalars), from: 0, backwards: true) }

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

    static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

    static func startsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let n = CS.length(what)
        return CS.length(s) >= n && CS.compare(CS.slice(s, 0, n), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func endsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let (n, all) = (CS.length(what), CS.length(s))
        return all >= n && CS.compare(CS.slice(s, all - n, all), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func insert(_ s: String, _ at: Int, _ new: String) -> String { return CS.slice(s, 0, at) + new + CS.substring(s, at) }

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
    }

    static func remove(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, 0, start) + CS.substring(s, start + count) }
    @discardableResult static func remove<T: Equatable>(_ list: inout [T], _ item: T) -> Bool {
        guard let i = list.firstIndex(of: item) else { return false }
        list.remove(at: i)
        return true
    }

    static func split(_ s: String, _ chars: [Unicode.Scalar], count: Int = Int.max, options: StringSplitOptions = []) -> [String] {
        return CS.split(s, texts: chars.isEmpty ? [" ", "\t", "\r", "\n"] : chars.map { String($0) }, count: count, options: options)
    }
    static func split(_ s: String, texts: [String], count: Int = Int.max, options: StringSplitOptions = []) -> [String] {
        let u = Array(s.unicodeScalars)
        let marks = texts.map { Array($0.unicodeScalars) }.filter { !$0.isEmpty }
        var (parts, start, i) = ([String](), 0, 0)
        func add(_ from: Int, _ to: Int) {
            var part = CS.text(Array(u[from..<to]))
            if options.contains(.trimEntries) { part = CS.trim(part, nil) }
            if !options.contains(.removeEmptyEntries) || !part.isEmpty { parts.append(part) }
        }
        while i < u.count {
            if parts.count < count - 1, let m = marks.first(where: { m in i + m.count <= u.count && m.indices.allSatisfy { u[i + $0] == m[$0] } }) {
                add(start, i)
                i += m.count
                start = i
            } else { i += 1 }
        }
        if count > 0 { add(start, u.count) }
        return parts
    }

    static func padLeft(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) + s }

    static func padRight(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return s + String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) }

    static func at(_ s: String, _ i: Int) -> Unicode.Scalar { return s.unicodeScalars[s.unicodeScalars.index(s.unicodeScalars.startIndex, offsetBy: i)] }

    static func isNullOrEmpty(_ s: String?) -> Bool { return s?.isEmpty ?? true }

    static func isNullOrWhiteSpace(_ s: String?) -> Bool { return s?.unicodeScalars.allSatisfy { $0.properties.isWhitespace } ?? true }

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
    }

    static func text(_ scalars: [Unicode.Scalar]) -> String {
        var s = String.UnicodeScalarView()
        s.append(contentsOf: scalars)
        return String(s)
    }

    static func upper(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.uppercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

    static func isLetterOrDigit(_ c: Unicode.Scalar) -> Bool { return c.properties.isAlphabetic || c.properties.numericType == .decimal }

    /// string.Format
    static func formatText(_ format: String, _ values: [Any?]) -> String {
        let f = Array(format)
        var (out, i) = ("", 0)
        while i < f.count {
            if (f[i] == "{" || f[i] == "}") && i + 1 < f.count && f[i + 1] == f[i] { out.append(f[i]); i += 2; continue }
            guard f[i] == "{", let end = f[i...].firstIndex(of: "}") else { out.append(f[i]); i += 1; continue }
            let inside = String(f[(i + 1)..<end])
            let colon = inside.firstIndex(of: ":")
            let front = (colon.map { String(inside[..<$0]) } ?? inside).components(separatedBy: ",")
            let n = Int(front[0].trimmingCharacters(in: .whitespaces)) ?? -1
            precondition(values.indices.contains(n), "string.Format has no value for {" + inside + "}")
            let text = colon.map { CS.format(values[n], String(inside[inside.index(after: $0)...])) } ?? CS.str(values[n])
            out += front.count > 1 ? CS.align(text, Int(front[1].trimmingCharacters(in: .whitespaces)) ?? 0) : text
            i = end + 1
        }
        return out
    }

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseDouble(_ text: String) throws -> Double {
        guard let n = CS.toDouble(text) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func tryParse(_ text: String?, _ value: inout Int) -> Bool {
        let n = text.flatMap { try? CS.parseInt($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Double) -> Bool {
        let n = text.flatMap { CS.toDouble($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Decimal) -> Bool {
        let n = text.flatMap { try? CS.parseDecimal($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Bool) -> Bool {
        let b = text.flatMap { try? CS.parseBool($0) }
        value = b ?? false
        return b != nil
    }
    static func tryParse(_ text: String?, _ value: inout Date) -> Bool {
        let d = text.flatMap { try? CS.parseDate($0) }
        value = d ?? Date.distantPast
        return d != nil
    }

    static func parseBool(_ text: String) throws -> Bool {
        switch text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "true": return true
        case "false": return false
        default: throw FormatException("String '" + text + "' was not recognized as a valid Boolean.")
        }
    }

    static func parseDecimal(_ text: String) throws -> Decimal {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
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

    static func fromBase64(_ text: String) throws -> [UInt8] {
        guard let d = Data(base64Encoded: text, options: .ignoreUnknownCharacters) else { throw FormatException("The input is not a valid Base-64 string.") }
        return [UInt8](d)
    }

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

    static func find(_ s: [Unicode.Scalar], _ what: [Unicode.Scalar], from: Int, backwards: Bool = false) -> Int {
        let last = s.count - what.count
        if from < 0 || from > last { return -1 }
        let places = backwards ? Array((from...last).reversed()) : Array(from...last)
        for i in places where what.indices.allSatisfy({ s[i + $0] == what[$0] }) { return i }
        return -1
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

    /// The number after the comma in $"{x,10}".
    static func align(_ s: String, _ width: Int) -> String { return width < 0 ? CS.padRight(s, -width) : CS.padLeft(s, width) }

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

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

struct StringSplitOptions: OptionSet {
    let rawValue: Int
    static let none: StringSplitOptions = []
    static let removeEmptyEntries = StringSplitOptions(rawValue: 1)
    static let trimEntries = StringSplitOptions(rawValue: 2)
}

class StringBuilder: CustomStringConvertible {
    var text: String
    init(_ text: String = "") { self.text = text }
    @discardableResult func append(_ s: String) -> StringBuilder { text += s; return self }
    @discardableResult func insert(_ at: Int, _ s: String) -> StringBuilder { text = CS.insert(text, at, s); return self }
    @discardableResult func remove(_ from: Int, _ count: Int) -> StringBuilder { text = CS.remove(text, from, count); return self }
    @discardableResult func replace(_ old: String, _ new: String) -> StringBuilder { text = text.replacingOccurrences(of: old, with: new); return self }
    @discardableResult func clear() -> StringBuilder { text = ""; return self }
    var length: Int {
        get { return CS.length(text) }
        set { text = newValue <= length ? CS.slice(text, 0, newValue) : CS.padRight(text, newValue, "\0") }
    }
    var description: String { return text }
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

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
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
