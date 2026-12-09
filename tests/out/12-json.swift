// Converted from 12-json.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

class Address: Codable {
    var city: String? = nil
    var number: Int? = nil
    init() {}

    enum CodingKeys: String, CodingKey {
        case city = "City"
        case number = "Number"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        self.city = try values.decodeIfPresent(String.self, forKey: .city)
        self.number = try values.decodeIfPresent(Int.self, forKey: .number)
    }

    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(self.city, forKey: .city)
        try values.encode(self.number, forKey: .number)
    }
}

enum Level: Int, CSEnum {
    case low = 0
    case high = 1

    var description: String {
        switch self {
        case .low: return "Low"
        case .high: return "High"
        }
    }
}

class Person: Codable {
    var age: Int = 0
    var home: Address? = nil
    var name: String? = nil
    var tags: [String] = [String]()
    var z: Level = .low
    var secret: String = "s"
    init() {}

    enum CodingKeys: String, CodingKey {
        case age = "Age"
        case home = "Home"
        case name = "Name"
        case tags = "tag_list"
        case z = "Z"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        if let value = try values.decodeIfPresent(Int.self, forKey: .age) { self.age = value }
        self.home = try values.decodeIfPresent(Address.self, forKey: .home)
        self.name = try values.decodeIfPresent(String.self, forKey: .name)
        if let value = try values.decodeIfPresent([String].self, forKey: .tags) { self.tags = value }
        if let value = try values.decodeIfPresent(Level.self, forKey: .z) { self.z = value }
    }

    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(self.age, forKey: .age)
        try values.encode(self.home, forKey: .home)
        try values.encode(self.name, forKey: .name)
        try values.encode(self.tags, forKey: .tags)
        try values.encode(self.z, forKey: .z)
    }
}

class Program {

    static func main() throws {
        let p = CS.with(Person(), { $0.name = "Ann \"A\""; $0.age = 30; $0.home = CS.with(Address(), { $0.city = "Oslo" }); $0.z = Level.high })
        p.tags.append("x")
        //! alphabetical order
        let json: String = try CS.toJson(p.home!, nil)
        print(json)
        let whole: String = try CS.toJson(p, nil)
        //= Person.self
        let back: Person = try CS.fromJson(whole, Person.self, nil)
        print("\(back.name ?? "") \(back.age) \(back.home!.city ?? "") \(CS.str(back.home!.number == nil)) \(back.tags[0]) \(CS.str(back.z)) \(back.secret)")
        let list: [Int] = try CS.fromJson("[1, 2, 3]", [Int].self, nil)
        try print("\(list.count) \(CS.toJson(([1.5, 2.0] as [Double]), nil))\(CS.toJson("a/b", nil))\(CS.toJson((["k": 1] as [String: Int]), nil))")
        let options = CS.with(JsonSerializerOptions(), { $0.propertyNameCaseInsensitive = true })
        try print(CS.fromJson("{\"city\": \"Rome\", \"number\": 5, \"more\": true}", Address.self, options).city ?? "")
        try print(CS.toJson(CSJson.object([("a", 1), ("b", "two"), ("c", [1, 2])]), nil))
        do {
            let doc: CSJson = try CSJson.parse("{\"items\": [{\"id\": 1, \"n\": \"a\"}, {\"id\": 2, \"n\": null}], \"ok\": true, \"x\": 1.5}")
            let root: CSJson = doc
            for i in try root.getProperty("items").enumerateArray() {
                try print("\(i.getProperty("id").getInt()):\(i.getProperty("n").getString() ?? "null") ", terminator: "")
            }
            var unused: CSJson = CSJson.null
            try print("\(CS.str(root.getProperty("ok").getBoolean())) \(CS.str(root.getProperty("x").getDouble())) \(root.getProperty("items").enumerateArray().count) \(CS.str(root.tryGetProperty("none", &unused)))")
            if let x = root.property("x") {
                print(CS.str(x.valueKind))
            }
        }
        do {
            _ = try CS.fromJson("{oops", Person.self, nil)
        } catch is JsonException {
            print("bad json")
        }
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

    static func toJson<T: Encodable>(_ value: T, _ options: JsonSerializerOptions?) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = options?.writeIndented == true ? [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes] : [.sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .custom { d, e in var c = e.singleValueContainer(); try c.encode(CS.format(d, "s")) }
        if options?.camelCase == true { encoder.keyEncodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: false) } }
        do { return String(decoding: try encoder.encode(value), as: UTF8.self) } catch { throw JsonException("The object could not be written as JSON: \(error)") }
    }

    static func fromJson<T: Decodable>(_ text: String, _ type: T.Type, _ options: JsonSerializerOptions?) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { d in try CS.parseDate(try d.singleValueContainer().decode(String.self)) }
        // The keys in the Swift type have the C# names, which usually start with a capital.
        if options?.camelCase == true || options?.propertyNameCaseInsensitive == true { decoder.keyDecodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: true) } }
        do { return try decoder.decode(type, from: Data(text.utf8)) } catch { throw JsonException("The JSON value could not be converted to \(type): \(error)") }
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

    static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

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

class JsonSerializerOptions {
    var writeIndented = false
    var propertyNameCaseInsensitive = false
    var camelCase = false
}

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

class JsonException: Exception, @unchecked Sendable { }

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

struct CSJsonKey: CodingKey {
    let stringValue: String
    let intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue; intValue = nil }
    init?(intValue: Int) { stringValue = String(intValue); self.intValue = intValue }
    init(_ name: String, upper: Bool) { stringValue = (upper ? name.prefix(1).uppercased() : name.prefix(1).lowercased()) + name.dropFirst(); intValue = nil }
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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

class KeyNotFoundException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The given key was not present in the dictionary." }
}

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

struct CSJsonProperty {
    let name: String, value: CSJson
}
