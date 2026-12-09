// Text, numbers as text, and formats such as "N2" and "yyyy-MM-dd". See runtime-core.swift for how this file works.
// Positions count Unicode scalars, which is the closest to the chars of C#.

//# length
static func length(_ s: String) -> Int { return s.unicodeScalars.count }
static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

//# at
static func at(_ s: String, _ i: Int) -> Unicode.Scalar { return s.unicodeScalars[s.unicodeScalars.index(s.unicodeScalars.startIndex, offsetBy: i)] }

//# text
static func text(_ scalars: [Unicode.Scalar]) -> String {
    var s = String.UnicodeScalarView()
    s.append(contentsOf: scalars)
    return String(s)
}

//# slice
/// From one position up to another, without the last one.
static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
    let u = s.unicodeScalars
    precondition(from >= 0 && to >= from, "Position out of range")
    let a = u.index(u.startIndex, offsetBy: from)
    return String(u[a..<u.index(a, offsetBy: to - from)])
}

//# substring
static func substring(_ s: String, _ start: Int) -> String { return CS.slice(s, start, CS.length(s)) }
static func substring(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, start, start + count) }

//# remove
static func remove(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, 0, start) + CS.substring(s, start + count) }
@discardableResult static func remove<T: Equatable>(_ list: inout [T], _ item: T) -> Bool {
    guard let i = list.firstIndex(of: item) else { return false }
    list.remove(at: i)
    return true
}

//# insert
static func insert(_ s: String, _ at: Int, _ new: String) -> String { return CS.slice(s, 0, at) + new + CS.substring(s, at) }

//# trim
static func trim(_ s: String, _ chars: [Unicode.Scalar]?, start: Bool = true, end: Bool = true) -> String {
    var u = Substring(s).unicodeScalars
    func out(_ c: Unicode.Scalar) -> Bool { return chars == nil || chars!.isEmpty ? c.properties.isWhitespace : chars!.contains(c) }
    while start, let c = u.first, out(c) { u.removeFirst() }
    while end, let c = u.last, out(c) { u.removeLast() }
    return String(u)
}

//# ignoresCase
static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

//# find
static func find(_ s: [Unicode.Scalar], _ what: [Unicode.Scalar], from: Int, backwards: Bool = false) -> Int {
    let last = s.count - what.count
    if from < 0 || from > last { return -1 }
    let places = backwards ? Array((from...last).reversed()) : Array(from...last)
    for i in places where what.indices.allSatisfy({ s[i + $0] == what[$0] }) { return i }
    return -1
}

//# indexOf
static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
    let fold = CS.ignoresCase(comparison)
    return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
}

//# lastIndexOf
static func lastIndexOf(_ s: String, _ what: String) -> Int { return CS.find(Array(s.unicodeScalars), Array(what.unicodeScalars), from: 0, backwards: true) }

//# indexOfAny
static func indexOfAny(_ s: String, _ chars: [Unicode.Scalar]) -> Int { return Array(s.unicodeScalars).firstIndex(where: { chars.contains($0) }) ?? -1 }

//# contains
static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

//# startsWith
static func startsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
    let n = CS.length(what)
    return CS.length(s) >= n && CS.compare(CS.slice(s, 0, n), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
}

//# endsWith
static func endsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
    let (n, all) = (CS.length(what), CS.length(s))
    return all >= n && CS.compare(CS.slice(s, all - n, all), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
}

//# replace
static func replace(_ s: String, _ old: String, _ new: String, _ comparison: StringComparison) -> String {
    return s.replacingOccurrences(of: old, with: new, options: CS.ignoresCase(comparison) ? [.caseInsensitive, .literal] : .literal)
}

//# split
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

//# padLeft
static func padLeft(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) + s }

//# padRight
static func padRight(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return s + String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) }

//# align
/// The number after the comma in $"{x,10}".
static func align(_ s: String, _ width: Int) -> String { return width < 0 ? CS.padRight(s, -width) : CS.padLeft(s, width) }

//# compare
static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
    guard let x = a else { return b == nil ? 0 : -1 }
    guard let y = b else { return 1 }
    if how == .ordinal || how == .ordinalIgnoreCase {
        let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
        return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
    }
    return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
}

//# isNullOrEmpty
static func isNullOrEmpty(_ s: String?) -> Bool { return s?.isEmpty ?? true }

//# isNullOrWhiteSpace
static func isNullOrWhiteSpace(_ s: String?) -> Bool { return s?.unicodeScalars.allSatisfy { $0.properties.isWhitespace } ?? true }

//# join
static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

//# isLetterOrDigit
static func isLetterOrDigit(_ c: Unicode.Scalar) -> Bool { return c.properties.isAlphabetic || c.properties.numericType == .decimal }

//# upper
static func upper(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.uppercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

//# lower
static func lower(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.lowercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

//# parseInt
static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
    var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
    guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
    return n
}

//# toDouble
static func toDouble(_ text: String) -> Double? {
    let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
    guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
    return Double(t)
}

//# parseDouble
static func parseDouble(_ text: String) throws -> Double {
    guard let n = CS.toDouble(text) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
    return n
}

//# parseDecimal
static func parseDecimal(_ text: String) throws -> Decimal {
    let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
    guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
    return n
}

//# parseBool
static func parseBool(_ text: String) throws -> Bool {
    switch text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "true": return true
    case "false": return false
    default: throw FormatException("String '" + text + "' was not recognized as a valid Boolean.")
    }
}

//# tryParse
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

//# fromBase64
static func fromBase64(_ text: String) throws -> [UInt8] {
    guard let d = Data(base64Encoded: text, options: .ignoreUnknownCharacters) else { throw FormatException("The input is not a valid Base-64 string.") }
    return [UInt8](d)
}

//# hex
static func hex(_ bytes: [UInt8], _ separator: String = "") -> String { return bytes.map { String(format: "%02X", $0) }.joined(separator: separator) }

//# fromHex
static func fromHex(_ text: String) throws -> [UInt8] {
    let digits = Array(text)
    var bytes = [UInt8]()
    for i in stride(from: 0, to: digits.count, by: 2) {
        guard i + 1 < digits.count, let b = UInt8(String(digits[i...i + 1]), radix: 16) else { throw FormatException("The input is not a valid hex string.") }
        bytes.append(b)
    }
    return bytes
}

//# decode
static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
    return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
}

//# str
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

//# shortest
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

//# formatText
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

//# format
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

//# exact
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

//# unpowered
/// 1.5e-10 as 0.00000000015
static func unpowered(_ text: String) -> String {
    let parts = text.lowercased().components(separatedBy: "e")
    return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
}

//# bits
static func bits(_ v: Any) -> UInt64? {
    if let i = v as? Int { return i < 0 && i >= Int(Int32.min) ? UInt64(UInt32(truncatingIfNeeded: i)) : UInt64(bitPattern: Int64(i)) }
    if let u = v as? UInt8 { return UInt64(u) }
    if let i = v as? any BinaryInteger { return UInt64(truncatingIfNeeded: i) }
    return nil
}

//# shifted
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

//# roundText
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

//# grouped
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

//# customNumber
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

//## StringBuilder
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

//## StringComparison
enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

//## StringSplitOptions
struct StringSplitOptions: OptionSet {
    let rawValue: Int
    static let none: StringSplitOptions = []
    static let removeEmptyEntries = StringSplitOptions(rawValue: 1)
    static let trimEntries = StringSplitOptions(rawValue: 2)
}

//## NumberStyles
struct NumberStyles: OptionSet {
    let rawValue: Int
    static let none: NumberStyles = []
    static let allowHexSpecifier = NumberStyles(rawValue: 512)
    static let hexNumber = NumberStyles(rawValue: 515)
    static let integer = NumberStyles(rawValue: 7)
    static let number = NumberStyles(rawValue: 111)
    static let float = NumberStyles(rawValue: 167)
    static let any = NumberStyles(rawValue: 511)
}
