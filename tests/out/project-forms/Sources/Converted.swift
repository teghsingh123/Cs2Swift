// Converted from 14-forms.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: Program.main()

import Combine
import Foundation
import SwiftUI

class MainForm: CSForm {
    private let _name: CSTextBox = CSTextBox()
    private var result: CSLabel? = nil
    private let go: CSButton = CSButton()
    private let list: CSListBox = CS.with(CSListBox(), { $0.top = 120; $0.width = 200 })
    private let loud: CSCheckBox = CS.with(CSCheckBox(), { $0.text = "Loud"; $0.top = 60 })
    private let kind: CSComboBox = CS.with(CSComboBox(), { $0.top = 80 })
    private let timer: CSTimer = CSTimer()
    private var clicks: Int = 0

    override init() {
        super.init()
        //= self.text = "Greeter"
        self.text = "Greeter"
        self.size = CSSize(300, 400)
        //! SwiftUI decides this itself
        // Left out, it has no meaning on an iPhone: StartPosition = FormStartPosition.CenterScreen
        self._name.setBounds(10, 10, 200, 24)
        self.result = CS.with(CSLabel(), { $0.location = CSPoint(10, 100); $0.foreColor = CSColor(0, 0, 255) })
        self.go.text = "Go"
        self.go.top = 40
        self.go.backColor = CSColor(0, 120, 215)
        self.go.font = CSFont("Segoe UI", 10.0, FontStyle.bold)
        //= self.go.click.append(
        self.go.click.append(self.go_Click)
        // Left out, it has no meaning on an iPhone: go.Anchor = AnchorStyles.Top | AnchorStyles.Left
        self.loud.changed.append({ s, e in self.greet() })
        self.kind.items.addRange((["Hello", "Bye"] as [Any]))
        self.kind.selectedIndex = 0
        //= self.list.doubleClick.append(
        self.list.doubleClick.append({ s, e in self._name.text = (self.list.selectedItem as! String?)! })
        //! count in seconds
        self.timer.interval = 1000
        self.timer.tick.append({ _, _ in self.text = CS.format(Date(), "HH:mm:ss") })
        self.timer.start()
        self.controls.add(self._name)
        self.controls.addRange(([self.go, self.result!, self.list, self.loud, self.kind] as [CSControl]))
        self.load.append({ s, e in self._name.focus() })
    }

    private func go_Click(_ sender: Any?, _ e: EventArgs) {
        self.clicks += 1
        //! The code goes on at once
        if self._name.text.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            CSScreen.message("Type a name first.", "Greeter")
            return
        }
        self.greet()
        self.list.items.add("\(self._name.text) \(self.clicks)")
        (sender! as! CSButton).enabled = self.clicks < 5
        self._name.clear()
    }

    private func greet() {
        let text: String = "\(CS.str(self.kind.selectedItem)) \(self._name.text)"
        self.result!.text = self.loud.checked ? "\(text.uppercased())!" : text
        self.result!.visible = self._name.text != ""
    }
}

enum Program {

    static func main() {
        CS.unused(nil)
        //= CSScreen.run(
        CSScreen.run(MainForm())
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    /// For "new Person { Name = ... }".
    static func with<T>(_ value: T, _ change: (inout T) throws -> Void) rethrows -> T {
        var copy = value
        try change(&copy)
        return copy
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

    static func unused(_ value: Any?) { }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
    }

    /// object.Equals: equal values, or the same object.
    static func same(_ a: Any?, _ b: Any?) -> Bool {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil }
        guard let y = CS.plain(b), type(of: x) == type(of: y) else { return false }
        if let h = x as? AnyHashable, let k = y as? AnyHashable { return h == k }
        return type(of: x) is AnyClass && (x as AnyObject) === (y as AnyObject)
    }

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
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

    /// Convert.ToInt64 for a value of any type: true is 1, null is 0, and numbers are rounded to even.
    static func wholeNumber(_ value: Any?) throws -> Int {
        guard let v = CS.plain(value) else { return 0 }
        switch v {
        case let b as Bool: return b ? 1 : 0
        case let s as String: return try CS.parseInt(s)
        case let c as Unicode.Scalar: return Int(c.value)
        case let i as any BinaryInteger: return Int(i)
        case let e as CSEnumValue: return e.csNumber
        case let d as Decimal: return CS.int(CS.round(d, 0))
        case let d as Double:
            if !(abs(d) < 9.2e18) { throw OverflowException("Value was either too large or too small for an Int64.") }
            return Int(d.rounded(.toNearestOrEven))
        case let f as Float: return try CS.wholeNumber(Double(f))
        default: throw InvalidCastException("Unable to cast object of type '\(type(of: v))' to type 'System.IConvertible'.")
        }
    }

    static func realNumber(_ value: Any?) throws -> Double {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Double { return d }
        if let f = v as? Float { return Double(f) }
        if let d = v as? Decimal { return CS.double(d) }
        if let s = v as? String { return try CS.parseDouble(s) }
        return Double(try CS.wholeNumber(v))
    }

    static func exactNumber(_ value: Any?) throws -> Decimal {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Decimal { return d }
        if let s = v as? String { return try CS.parseDecimal(s) }
        if v is Double || v is Float { return Decimal(string: "\(v)") ?? 0 }
        return Decimal(try CS.wholeNumber(v))
    }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func trim(_ s: String, _ chars: [Unicode.Scalar]?, start: Bool = true, end: Bool = true) -> String {
        var u = Substring(s).unicodeScalars
        func out(_ c: Unicode.Scalar) -> Bool { return chars == nil || chars!.isEmpty ? c.properties.isWhitespace : chars!.contains(c) }
        while start, let c = u.first, out(c) { u.removeFirst() }
        while end, let c = u.last, out(c) { u.removeLast() }
        return String(u)
    }

    static func substring(_ s: String, _ start: Int) -> String { return CS.slice(s, start, CS.length(s)) }
    static func substring(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, start, start + count) }

    static func startsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let n = CS.length(what)
        return CS.length(s) >= n && CS.compare(CS.slice(s, 0, n), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func endsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let (n, all) = (CS.length(what), CS.length(s))
        return all >= n && CS.compare(CS.slice(s, all - n, all), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

    static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
        let fold = CS.ignoresCase(comparison)
        return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
    }

    static func lastIndexOf(_ s: String, _ what: String) -> Int { return CS.find(Array(s.unicodeScalars), Array(what.unicodeScalars), from: 0, backwards: true) }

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

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
    }

    /// IFormattable.ToString(format, provider).
    static func formatted(_ value: Any, _ format: String?) -> String { return format == nil || format == "" ? CS.str(value) : CS.format(value, format!) }

    /// IComparable.CompareTo for values of any type.
    static func orderOf(_ a: Any?, _ b: Any?) throws -> Int {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil ? 0 : -1 }
        guard let y = CS.plain(b) else { return 1 }
        if let s = x as? String, let t = y as? String { return CS.compare(s, t, .currentCulture) }
        if let s = x as? Bool, let t = y as? Bool { return s == t ? 0 : s ? 1 : -1 }
        func go<T: Comparable>(_ v: T) throws -> Int {
            guard let w = y as? T else { throw ArgumentException("Object must be of type \(T.self).") }
            return v < w ? -1 : v == w ? 0 : 1
        }
        guard let c = x as? any Comparable else { throw ArgumentException("At least one object must implement IComparable.") }
        return try go(c)
    }

    static func url(_ text: String) throws -> URL {
        // A full file path is a file:// address, as new Uri("C:\\...") or new Uri("/...") gives in .NET.
        if text.hasPrefix("/") || text.hasPrefix("\\\\") { return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/")) }
        if text.count > 2, text.dropFirst().hasPrefix(":"), text.first!.isLetter, ["\\", "/"].contains(text[text.index(text.startIndex, offsetBy: 2)]) {
            return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/"))
        }
        guard let u = URL(string: text), u.scheme != nil else { throw FormatException("Invalid URI: The format of the URI could not be determined.") }
        return u
    }

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
    }

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func int(_ d: Decimal) -> Int { return NSDecimalNumber(decimal: CS.truncate(d)).intValue }

    static func round(_ d: Decimal, _ digits: Int, _ how: MidpointRounding = .toEven) -> Decimal {
        switch how {
        case .toEven: return CS.rounded(d, digits, .bankers)
        case .awayFromZero: return CS.rounded(d, digits, .plain)
        case .toZero: return CS.rounded(d, digits, d < 0 ? .up : .down)
        case .toNegativeInfinity: return CS.rounded(d, digits, .down)
        case .toPositiveInfinity: return CS.rounded(d, digits, .up)
        }
    }
    static func round(_ d: Double, _ digits: Int, _ how: MidpointRounding = .toEven) -> Double {
        let power = pow(10.0, Double(digits))
        let n = d * power
        switch how {
        case .toEven: return n.rounded(.toNearestOrEven) / power
        case .awayFromZero: return n.rounded(.toNearestOrAwayFromZero) / power
        case .toZero: return n.rounded(.towardZero) / power
        case .toNegativeInfinity: return n.rounded(.down) / power
        case .toPositiveInfinity: return n.rounded(.up) / power
        }
    }

    static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

    static func parseDouble(_ text: String) throws -> Double {
        guard let n = CS.toDouble(text) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseDecimal(_ text: String) throws -> Decimal {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
        let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
        if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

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

    /// Only "read only" exists on an iPhone.
    static func setFileAttributes(_ path: String, _ new: FileAttributes) throws {
        do {
            let mode = try FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? Int ?? 0o644
            try FileManager.default.setAttributes([.posixPermissions: new.contains(.readOnly) ? mode & ~0o222 : mode | 0o200], ofItemAtPath: path)
        } catch { throw CS.fileError(path, error) }
    }

    static func deleteFile(_ path: String) throws {
        if !CS.fileExists(path) { return }
        do { try FileManager.default.removeItem(atPath: path) } catch { throw CS.fileError(path, error) }
    }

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

    static func folderExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
    }

    static func createFolder(_ path: String) throws {
        do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw IOException(error.localizedDescription) }
    }

    static func path(_ parts: [String]) -> String {
        return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
    }

    static func deleteFolder(_ path: String, _ all: Bool) throws {
        if !CS.folderExists(path) { throw DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        let inside = try FileManager.default.contentsOfDirectory(atPath: path)
        if !all && !inside.isEmpty { throw IOException("The directory is not empty. : '" + path + "'") }
        try FileManager.default.removeItem(atPath: path)
    }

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

    static func copyChange() -> Exception { return NotSupportedException("This collection is a copy in Swift, so changing it here would be lost. Use an ArrayList or a Hashtable.") }

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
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

    static func text(_ scalars: [Unicode.Scalar]) -> String {
        var s = String.UnicodeScalarView()
        s.append(contentsOf: scalars)
        return String(s)
    }

    static func truncate(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, d < 0 ? .up : .down) }

    static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var (from, to) = (d, Decimal())
        NSDecimalRound(&to, &from, digits, mode)
        return to
    }

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
    }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }
}

class CSForm: CSControl {
    var load = [EventHandler]()
    /// As in C#: giving a dialog a result closes it.
    var dialogResult = DialogResult.none { didSet { if dialogResult != .none && CSScreen.isWaiting(self) { CSScreen.close(self) } } }
    private var loaded = false
    func onLoad(_ e: EventArgs) throws { for h in load { try h(self, e) } }
    func appear() {
        if loaded { return }
        loaded = true
        do { try onLoad(EventArgs()) } catch { CSScreen.message(CS.exception(error).message, "Error") }
    }
}

class CSTextBox: CSControl {
    var multiline = false { didSet { redraw() } }
    var readOnly = false { didSet { redraw() } }
    var password = false { didSet { redraw() } }
    var placeholder = "" { didSet { redraw() } }
    var maxLength = 32767
    var passwordChar: Unicode.Scalar = "\0" { didSet { password = passwordChar != "\0" } }
    func clear() { text = "" }
    func appendText(_ s: String) { text += s }
}

class CSLabel: CSControl { }

class CSButton: CSControl {
    /// When it is not None, a click closes the form with this result.
    var dialogResult = DialogResult.none
    func pressed() {
        tapped()
        if dialogResult != .none, let f = form { f.dialogResult = dialogResult; CSScreen.close(f) }
    }
}

class CSListBox: CSControl {
    /// A row was tapped: it is selected first, so that a Click or DoubleClick finds it as SelectedItem.
    func tappedRow(_ i: Int) {
        guard enabled, items.all.indices.contains(i) else { return }
        selectedIndex = i
        tapped(i)
    }
    lazy var items = CSListItems(self)
    /// The property of the items that is shown, as DisplayMember.
    var displayMember = "" { didSet { redraw() } }
    func label(_ i: Int) -> String {
        guard items.all.indices.contains(i) else { return "" }
        let item = items.all[i]
        if displayMember == "" { return CS.str(item) }
        let n = displayMember.lowercased()
        if let d = item as? CSDynamic, let v = d.csGet(n) { return CS.str(v) }
        var mirror: Mirror? = Mirror(reflecting: item)
        while let m = mirror {
            for c in m.children where c.label?.lowercased() == n { return CS.str(c.value) }
            mirror = m.superclassMirror
        }
        return CS.str(item)
    }
    var selectedIndex = -1 {
        didSet {
            if selectedIndex == oldValue { return }
            if self is CSComboBox { text = selectedItem.map { CS.str($0) } ?? "" }
            redraw()
            fire(changed)
        }
    }
    var selectedItem: Any? {
        get { return items.all.indices.contains(selectedIndex) ? items.all[selectedIndex] : nil }
        set { selectedIndex = items.all.firstIndex(where: { CS.same($0, newValue) }) ?? -1 }
    }
}

class CSCheckBox: CSControl {
    var checked = false { didSet { if checked != oldValue { redraw(); fire(changed) } } }
}

class CSComboBox: CSListBox { }

class CSTimer: CSDynamic {
    var tick = [EventHandler]()
    var interval = 100 { didSet { if enabled { stop(); start() } } }
    private var timer: Timer?
    private var running = false
    var enabled: Bool { get { return running } set { if newValue { start() } else { stop() } } }
    /// It ticks on the main thread, as a window timer does in C#, also when the program that starts it runs on another.
    private func onMain(_ work: @escaping () -> Void) { if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) } }
    func start() {
        if running { return }
        running = true
        let every = Double(interval) / 1000
        onMain {
            guard self.running, self.timer == nil else { return }
            let t = Timer(timeInterval: every, repeats: true) { _ in
                do { for h in self.tick { try h(self, EventArgs()) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
            }
            RunLoop.main.add(t, forMode: .common)
            self.timer = t
        }
    }
    func stop() {
        running = false
        onMain { self.timer?.invalidate(); self.timer = nil }
    }

    // By name, for PowerShell: $timer.Add_Tick({ ... }), $timer.Interval, $timer.Start().
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "interval": return .some(interval)
        case "enabled", "isenabled": return .some(enabled)
        default: return nil
        }
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        switch n {
        // A WinForms timer has milliseconds, a WPF DispatcherTimer a TimeSpan.
        case "interval": if let t = v as? TimeSpan { interval = Int(t.totalMilliseconds) } else { interval = try CSReflect.int(v) }; return true
        case "enabled", "isenabled": enabled = (CS.plain(v) as? Bool) ?? false; return true
        default: return false
        }
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        switch n {
        case "add_tick":
            guard let h = (a.first ?? nil) as? EventHandler else { throw InvalidCastException("The handler of Tick must be a script block or a function.") }
            tick.append(h)
            return .some(nil)
        case "remove_tick": tick = []; return .some(nil)
        case "start": start(); return .some(nil)
        case "stop": stop(); return .some(nil)
        case "dispose": stop(); tick = []; return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Interval", "Enabled"] }
}

struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
}
extension CSSize: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSSize(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
}

struct CSPoint: Hashable {
    var x: Int, y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}
extension CSPoint: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSPoint(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
}

struct CSColor: Hashable {
    let r: Int, g: Int, b: Int, a: Int
    init(_ r: Int, _ g: Int, _ b: Int, _ a: Int = 255) { (self.r, self.g, self.b, self.a) = (r, g, b, a) }
    var color: Color { return Color(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255) }
}

class CSFont {
    let name: String, size: Float, style: FontStyle
    init(_ name: String, _ size: Float, _ style: FontStyle = []) { (self.name, self.size, self.style) = (name, size, style) }
    /// Windows counts in points of 1/72 inch on a screen of 96 dots; 9 there looks like 17 on a phone.
    var font: Font {
        let f = Font.system(size: CGFloat(size) * 17 / 9, weight: style.contains(.bold) ? .bold : .regular)
        return style.contains(.italic) ? f.italic() : f
    }
}
/// New-Object System.Drawing.Font "Segoe UI", 9.5 [, style]
extension CSFont: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? {
        guard a.count >= 2 else { return nil }
        let style = a.count > 2 ? ((CS.plain(a[2]) as? FontStyle) ?? []) : []
        return CSFont(CS.str(a[0]), Float(try CSReflect.double(a[1])), style)
    }
}

struct FontStyle: OptionSet {
    let rawValue: Int
    static let regular: FontStyle = []
    static let bold = FontStyle(rawValue: 1)
    static let italic = FontStyle(rawValue: 2)
    static let underline = FontStyle(rawValue: 4)
    static let strikeout = FontStyle(rawValue: 8)
}

class CSControl: NSObject, ObservableObject, Identifiable {
    /// Written out, as no property here is @Published: the views of this control listen to exactly this one.
    let objectWillChange = ObservableObjectPublisher()
    var text = "" { didSet { if text != oldValue { redraw(); fire(textChanged) } } }
    var name = ""
    var visible = true { didSet { redraw() } }
    var enabled = true { didSet { redraw() } }
    var tag: Any?
    var top = 0 { didSet { redraw() } }
    var left = 0 { didSet { redraw() } }
    var width = 0
    var height = 0
    var backColor: CSColor? { didSet { redraw() } }
    var foreColor: CSColor? { didSet { redraw() } }
    var font: CSFont? { didSet { redraw() } }
    var click = [EventHandler]()
    var doubleClick = [EventHandler]()
    private var lastTap = Date.distantPast, lastPlace = -1
    /// A tap is a click, and a second one soon after it on the same place is a double click, as with a mouse.
    func tapped(_ place: Int = 0) {
        let now = Date(), again = place == lastPlace && now.timeIntervalSince(lastTap) < 0.5
        lastTap = again ? .distantPast : now
        lastPlace = place
        fire(click)
        if again { fire(doubleClick) }
    }
    var textChanged = [EventHandler]()
    var changed = [EventHandler]()
    /// Only the Enter key: the return key of the keyboard of the phone.
    var keyDown = [EventHandler]()
    lazy var controls = CSControls(self)
    weak var parent: CSControl?

    var location: CSPoint { get { return CSPoint(left, top) } set { left = newValue.x; top = newValue.y } }
    var size: CSSize { get { return CSSize(width, height) } set { width = newValue.width; height = newValue.height } }
    func setBounds(_ x: Int, _ y: Int, _ w: Int, _ h: Int) { location = CSPoint(x, y); size = CSSize(w, h) }
    func show() { visible = true }
    func hide() { visible = false }
    @discardableResult func focus() -> Bool { return enabled }

    /// The whole form is drawn again, as a control can show or hide others.
    func redraw() {
        if Thread.isMainThread { objectWillChange.send(); parent?.redraw() }
        else { DispatchQueue.main.async { self.redraw() } }
    }
    func fire(_ handlers: [EventHandler], _ e: EventArgs = EventArgs()) {
        do { for h in handlers { try h(self, e) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
    }
    /// The return key of the keyboard was pressed.
    func pressEnter() { fire(keyDown, KeyEventArgs(.enter)) }
    /// The form this control is on.
    var form: CSForm? { return self as? CSForm ?? parent?.form }
    /// From top to bottom, and from left to right when two controls are at the same height.
    var shown: [CSControl] {
        return controls.all.enumerated().filter { $0.element.visible }
            .sorted { ($0.element.top, $0.element.left, $0.offset) < ($1.element.top, $1.element.left, $1.offset) }.map { $0.element }
    }
}

/// PowerShell code reads and changes controls by name: $button.Text = "Go"; $button.Add_Click({ ... })
extension CSControl: CSDynamic {
    private static let looks: Set<String> = ["font", "backcolor", "forecolor", "cursor", "usewaitcursor", "anchor", "dock", "integralheight", "startposition", "topmost", "formborderstyle", "maximizebox", "minimizebox", "autosize", "borderstyle", "flatstyle", "textalign", "padding", "margin", "tabindex", "tabstop", "showintaskbar", "keypreview", "acceptbutton", "cancelbutton", "icon", "marqueeanimationspeed", "scrollbars", "wordwrap", "multicolumn"]
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "text": return .some(text)
        case "name": return .some(name)
        case "visible": return .some(visible)
        case "enabled": return .some(enabled)
        case "tag": return .some(tag)
        case "top": return .some(top)
        case "left": return .some(left)
        case "width": return .some(width)
        case "height": return .some(height)
        case "location": return .some(location)
        case "size": return .some(size)
        case "controls": return .some(controls.all.map { $0 as Any })
        case "parent": return .some(parent)
        case "focused", "ismouseover", "usewaitcursor": return .some(false)
        default: break
        }
        switch self {
        case let c as CSCheckBox where n == "checked": return .some(c.checked)
        case let c as CSRadioButton where n == "checked": return .some(c.checked)
        case let c as CSListBox:
            switch n {
            case "selectedindex": return .some(c.selectedIndex)
            case "selecteditem": return .some(c.selectedItem)
            case "items": return .some(c.items.all)
            case "displaymember": return .some(c.displayMember)
            default: break
            }
        case let c as CSNumeric where n == "value": return .some(c.value)
        case let c as CSProgress where n == "value" || n == "maximum" || n == "minimum": return .some(n == "value" ? c.value : n == "maximum" ? c.maximum : c.minimum)
        case let c as CSDatePicker where n == "value": return .some(c.value)
        case let c as CSTextBox where n == "readonly": return .some(c.readOnly)
        case let c as CSForm where n == "dialogresult": return .some(c.dialogResult)
        case let c as CSButton where n == "dialogresult": return .some(c.dialogResult)
        default: break
        }
        return CSControl.looks.contains(n) ? .some(nil) : nil
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        let v = CS.plain(v)
        func number() -> Int { return (v as? Int) ?? (v as? Double).map { Int($0) } ?? Int(CS.str(v)) ?? 0 }
        func flag() -> Bool { return (v as? Bool) ?? (CS.str(v).lowercased() == "true") }
        switch n {
        case "text": text = CS.str(v); return true
        case "name": name = CS.str(v); return true
        case "visible": visible = flag(); return true
        case "enabled": enabled = flag(); return true
        case "tag": tag = v; return true
        case "top": top = number(); return true
        case "left": left = number(); return true
        case "width": width = number(); return true
        case "height": height = number(); return true
        case "location": if let p = v as? CSPoint { location = p }; return true
        case "size": if let s = v as? CSSize { size = s }; return true
        default: break
        }
        switch self {
        case let c as CSCheckBox where n == "checked": c.checked = flag(); return true
        case let c as CSRadioButton where n == "checked": c.checked = flag(); return true
        case let c as CSListBox where n == "selectedindex": c.selectedIndex = number(); return true
        case let c as CSListBox where n == "selecteditem": c.selectedItem = v; return true
        case let c as CSListBox where n == "displaymember": c.displayMember = CS.str(v); return true
        case let c as CSProgress where n == "value": c.value = number(); return true
        case let c as CSProgress where n == "maximum": c.maximum = number(); return true
        case let c as CSProgress where n == "minimum": c.minimum = number(); return true
        case let c as CSNumeric where n == "value": c.value = Decimal(number()); return true
        case let c as CSDatePicker where n == "value": if let d = v as? Date { c.value = d }; return true
        case let c as CSTextBox where n == "readonly": c.readOnly = flag(); return true
        case let c as CSButton where n == "dialogresult": if let d = v as? DialogResult { c.dialogResult = d }; return true
        case let c as CSForm where n == "dialogresult": if let d = v as? DialogResult { c.dialogResult = d }; return true
        default: break
        }
        return CSControl.looks.contains(n)
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        if n.hasPrefix("add_") {
            guard let h = (a.first ?? nil) as? EventHandler else { throw InvalidCastException("The handler of " + n.dropFirst(4) + " must be a script block or a function.") }
            switch n.dropFirst(4) {
            case "click", "mouseclick": click.append(h)
            case "doubleclick", "mousedoubleclick": doubleClick.append(h)
            case "textchanged": textChanged.append(h)
            case "keydown", "keyup", "keypress": keyDown.append(h)
            case "selectedindexchanged", "valuechanged", "checkedchanged", "scroll": changed.append(h)
            case "load", "shown": (self as? CSForm)?.load.append(h)
            default: break
            }
            return .some(nil)
        }
        switch n {
        case "show": if let f = self as? CSForm { CSScreen.open(f) } else { show() }; return .some(nil)
        case "showdialog": if let f = self as? CSForm { return .some(CSScreen.dialog(f)) }; return nil
        case "close": if let f = self as? CSForm { CSScreen.close(f) }; return .some(nil)
        case "hide": hide(); return .some(nil)
        case "focus", "select", "activate", "bringtofront": return .some(focus())
        case "performclick": fire(click); return .some(nil)
        case "refresh", "invalidate", "update", "suspendlayout", "resumelayout", "dispose": redraw(); return .some(nil)
        case "clear": (self as? CSTextBox)?.clear(); return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Name", "Text", "Visible", "Enabled"] }
}

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

/// The forms that are open, the last one on top, and the message that is shown.
class CSScreen: ObservableObject {
    static let shared = CSScreen()
    @Published var forms = [CSForm]()
    @Published var messages = [CSMessage]()
    private static func onMain(_ work: @escaping () -> Void) { if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) } }
    static func show(_ form: CSForm) { onMain { shared.forms = [form] } }
    @discardableResult static func open(_ form: CSForm) -> DialogResult {
        onMain { if !shared.forms.contains(where: { $0 === form }) { shared.forms.append(form) } }
        return .none
    }

    // The program runs off the main thread, so ShowDialog and Application.Run can wait for the form to close, as in C#.
    private static let lock = NSLock()
    private static var waiting = [ObjectIdentifier: DispatchSemaphore]()
    static func isWaiting(_ form: CSForm) -> Bool { lock.lock(); defer { lock.unlock() }; return waiting[ObjectIdentifier(form)] != nil }
    private static func wait(_ form: CSForm, _ put: (CSForm) -> Void) {
        let done = DispatchSemaphore(value: 0)
        lock.lock(); waiting[ObjectIdentifier(form)] = done; lock.unlock()
        put(form)
        done.wait()
    }
    /// Form.ShowDialog: on top of the others, and back with its result once it is closed.
    @discardableResult static func dialog(_ form: CSForm) -> DialogResult {
        if Thread.isMainThread { return open(form) }
        form.dialogResult = .none
        wait(form) { _ = open($0) }
        return form.dialogResult == .none ? .cancel : form.dialogResult
    }
    /// Application.Run: the form, and back once it is closed.
    static func run(_ form: CSForm) {
        if Thread.isMainThread { show(form); return }
        wait(form) { show($0) }
    }
    /// The last form can close too: what the program prints is shown again.
    static func close(_ form: CSForm) {
        onMain { shared.forms.removeAll { $0 === form } }
        lock.lock(); let done = waiting.removeValue(forKey: ObjectIdentifier(form)); lock.unlock()
        done?.signal()
    }
    @discardableResult static func message(_ text: String, _ title: String = "") -> DialogResult {
        // Also in the printed text, so it is still there after OK.
        print(title.isEmpty ? text : title + ": " + text)
        onMain { put(CSMessage(text: text, title: title)) }
        return .ok
    }
    private static func put(_ m: CSMessage) {
        #if canImport(UIKit)
        // While a XAML window covers the screen, the message goes on top of it. It waits a moment first, as code
        // often closes the window right after the message; then it shows in the normal way.
        func top() -> UIViewController? {
            guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return nil }
            var t = (scene.windows.first { $0.isKeyWindow } ?? scene.windows.first)?.rootViewController
            while let p = t?.presentedViewController, !p.isBeingDismissed { t = p }
            return t
        }
        if let t = top(), t.presentingViewController != nil, !(t is UIAlertController) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                guard let t = top(), t.presentingViewController != nil, !(t is UIAlertController) else { shared.messages.append(m); return }
                let box = UIAlertController(title: m.title, message: m.text, preferredStyle: .alert)
                box.addAction(UIAlertAction(title: "OK", style: .default))
                t.present(box, animated: true)
            }
            return
        }
        #endif
        shared.messages.append(m)
    }
    @discardableResult static func message(_ text: String, _ title: String, _ buttons: MessageBoxButtons) throws -> DialogResult {
        if buttons != .ok { throw NotSupportedException("A question with several buttons cannot wait for the answer: " + text) }
        return message(text, title)
    }
}

/// Put this in the app to show the forms of the program.
struct CSScreenView: View {
    @ObservedObject private var screen = CSScreen.shared
    var body: some View {
        // A ZStack that fills the screen, so that a message box can show when no window is open.
        ZStack {
            Color.clear.allowsHitTesting(false)
            // Opaque: what the program prints is underneath.
            if let form = screen.forms.last { CSFormView(form: form, canClose: screen.forms.count > 1).id(ObjectIdentifier(form)).background(Rectangle().fill(.background).ignoresSafeArea()) }
        }
        .alert(screen.messages.first?.title ?? "", isPresented: Binding(get: { !screen.messages.isEmpty }, set: { if !$0 && !screen.messages.isEmpty { screen.messages.removeFirst() } })) {
            Button("OK") { }
        } message: { Text(screen.messages.first?.text ?? "") }
    }
}

typealias EventHandler = (Any?, EventArgs) throws -> Void

enum DialogResult { case none, ok, cancel, abort, retry, ignore, yes, no, tryAgain, `continue` }

class CSListItems {
    private(set) var all = [Any]()
    private unowned let owner: CSListBox
    init(_ owner: CSListBox) { self.owner = owner }
    @discardableResult func add(_ item: Any?) -> Int { all.append(item ?? ""); owner.redraw(); return all.count - 1 }
    func addRange(_ items: [Any?]) { for i in items { add(i) } }
    func clear() { all = []; owner.selectedIndex = -1; owner.redraw() }
    func removeAt(_ i: Int) {
        all.remove(at: i)
        if owner.selectedIndex == i { owner.selectedIndex = -1 } else if owner.selectedIndex > i { owner.selectedIndex -= 1 }
        owner.redraw()
    }
    func remove(_ item: Any?) { if let i = all.firstIndex(where: { CS.same($0, item) }) { removeAt(i) } }
    func contains(_ item: Any?) -> Bool { return all.contains { CS.same($0, item) } }
    var count: Int { return all.count }
    subscript(_ i: Int) -> Any { return all[i] }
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

/// Finding properties and methods by name while the app runs, which .NET does with reflection.
/// Objects of the app's own classes are read with Mirror; helper classes answer through CSDynamic.
enum CSReflect {
    /// Is the value of this type? Works for classes, structs, enums and protocols.
    static func isInstance(_ v: Any, _ t: Any.Type) -> Bool {
        func check<T>(_: T.Type) -> Bool { return v is T }
        return _openExistential(t, do: check)
    }
    /// Can a value of type a be used where type b is asked for?
    static func isAssignable(_ a: Any.Type, to b: Any.Type) -> Bool {
        func outer<B>(_: B.Type) -> Bool {
            func inner<A>(_: A.Type) -> Bool { return A.self is B.Type }
            return _openExistential(a, do: inner)
        }
        return a == b || _openExistential(b, do: outer)
    }
    /// The common types by their name in PowerShell or .NET, in lower case.
    static func builtIn(_ name: String) -> Any.Type? {
        let n = name.hasPrefix("system.") ? String(name.dropFirst(7)) : name
        switch n {
        case "int", "int32", "long", "int64": return Int.self
        case "string": return String.self
        case "double", "single", "float": return Double.self
        case "decimal": return Decimal.self
        case "bool", "boolean": return Bool.self
        case "datetime": return Date.self
        case "timespan": return TimeSpan.self
        case "char": return Unicode.Scalar.self
        case "byte": return UInt8.self
        case "hashtable", "collections.hashtable": return Hashtable.self
        case "collections.arraylist", "arraylist": return ArrayList.self
        case "uri": return URL.self
        case "math": return CSMath.self
        case "type": return Any.Type.self
        default: return nil
        }
    }
    static func wrapped(_ t: Any.Type) -> Any.Type? { return (t as? CSOptionalType.Type)?.csWrapped }
    static func element(_ t: Any.Type) -> Any.Type? { return (t as? CSArrayType.Type)?.csElement }
    static func name(_ t: Any.Type) -> String { return String(reflecting: t) }

    /// A whole number from any value; text such as "3.7" is rounded, as PowerShell does.
    static func int(_ v: Any?) throws -> Int {
        if let s = CS.plain(v) as? String {
            let t = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "")
            if t == "" { return 0 }
            if let i = Int(t) { return i }
            if t.lowercased().hasPrefix("0x"), let i = Int(t.dropFirst(2), radix: 16) { return i }
            if let d = Double(t) { return try CS.wholeNumber(d) }
        }
        return try CS.wholeNumber(v)
    }
    static func double(_ v: Any?) throws -> Double {
        if let s = CS.plain(v) as? String { let t = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ""); if t == "" { return 0 }; if let d = Double(t) { return d } }
        return try CS.realNumber(v)
    }
    /// The items of a list, or the value alone.
    static func items(_ v: Any?) -> [Any?] {
        guard let x = CS.plain(v) else { return [] }
        if x is String { return [x] }
        return (x as? CSItems)?.csItems ?? [x]
    }

    /// A value of type t made from any number or text: nil when t is not a number type.
    static func number(_ v: Any, _ t: Any.Type) throws -> Any? {
        let kinds: [Any.Type] = [Int.self, Int32.self, Int64.self, Int16.self, Int8.self, UInt8.self, UInt16.self, UInt32.self, UInt64.self, UInt.self, Double.self, Float.self, Decimal.self]
        guard kinds.contains(where: { $0 == t }) else { return nil }
        if t == Decimal.self, let s = v as? String {
            guard let d = Decimal(string: s.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces), locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("Input string was not in a correct format.") }
            return d
        }
        if t == Double.self { return try double(v) }
        if t == Float.self { return Float(try double(v)) }
        if t == Decimal.self { return try CS.exactNumber(v) }
        let i = try int(v)
        func fit<I: FixedWidthInteger>(_: I.Type) throws -> I {
            guard let x = I(exactly: i) else { throw OverflowException("Value was either too large or too small for " + String(describing: I.self) + ".") }
            return x
        }
        switch t {
        case is Int32.Type: return try fit(Int32.self)
        case is Int64.Type: return try fit(Int64.self)
        case is Int16.Type: return try fit(Int16.self)
        case is Int8.Type: return try fit(Int8.self)
        case is UInt8.Type: return try fit(UInt8.self)
        case is UInt16.Type: return try fit(UInt16.self)
        case is UInt32.Type: return try fit(UInt32.self)
        case is UInt64.Type: return try fit(UInt64.self)
        case is UInt.Type: return try fit(UInt.self)
        default: return i
        }
    }

    /// The value a type has when nothing is given: 0, false, "" or an empty date.
    static func zero(_ t: Any.Type) -> Any? {
        switch t {
        case is Int.Type: return 0
        case is Int32.Type: return Int32(0)
        case is Int64.Type: return Int64(0)
        case is UInt8.Type: return UInt8(0)
        case is UInt32.Type: return UInt32(0)
        case is Double.Type: return 0.0
        case is Float.Type: return Float(0)
        case is Decimal.Type: return Decimal(0)
        case is Bool.Type: return false
        case is Date.Type: return Date.distantPast
        case is TimeSpan.Type: return TimeSpan(0)
        default: return nil
        }
    }

    /// Mirror labels without what Swift adds for lazy and wrapped properties.
    private static func label(_ l: String) -> String {
        var s = l
        if s.hasPrefix("$__lazy_storage_$_") { s = String(s.dropFirst(18)) }
        if s.hasPrefix("_") { s = String(s.dropFirst()) }
        return s
    }
    private static func unwrap(_ v: Any) -> Any? {
        let m = Mirror(reflecting: v)
        if m.displayStyle == .optional { return m.children.first.map { $0.value } }
        return v
    }

    /// A property by name (in lower case): nil when there is none.
    static func get(_ o: Any, _ n: String) -> Any?? {
        if let d = o as? CSDynamic, let v = d.csGet(n) { return v }
        switch o {
        case let s as String:
            if n == "length" || n == "count" { return .some(CS.length(s)) }
        case let f as FileSystemInfo:
            switch n {
            case "name": return .some(f.name)
            case "fullname", "pspath": return .some(f.fullName)
            case "extension": return .some(f.suffix)
            case "exists": return .some(f.exists)
            case "lastwritetime": return .some(f.lastWriteTime)
            case "creationtime": return .some(f.creationTime)
            case "length": if let file = f as? FileInfo { return .some(try? file.length()) }
            case "directoryname": if let file = f as? FileInfo { return .some(file.directoryName) }
            case "psiscontainer": return .some(f is DirectoryInfo)
            default: break
            }
        case let p as CGPoint:
            if n == "x" { return .some(Double(p.x)) }
            if n == "y" { return .some(Double(p.y)) }
        case let d as Date:
            let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday], from: d)
            switch n {
            case "year": return .some(c.year ?? 0)
            case "month": return .some(c.month ?? 0)
            case "day": return .some(c.day ?? 0)
            case "hour": return .some(c.hour ?? 0)
            case "minute": return .some(c.minute ?? 0)
            case "second": return .some(c.second ?? 0)
            case "millisecond": return .some((c.nanosecond ?? 0) / 1_000_000)
            case "dayofweek": return .some(Calendar(identifier: .gregorian).weekdaySymbols[(c.weekday ?? 1) - 1])
            case "dayofyear": return .some(Calendar.current.ordinality(of: .day, in: .year, for: d) ?? 0)
            case "date": return .some(Calendar.current.startOfDay(for: d))
            case "timeofday": return .some(TimeSpan(d.timeIntervalSince(Calendar.current.startOfDay(for: d))))
            case "ticks": return .some(Int((d.timeIntervalSince1970 + 62_135_596_800) * 10_000_000))
            default: break
            }
        case let t as TimeSpan:
            let all = t.totalSeconds
            switch n {
            case "totaldays": return .some(all / 86400)
            case "totalhours": return .some(all / 3600)
            case "totalminutes": return .some(all / 60)
            case "totalseconds": return .some(all)
            case "totalmilliseconds": return .some(all * 1000)
            case "days": return .some(Int(all / 86400))
            case "hours": return .some(Int(all / 3600) % 24)
            case "minutes": return .some(Int(all / 60) % 60)
            case "seconds": return .some(Int(all) % 60)
            case "milliseconds": return .some(Int(all * 1000) % 1000)
            case "ticks": return .some(Int(all * 10_000_000))
            default: break
            }
        case let e as Exception:
            switch n {
            case "message": return .some(e.message)
            case "innerexception": return .some(e.innerException)
            case "stacktrace": return .some("")
            default: break
            }
        case let e as DictionaryEntry:
            switch n {
            case "key", "name": return .some(e.key)
            case "value": return .some(e.value)
            default: break
            }
        case let t as CSWaitable:
            switch n {
            case "result": return .some(try? t.csResult())
            case "iscompleted": return .some((try? t.csWait(0)) ?? true)
            default: break
            }
        case let u as URL:
            switch n {
            case "absoluteuri", "originalstring": return .some(u.absoluteString)
            case "host": return .some(u.host ?? "")
            case "scheme": return .some(u.scheme ?? "")
            case "port": return .some(u.port ?? (u.scheme == "https" ? 443 : 80))
            case "absolutepath", "localpath": return .some(u.path)
            case "query": return .some(u.query.map { "?" + $0 } ?? "")
            default: break
            }
        case let m as CSMap:
            switch n {
            case "count": return .some(m.csCount)
            case "keys": return .some(m.csKeys)
            case "values": return .some(m.csValues.map { $0 as Any })
            default: break
            }
        case let c as CSCollection:
            if n == "count" || n == "length" { return .some(c.csCount) }
        default: break
        }
        var mirror: Mirror? = Mirror(reflecting: o)
        while let m = mirror {
            for child in m.children { if let l = child.label, label(l).lowercased() == n { return .some(unwrap(child.value)) } }
            mirror = m.superclassMirror
        }
        return nil
    }

    /// Changes a property by name (in lower case): false when there is none that can be changed.
    static func set(_ o: Any, _ n: String, _ value: Any?) throws -> Bool {
        if let d = o as? CSDynamic { return try d.csSet(n, value) }
        return false
    }

    /// The names of the properties worth showing.
    static func names(_ o: Any) -> [String] {
        if let d = o as? CSDynamic, !d.csNames.isEmpty { return d.csNames }
        var all = [String]()
        var mirror: Mirror? = Mirror(reflecting: o)
        var chain = [Mirror]()
        while let m = mirror { chain.insert(m, at: 0); mirror = m.superclassMirror }
        for m in chain { for child in m.children { if let l = child.label { let s = label(l); let up = s.prefix(1).uppercased() + s.dropFirst(); if !all.contains(up) { all.append(up) } } } }
        return all
    }

    /// Calls a method by name (in lower case): nil when there is none.
    static func call(_ o: Any, _ n: String, _ a: [Any?]) throws -> Any?? {
        if let d = o as? CSDynamic, let r = try d.csCall(n, a) { return r }
        let s0 = a.count > 0 ? CS.str(a[0]) : "", c = a.count
        switch o {
        case let s as String:
            switch (n, c) {
            case ("tostring", _), ("clone", 0), ("normalize", _): return .some(s)
            case ("toupper", _), ("toupperinvariant", _): return .some(s.uppercased())
            case ("tolower", _), ("tolowerinvariant", _): return .some(s.lowercased())
            case ("trim", 0): return .some(s.trimmingCharacters(in: .whitespacesAndNewlines))
            case ("trimstart", 0): return .some(CS.trim(s, nil, end: false))
            case ("trimend", 0): return .some(CS.trim(s, nil, start: false))
            case ("trim", _), ("trimstart", _), ("trimend", _):
                let chars = a.flatMap { x -> [Unicode.Scalar] in (x as? [Unicode.Scalar]) ?? Array(CS.str(x).unicodeScalars) }
                return .some(CS.trim(s, chars, start: n != "trimend", end: n != "trimstart"))
            case ("substring", 1): return .some(CS.substring(s, try int(a[0])))
            case ("substring", 2): return .some(CS.substring(s, try int(a[0]), try int(a[1])))
            case ("startswith", _): return .some(CS.startsWith(s, s0, c > 1 && CS.str(a[1]).lowercased().contains("ignorecase") ? .ordinalIgnoreCase : .ordinal))
            case ("endswith", _): return .some(CS.endsWith(s, s0, c > 1 && CS.str(a[1]).lowercased().contains("ignorecase") ? .ordinalIgnoreCase : .ordinal))
            case ("contains", 1): return .some(CS.contains(s, s0))
            case ("indexof", 1): return .some(CS.indexOf(s, s0))
            case ("indexof", 2): return .some(CS.indexOf(s, s0, from: try int(a[1])))
            case ("lastindexof", 1): return .some(CS.lastIndexOf(s, s0))
            case ("replace", 2): return .some(s.replacingOccurrences(of: s0, with: CS.str(a[1])))
            case ("padleft", _), ("padright", _):
                let w = try int(a[0]), fill = c > 1 ? CS.str(a[1]) : " ", extra = String(repeating: fill, count: Swift.max(0, w - CS.length(s)))
                return .some(n == "padleft" ? extra + s : s + extra)
            case ("split", _):
                if c == 0 { return .some(CS.split(s, [" "])) }
                let chars = a[0] as? [Unicode.Scalar] ?? Array(s0.unicodeScalars)
                return .some(CS.split(s, chars))
            case ("tochararray", 0): return .some(Array(s.unicodeScalars))
            case ("insert", 2): return .some(CS.substring(s, 0, try int(a[0])) + CS.str(a[1]) + CS.substring(s, try int(a[0])))
            case ("remove", 1): return .some(CS.substring(s, 0, try int(a[0])))
            case ("remove", 2): let i = try int(a[0]); return .some(CS.substring(s, 0, i) + CS.substring(s, i + (try int(a[1]))))
            case ("equals", 1): return .some(s == s0)
            case ("compareto", 1): return .some(CS.compare(s, s0, .ordinal))
            case ("gethashcode", 0): return .some(s.hashValue)
            default: break
            }
        case let d as Date:
            switch (n, c) {
            case ("tostring", 0): return .some(CS.str(d))
            case ("tostring", _): return .some(CS.format(d, s0))
            case ("adddays", 1): return .some(d.addingTimeInterval(try double(a[0]) * 86400))
            case ("addhours", 1): return .some(d.addingTimeInterval(try double(a[0]) * 3600))
            case ("addminutes", 1): return .some(d.addingTimeInterval(try double(a[0]) * 60))
            case ("addseconds", 1): return .some(d.addingTimeInterval(try double(a[0])))
            case ("addmilliseconds", 1): return .some(d.addingTimeInterval(try double(a[0]) / 1000))
            case ("addmonths", 1): return .some(Calendar.current.date(byAdding: .month, value: try int(a[0]), to: d) ?? d)
            case ("addyears", 1): return .some(Calendar.current.date(byAdding: .year, value: try int(a[0]), to: d) ?? d)
            case ("add", 1): return .some(d.addingTimeInterval((a[0] as? TimeSpan)?.totalSeconds ?? 0))
            case ("subtract", 1):
                if let o = a[0] as? Date { return .some(TimeSpan(d.timeIntervalSince(o))) }
                return .some(d.addingTimeInterval(-((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            case ("tolocaltime", 0), ("touniversaltime", 0): return .some(d)
            default: break
            }
        case let t as TimeSpan:
            switch (n, c) {
            case ("tostring", 0): return .some(t.description)
            case ("tostring", _): return .some(CS.format(t, s0))
            case ("add", 1): return .some(TimeSpan(t.totalSeconds + ((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            case ("subtract", 1): return .some(TimeSpan(t.totalSeconds - ((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            default: break
            }
        case let l as ArrayList:
            switch (n, c) {
            case ("add", 1): return .some(l.addItem(a[0]))
            case ("addrange", 1): l.addRange(items(a[0])); return .some(nil)
            case ("remove", 1): l.remove(a[0]); return .some(nil)
            case ("removeat", 1): try l.removeItem(try int(a[0])); return .some(nil)
            case ("insert", 2): try l.insertItem(try int(a[0]), a[1]); return .some(nil)
            case ("clear", 0): l.clearItems(); return .some(nil)
            case ("contains", 1): return .some(l.place(a[0]) >= 0)
            case ("indexof", 1): return .some(l.place(a[0]))
            case ("toarray", _): return .some(l.items.map { $0 as Any })
            case ("reverse", 0): l.reverse(); return .some(nil)
            case ("sort", 0): try l.sort(); return .some(nil)
            default: break
            }
        case let t as CSWaitable:
            switch (n, c) {
            case ("wait", 0): try t.csWait(nil); return .some(true)
            case ("wait", 1): return .some(try t.csWait(try int(a[0])))
            case ("getawaiter", 0): return .some(t)
            case ("getresult", 0), ("result", 0): return .some(try t.csResult())
            default: break
            }
        case let m as CSMap:
            switch (n, c) {
            case ("add", 2): try m.addNew(a[0], a[1]); return .some(nil)
            case ("remove", 1): try m.drop(a[0]); return .some(nil)
            case ("clear", 0): try m.dropAll(); return .some(nil)
            case ("containskey", 1), ("contains", 1): return .some(m.has(a[0]))
            case ("containsvalue", 1): return .some(m.csValues.contains { CS.same($0, a[0]) })
            case ("clone", 0): return .some((m as? Hashtable)?.copy() ?? m)
            case ("getenumerator", 0): return .some(m.csItems)
            default: break
            }
        case let list as CSItems:
            let items = list.csItems
            switch (n, c) {
            case ("contains", 1): return .some(items.contains { CS.same($0, a[0]) })
            case ("indexof", 1): return .some(items.firstIndex { CS.same($0, a[0]) } ?? -1)
            case ("getvalue", 1): let i = try int(a[0]); return .some(items.indices.contains(i) ? items[i] : nil)
            case ("tostring", 0): return .some(String(reflecting: type(of: o)))
            case ("getenumerator", 0): return .some(items)
            case ("add", _), ("remove", _), ("clear", _), ("insert", _), ("removeat", _):
                throw NotSupportedException("Collection was of a fixed size. Use an ArrayList or a List to add and remove items.")
            default: break
            }
        default: break
        }
        switch (n, c) {
        case ("tostring", 0): return .some(CS.str(o))
        case ("tostring", _): return .some(CS.formatted(o, s0))
        case ("equals", 1): return .some(CS.same(o, a[0]))
        case ("gethashcode", 0): return .some((o as? AnyHashable)?.hashValue ?? 0)
        case ("gettype", 0): return .some(type(of: o))
        case ("compareto", 1): return .some(try CS.orderOf(o, a[0]))
        case ("dispose", 0), ("close", 0): return .some(nil)
        default: return nil
        }
    }

    /// Calls a static method by name (in lower case), of Math, String, the number types or a type of the app.
    static func callStatic(_ t: Any.Type, _ n: String, _ a: [Any?]) throws -> Any?? {
        if let s = t as? CSStatic.Type, let r = try s.csCallStatic(n, a) { return r }
        let c = a.count
        switch t {
        case is CSMath.Type:
            func d(_ i: Int) throws -> Double { return try double(a[i]) }
            let whole = a.allSatisfy { x in x is Int || x is Int32 || x is Int64 }
            switch (n, c) {
            case ("max", 2): return .some(whole ? Swift.max(try int(a[0]), try int(a[1])) as Any : Swift.max(try d(0), try d(1)) as Any)
            case ("min", 2): return .some(whole ? Swift.min(try int(a[0]), try int(a[1])) as Any : Swift.min(try d(0), try d(1)) as Any)
            case ("abs", 1): return .some(whole ? abs(try int(a[0])) as Any : abs(try d(0)) as Any)
            case ("sign", 1): let v = try d(0); return .some(v > 0 ? 1 : v < 0 ? -1 : 0)
            case ("round", 1): return .some((try d(0)).rounded(.toNearestOrEven))
            case ("round", 2): let p = pow(10, try d(1)); return .some(((try d(0)) * p).rounded(.toNearestOrEven) / p)
            case ("floor", 1): return .some((try d(0)).rounded(.down))
            case ("ceiling", 1): return .some((try d(0)).rounded(.up))
            case ("truncate", 1): return .some((try d(0)).rounded(.towardZero))
            case ("pow", 2): return .some(pow(try d(0), try d(1)))
            case ("sqrt", 1): return .some((try d(0)).squareRoot())
            case ("log", 1): return .some(log(try d(0)))
            case ("log10", 1): return .some(log10(try d(0)))
            case ("exp", 1): return .some(exp(try d(0)))
            case ("sin", 1): return .some(sin(try d(0)))
            case ("cos", 1): return .some(cos(try d(0)))
            case ("tan", 1): return .some(tan(try d(0)))
            case ("atan2", 2): return .some(atan2(try d(0), try d(1)))
            case ("clamp", 3): return .some(Swift.min(Swift.max(try d(0), try d(1)), try d(2)))
            default: break
            }
        case is String.Type:
            switch (n, c) {
            case ("join", _): return .some((c == 2 ? items(a[1]) : Array(a.dropFirst())).map { CS.str($0) }.joined(separator: CS.str(a.first ?? "")))
            case ("concat", _): return .some(a.map { CS.str($0) }.joined())
            case ("isnullorempty", 1): return .some(CS.str(a[0]).isEmpty)
            case ("isnullorwhitespace", 1): return .some(CS.str(a[0]).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            case ("equals", 2): return .some(CS.str(a[0]) == CS.str(a[1]))
            case ("compare", 2): return .some(CS.compare(CS.str(a[0]), CS.str(a[1]), .ordinal))
            default: break
            }
        default:
            if n == "parse" && c >= 1, let v = try number(CS.str(a[0]), t) { return .some(v) }
        }
        return nil
    }

    /// Makes an object of a type that is only known while the app runs.
    static func make(_ t: Any.Type, _ a: [Any?]) throws -> Any? {
        if let m = t as? CSMakeable.Type, let r = try m.csMake(a) { return r }
        if a.isEmpty, let z = zero(t) { return z }
        switch t {
        case is String.Type: return a.isEmpty ? "" : CS.str(a[0])
        case is Hashtable.Type: return Hashtable(ignoreCase: true)
        case is ArrayList.Type: return ArrayList()
        case is Date.Type where a.count >= 3:
            return CSReflect.date(try int(a[0]), try int(a[1]), try int(a[2]), a.count > 3 ? try int(a[3]) : 0, a.count > 4 ? try int(a[4]) : 0, a.count > 5 ? try int(a[5]) : 0)
        case is TimeSpan.Type where a.count == 3: return TimeSpan(Double(try int(a[0]) * 3600 + int(a[1]) * 60 + int(a[2])))
        case is TimeSpan.Type where a.count == 4: return TimeSpan(Double(try int(a[0]) * 86400 + int(a[1]) * 3600 + int(a[2]) * 60 + int(a[3])))
        case is URL.Type where a.count == 1: return try CS.url(CS.str(a[0]))
        default: break
        }
        if let s = t as? CSStatic.Type, let r = try s.csCallStatic("new", a) { return r }
        throw CSOtherException("The app cannot make a " + String(describing: t) + " from " + String(a.count) + " values here. Use the type in the code instead of New-Object with a type name.")
    }
    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ mi: Int, _ s: Int) -> Date {
        return Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: mi, second: s)) ?? Date()
    }

    /// A value for a parameter of a method of the app that is called by name.
    static func cast<T>(_ v: Any?) throws -> T {
        if let x = v as? T { return x }
        if let x = CS.plain(v) as? T { return x }
        if let x = try? number(CS.plain(v) ?? 0, T.self) as? T { return x }
        if T.self == String.self, let x = CS.str(v) as? T { return x }
        if CS.plain(v) == nil, let none = Optional<Any>.none as? T { return none }
        throw InvalidCastException("Cannot convert \"" + CS.str(v) + "\" to " + String(describing: T.self) + ".")
    }
}

class InvalidCastException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified cast is not valid." }
}

/// A type that PowerShell code can make from values: [xml]$text, or New-Object System.Drawing.Font "Segoe UI", 9.
protocol CSMakeable { static func csMake(_ args: [Any?]) throws -> Any? }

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

class CSControls {
    private(set) var all = [CSControl]()
    private unowned let owner: CSControl
    init(_ owner: CSControl) { self.owner = owner }
    func add(_ c: CSControl) { c.parent = owner; all.append(c); owner.redraw() }
    func addRange(_ list: [CSControl]) { for c in list { add(c) } }
    func remove(_ c: CSControl) { all.removeAll { $0 === c }; owner.redraw() }
    func clear() { all = []; owner.redraw() }
    var count: Int { return all.count }
    subscript(_ i: Int) -> CSControl { return all[i] }
}

/// The key of a KeyDown event. A phone reports only the return key, as Keys.Enter.
class KeyEventArgs: EventArgs, CSDynamic {
    let keyCode: Keys
    var handled = false
    var suppressKeyPress = false
    init(_ keyCode: Keys) { self.keyCode = keyCode }
    var keyData: Keys { return keyCode }
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "keycode", "keydata", "keyvalue": return .some(n == "keyvalue" ? keyCode.rawValue : keyCode as Any)
        case "handled": return .some(handled)
        case "suppresskeypress": return .some(suppressKeyPress)
        case "control", "shift", "alt": return .some(false)
        default: return nil
        }
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        let on = (CS.plain(v) as? Bool) ?? false
        if n == "handled" { handled = on; return true }
        if n == "suppresskeypress" { suppressKeyPress = on; return true }
        return false
    }
}

class CSRadioButton: CSControl {
    var checked = false {
        didSet {
            if checked == oldValue { return }
            if checked { for c in parent?.controls.all ?? [] where c !== self { (c as? CSRadioButton)?.checked = false } }
            redraw()
            fire(changed)
        }
    }
}

class CSNumeric: CSControl {
    var minimum: Decimal = 0 { didSet { redraw() } }
    var maximum: Decimal = 100 { didSet { redraw() } }
    var increment: Decimal = 1
    var value: Decimal = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

class CSProgress: CSControl {
    var minimum = 0 { didSet { redraw() } }
    var maximum = 100 { didSet { redraw() } }
    var step = 10
    var style = ProgressBarStyle.blocks { didSet { redraw() } }
    var value = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
    func performStep() { value = Swift.min(maximum, value + step) }
}

class CSDatePicker: CSControl {
    var value = Date() { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

struct CSMessage {
    let text: String, title: String
}

enum MessageBoxButtons { case ok, okCancel, abortRetryIgnore, yesNoCancel, yesNo, retryCancel, cancelTryContinue }

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

struct CSFormView: View {
    @ObservedObject var form: CSForm
    let canClose: Bool
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) { ForEach(form.shown) { CSControlView(control: $0) } }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(form.backColor?.color ?? Color(.systemBackground))
            .navigationTitle(form.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { if canClose || CSScreen.isWaiting(form) { Button("Close") { CSScreen.close(form) } } } }
        }
        .onAppear { form.appear() }
    }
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

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

/// Keeps the items in the order they were added.
class Hashtable: CSMap {
    private var entries = [AnyHashable: DictionaryEntry]()
    fileprivate var order = [AnyHashable]()
    private let ignoreCase: Bool
    init(ignoreCase: Bool = false) { self.ignoreCase = ignoreCase }
    init(_ from: CSMap, ignoreCase: Bool = false) {
        self.ignoreCase = ignoreCase
        for k in from.csKeys { put(k, from.lookUp(k)) }
    }
    private func id(_ key: Any?) -> AnyHashable {
        guard let k = CS.plain(key) else { preconditionFailure("A key cannot be null.") }
        if let s = k as? String { return AnyHashable(ignoreCase ? s.lowercased() : s) }
        if let h = k as? AnyHashable { return h }
        return AnyHashable(ObjectIdentifier(k as AnyObject))
    }
    var count: Int { return order.count }
    var csCount: Int { return order.count }
    var csItems: [Any?] { return order.map { entries[$0]! } }
    var csKeys: [Any] { return order.map { entries[$0]!.key } }
    var csValues: [Any?] { return order.map { entries[$0]!.value } }
    subscript(_ key: Any?) -> Any? { get { return lookUp(key) } set { put(key, newValue) } }
    func lookUp(_ key: Any?) -> Any? { return entries[id(key)]?.value }
    func has(_ key: Any?) -> Bool { return entries[id(key)] != nil }
    func put(_ key: Any?, _ value: Any?) {
        let i = id(key)
        if entries[i] == nil { order.append(i) }
        entries[i] = DictionaryEntry(entries[i]?.key ?? CS.plain(key)!, value)
    }
    func addNew(_ key: Any?, _ value: Any?) throws {
        if has(key) { throw ArgumentException("Item has already been added. Key in dictionary: '" + CS.str(key) + "'  Key being added: '" + CS.str(key) + "'") }
        put(key, value)
    }
    func drop(_ key: Any?) {
        let i = id(key)
        if entries.removeValue(forKey: i) != nil { order.removeAll { $0 == i } }
    }
    func dropAll() { entries = [:]; order = [] }
    func hasValue(_ value: Any?) -> Bool { return csValues.contains { CS.same($0, value) } }
    func copy() -> Hashtable { return Hashtable(self, ignoreCase: ignoreCase) }
}

class ArrayList: CSList {
    var items: [Any?]
    init(_ from: CSItems? = nil) { items = from?.csItems ?? [] }
    var csItems: [Any?] { return items }
    var csCount: Int { return items.count }
    func item(_ i: Int) -> Any? { return items[i] }
    func setItem(_ i: Int, _ value: Any?) { items[i] = CS.plain(value) }
    func addItem(_ value: Any?) -> Int { items.append(CS.plain(value)); return items.count - 1 }
    func insertItem(_ i: Int, _ value: Any?) { items.insert(CS.plain(value), at: i) }
    func removeItem(_ i: Int) { items.remove(at: i) }
    func clearItems() { items = [] }
    func addRange(_ more: CSItems) { items += more.csItems }
    func remove(_ value: Any?) { let i = place(value); if i >= 0 { items.remove(at: i) } }
    func reverse() { items.reverse() }
    func sort() throws { try items.sort { try CS.orderOf($0, $1) < 0 } }
}

/// The Math class as a value, for code that calls its methods by name.
enum CSMath { }

/// Lets code see what an optional type holds: Int? -> Int.
protocol CSOptionalType { static var csWrapped: Any.Type { get } }
extension Optional: CSOptionalType { static var csWrapped: Any.Type { return Wrapped.self } }

/// Lets code make an array of a type it only knows while the app runs.
protocol CSArrayType {
    static var csElement: Any.Type { get }
    static func csMake(_ items: [Any?]) throws -> Any
}
extension Array: CSArrayType {
    static var csElement: Any.Type { return Element.self }
    static func csMake(_ items: [Any?]) throws -> Any {
        return try items.map { v -> Element in
            if let e = v as? Element { return e }
            if let e = Optional<Any>.none as? Element, CS.plain(v) == nil { return e }
            throw InvalidCastException("Cannot put \"" + CS.str(v) + "\" into a list of " + String(describing: Element.self) + ".")
        }
    }
}

/// IEnumerable: anything foreach can go through.
protocol CSItems { var csItems: [Any?] { get } }
extension Array: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Set: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Dictionary: CSItems { var csItems: [Any?] { return map { DictionaryEntry($0.key, $0.value) } } }
extension String: CSItems { var csItems: [Any?] { return unicodeScalars.map { $0 as Any? } } }

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

class OverflowException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Arithmetic operation resulted in an overflow." }
}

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

struct DictionaryEntry {
    let key: Any, value: Any?
    init(_ key: Any, _ value: Any?) { self.key = key; self.value = CS.plain(value) }
}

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

/// IDictionary. A Swift dictionary can be read this way; changing it would only change a copy, so that fails.
protocol CSMap: CSCollection {
    var csKeys: [Any] { get }
    var csValues: [Any?] { get }
    func lookUp(_ key: Any?) -> Any?
    func has(_ key: Any?) -> Bool
    func put(_ key: Any?, _ value: Any?) throws
    func addNew(_ key: Any?, _ value: Any?) throws
    func drop(_ key: Any?) throws
    func dropAll() throws
}
extension Dictionary: CSMap {
    var csKeys: [Any] { return keys.map { $0 as Any } }
    var csValues: [Any?] { return values.map { CS.plain($0) } }
    private func found(_ key: Any?) -> Value? { return (CS.plain(key) as? Key).flatMap { self[$0] } }
    func lookUp(_ key: Any?) -> Any? { return CS.plain(found(key)) }
    func has(_ key: Any?) -> Bool { return found(key) != nil }
    func put(_ key: Any?, _ value: Any?) throws { throw CS.copyChange() }
    func addNew(_ key: Any?, _ value: Any?) throws { throw CS.copyChange() }
    func drop(_ key: Any?) throws { throw CS.copyChange() }
    func dropAll() throws { throw CS.copyChange() }
}

/// ICollection: a collection that knows its size.
protocol CSCollection: CSItems { var csCount: Int { get } }
extension Array: CSCollection { var csCount: Int { return count } }
extension Set: CSCollection { var csCount: Int { return count } }
extension Dictionary: CSCollection { var csCount: Int { return count } }

/// A type whose static methods can be called by name.
protocol CSStatic {
    static func csCallStatic(_ name: String, _ args: [Any?]) throws -> Any??
    static func csGetStatic(_ name: String) -> Any??
}
extension CSStatic {
    static func csGetStatic(_ name: String) -> Any?? { return nil }
}

// ---- the registry ----

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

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

enum Keys: Int, CSEnum {
    case none = 0, back = 8, tab = 9, enter = 13, escape = 27, space = 32, left = 37, up = 38, right = 39, down = 40, delete = 46
    var description: String {
        switch self { case .none: return "None"; case .back: return "Back"; case .tab: return "Tab"; case .enter: return "Enter"; case .escape: return "Escape"; case .space: return "Space"; case .left: return "Left"; case .up: return "Up"; case .right: return "Right"; case .down: return "Down"; case .delete: return "Delete" }
    }
}

enum ProgressBarStyle { case blocks, continuous, marquee }

struct CSControlView: View {
    @ObservedObject var control: CSControl
    var body: some View {
        content
            .font(control.font?.font)
            .foregroundColor(control.foreColor?.color)
            .disabled(!control.enabled)
    }
    private func bind<C: CSControl, V>(_ c: C, _ path: ReferenceWritableKeyPath<C, V>) -> Binding<V> { return Binding(get: { c[keyPath: path] }, set: { c[keyPath: path] = $0 }) }

    @ViewBuilder private var content: some View {
        switch control {
        case let c as CSTextBox: CSTextBoxView(box: c)
        case let c as CSButton:
            Button { c.pressed() } label: { Text(c.text).frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent)
                .tint(c.backColor?.color)
        case let c as CSCheckBox: Toggle(c.text, isOn: bind(c, \.checked))
        case let c as CSRadioButton:
            Button { c.checked = true } label: { Label(c.text, systemImage: c.checked ? "largecircle.fill.circle" : "circle") }
        case let c as CSComboBox:
            Picker(c.name, selection: bind(c, \.selectedIndex)) {
                Text("").tag(-1)
                ForEach(0..<c.items.count, id: \.self) { i in Text(c.label(i)).tag(i) }
            }
            .pickerStyle(.menu)
        case let c as CSListBox: CSListBoxView(box: c)
        case let c as CSNumeric:
            Stepper(CS.str(c.value), onIncrement: { c.value = Swift.min(c.maximum, c.value + c.increment) }, onDecrement: { c.value = Swift.max(c.minimum, c.value - c.increment) })
        case let c as CSSlider:
            Slider(value: Binding(get: { Double(c.value) }, set: { c.value = Int($0.rounded()) }), in: Double(c.minimum)...Double(Swift.max(c.minimum + 1, c.maximum)))
        case let c as CSProgress where c.style == .marquee: ProgressView()
        case let c as CSProgress: ProgressView(value: Double(c.value - c.minimum), total: Double(Swift.max(1, c.maximum - c.minimum)))
        case let c as CSDatePicker: DatePicker(c.name, selection: bind(c, \.value), displayedComponents: .date).labelsHidden()
        case let c as CSPanel:
            VStack(alignment: .leading, spacing: 12) {
                if c.text != "" { Text(c.text).font(.headline) }
                ForEach(c.shown) { AnyView(CSControlView(control: $0)) }
            }
            .padding(c.backColor == nil ? 0 : 8)
            .background(c.backColor?.color ?? Color.clear)
        default:
            Text(control.text).background(control.backColor?.color ?? Color.clear).onTapGesture { control.tapped() }
        }
    }
}

/// IList. An array can be read this way; changing it would only change a copy, so that fails.
protocol CSList: CSCollection {
    func item(_ i: Int) -> Any?
    func setItem(_ i: Int, _ value: Any?) throws
    func addItem(_ value: Any?) throws -> Int
    func insertItem(_ i: Int, _ value: Any?) throws
    func removeItem(_ i: Int) throws
    func clearItems() throws
}
extension CSList {
    func place(_ value: Any?) -> Int { return csItems.firstIndex { CS.same($0, value) } ?? -1 }
}
extension Array: CSList {
    func item(_ i: Int) -> Any? { return CS.plain(self[i]) }
    func setItem(_ i: Int, _ value: Any?) throws { throw CS.copyChange() }
    func addItem(_ value: Any?) throws -> Int { throw CS.copyChange() }
    func insertItem(_ i: Int, _ value: Any?) throws { throw CS.copyChange() }
    func removeItem(_ i: Int) throws { throw CS.copyChange() }
    func clearItems() throws { throw CS.copyChange() }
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

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

struct StringSplitOptions: OptionSet {
    let rawValue: Int
    static let none: StringSplitOptions = []
    static let removeEmptyEntries = StringSplitOptions(rawValue: 1)
    static let trimEntries = StringSplitOptions(rawValue: 2)
}

struct CSTextBoxView: View {
    @ObservedObject var box: CSTextBox
    private var text: Binding<String> { return Binding(get: { box.text }, set: { if !box.readOnly { box.text = String($0.prefix(box.maxLength)) } }) }
    var body: some View {
        if box.multiline {
            TextEditor(text: text).frame(minHeight: 120).overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)))
        } else if box.password {
            SecureField(box.placeholder, text: text).textFieldStyle(.roundedBorder).onSubmit { box.pressEnter() }
        } else {
            TextField(box.placeholder, text: text).textFieldStyle(.roundedBorder).autocorrectionDisabled().onSubmit { box.pressEnter() }
        }
    }
}

struct CSListBoxView: View {
    @ObservedObject var box: CSListBox
    /// The row tapped last. Changing it draws the list again, so the highlight always follows the finger.
    @State private var touched = (row: -1, count: 0)
    var body: some View {
        let selected = touched.count >= 0 ? box.selectedIndex : -1
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<box.items.count, id: \.self) { i in
                Text(box.label(i))
                    .foregroundColor(selected == i ? Color.white : box.foreColor?.color ?? Color.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(selected == i ? Color.accentColor : Color.clear)
                    // The whole row, not only its letters.
                    .contentShape(Rectangle())
                    .onTapGesture { box.tappedRow(i); touched = (row: i, count: touched.count + 1) }
                    .accessibilityAddTraits(selected == i ? [.isButton, .isSelected] : .isButton)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)).allowsHitTesting(false))
    }
}

class CSSlider: CSProgress {
    override init() { super.init(); maximum = 10 }
}

class CSPanel: CSControl { }

enum MidpointRounding { case toEven, awayFromZero, toZero, toNegativeInfinity, toPositiveInfinity }

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}
