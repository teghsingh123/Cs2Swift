// Converted from 01-types.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: Program.main()

import Foundation

enum Color_: Int, CSEnum {
    case red = 0
    case green = 5
    case blue = 6

    var description: String {
        switch self {
        case .red: return "Red"
        case .green: return "Green"
        case .blue: return "Blue"
        }
    }
}

struct Rights: OptionSet, Hashable, CSFlags {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    static let none: Rights = []
    static let read = Rights(rawValue: 1)
    static let write = Rights(rawValue: 2)
    static let all = Rights(rawValue: 3)

    static let names: [(String, Int)] = [("None", 0), ("Read", 1), ("Write", 2), ("All", 3)]
}

struct Vector {
    var x: Double = 0
    var y: Double = 0

    init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    func length() -> Double {
        return (self.x * self.x + self.y * self.y).squareRoot()
    }

    mutating func scale(_ by: Double) {
        self.x *= by
        self.y *= by
    }

    static func + (a: Vector, b: Vector) -> Vector {
        return Vector(a.x + b.x, a.y + b.y)
    }
    init() {}
}

class Program {
    private static let limit: Int = 10
    private static var counter: Int = 0
    private static var title: String = "types"

    static func main() {
        //= let a = 7
        let a = 7
        let big: Int = 5000000000
        //= Double(a / 2)
        let d: Double = Double(a / 2)
        let e: Double = Double(a) / 2.0
        //= let f: Float = 1.5
        let f: Float = 1.5
        let price: Decimal = Decimal(string: "19.99")!
        let yes = true
        //= let letter: Unicode.Scalar = "x"
        let letter: Unicode.Scalar = "x"
        let small: UInt8 = 200
        let u: UInt32 = 4000000000
        print("\(a) \(big) \(CS.str(d)) \(CS.str(e)) \(CS.str(f)) \(CS.str(price)) \(CS.str(yes)) \(letter) \(small) \(u)")
        //= let cast: Int = 9
        let cast: Int = 9
        let fromChar: Int = Int(letter.value) + 1
        let next: Unicode.Scalar = CS.char(Int(letter.value) + 1)
        print("\(cast) \(fromChar) \(next) \(Int(letter.value))")
        print("\(7 % 3) \(-7 % 3) \(-7 / 2) \(CS.str(7.5.truncatingRemainder(dividingBy: 2.0))) \(CS.int32(1 << 4)) \(255 & 15) \(1 | 6) \(5 ^ 1) \(~5)")
        print("\(CS.str(1.0)) \(CS.str(0.1 + 0.2)) \(CS.str(1E+20)) \(CS.str(1.0 / 3.0)) \(CS.str(Double.nan)) \(CS.str(100.0)) \(CS.str(1E-07)) \(CS.str(123456789.125))")
        print("\(CS.str(price * 2)) \(CS.str(price / 4)) \(CS.str(price > 10))")
        //= var maybe: Int? = nil
        var maybe: Int? = nil
        print("\(CS.str(maybe != nil)) \(maybe ?? -1)")
        maybe = 4
        print(String(maybe! + 1))
        let sum: Int? = CS.lift(maybe, 1, { a, b in a + b })
        print(CS.str(sum))
        var text: String? = nil
        print("[\(text ?? "")] \(CS.str(text == nil)) \(text ?? "none") \(text.map({ v in CS.length(v) }) ?? 0)")
        text = "full"
        print(String(CS.length(text!)))
        let c: Color_ = Color_.green
        print("\(CS.str(c)) \(c.rawValue) \(CS.str(Color_.blue)) \(CS.str(c == Color_.green))")
        //= .union(
        let r: Rights = Rights.read.union(Rights.write)
        print("\(CS.str(r)) \(CS.str(CS.hasFlag(r, Rights.write))) \(CS.str(r.intersection(Rights.read)))")
        let v = Vector(3.0, 4.0)
        var w: Vector = v
        w.scale(2.0)
        print("\(CS.str(v.length())) \(CS.str(w.length())) \(CS.str((v + w).x))")
        //= name: "Ann", age: 30
        let pair: (name: String, age: Int) = (name: "Ann", age: 30)
        print("\(pair.name) \(pair.age)")
        let (first, second) = (1, "two")
        print("\(first)\(second)")
        Program.counter += 1
        Program.counter += Program.limit
        let before: Int = CS.postIncrement(&Program.counter)
        print("\(Program.title) \(Program.counter) \(before) \(CS.preIncrement(&Program.counter))")
        //= [Int] = [3, 1, 2]
        let numbers: [Int] = [3, 1, 2]
        //= CSGrid
        var grid: CSGrid<Int> = CSGrid<Int>(2, 3, 0)
        grid[1, 2] = 9
        let jagged: [[Int]] = [[1], [2, 3]]
        print("\(numbers.count) \(numbers[0]) \(grid[1, 2]) \(CS.length(grid, 1)) \(jagged[1][1])")
        let o: Any = 5
        print(o is Int ? "int" : "other")
        if let n = o as? Int, n > 3 {
            print("n \(n)")
        }
        print("\(Int(Int32.max)) \(UInt8.max) \(4)")
        let same: String = "a\(1)b\(CS.str(2.5))\(CS.str(true))"
        print(same)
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

    static func char(_ code: Int) -> Unicode.Scalar { return Unicode.Scalar(UInt32(truncatingIfNeeded: code)) ?? "\u{FFFD}" }

    /// Keeps the lowest 32 bits, like (int) in C#.
    static func int32(_ n: Int) -> Int { return Int(Int32(truncatingIfNeeded: n)) }

    /// Calculating with values that can be nil: the result is nil when one of them is.
    static func lift<A, B, R>(_ a: A?, _ b: B?, _ f: (A, B) throws -> R) rethrows -> R? {
        guard let x = a, let y = b else { return nil }
        return try f(x, y)
    }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func hasFlag<T: RawRepresentable>(_ value: T, _ flag: T) -> Bool where T.RawValue == Int { return value.rawValue & flag.rawValue == flag.rawValue }

    static func postIncrement<T: Numeric>(_ n: inout T) -> T { let old = n; n += 1; return old }

    static func preIncrement<T: Numeric>(_ n: inout T) -> T { n += 1; return n }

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

protocol CSFlags: CustomStringConvertible, Codable, CSEnumValue {
    var rawValue: Int { get }
    init(rawValue: Int)
    static var names: [(String, Int)] { get }
}
extension CSFlags {
    /// From names joined with commas, or a number.
    static func csParse(_ v: Any) throws -> Any {
        if let n = CS.plain(v) as? Int { return Self(rawValue: n) }
        var total = 0
        for part in CS.str(v).split(separator: ",") {
            let p = part.trimmingCharacters(in: .whitespaces).lowercased()
            guard let hit = names.first(where: { $0.0.lowercased() == p }) else { throw ArgumentException("Requested value '" + p + "' was not found.") }
            total |= hit.1
        }
        return Self(rawValue: total)
    }
    var csNumber: Int { return rawValue }
    var description: String {
        if let exact = Self.names.first(where: { $0.1 == rawValue }) { return exact.0 }
        var (left, parts) = (rawValue, [String]())
        for (name, bits) in Self.names.sorted(by: { $0.1 > $1.1 }) where bits != 0 && left & bits == bits {
            parts.insert(name, at: 0)
            left &= ~bits
        }
        return left == 0 && !parts.isEmpty ? parts.joined(separator: ", ") : String(rawValue)
    }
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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}
