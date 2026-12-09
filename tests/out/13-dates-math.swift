// Converted from 13-dates-math.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

enum Season: Int, CSEnum {
    case spring = 0
    case summer = 1

    var description: String {
        switch self {
        case .spring: return "Spring"
        case .summer: return "Summer"
        }
    }
}

class Program {

    static func main() throws {
        //= CS.date(2024, 2, 28, 13, 5, 9)
        let d = CS.date(2024, 2, 28, 13, 5, 9)
        print("\(Calendar.current.component(.year, from: d)) \(Calendar.current.component(.month, from: d)) \(Calendar.current.component(.day, from: d)) \(Calendar.current.component(.hour, from: d)) \(Calendar.current.component(.minute, from: d)) \(Calendar.current.component(.second, from: d)) \(CS.str(DayOfWeek(rawValue: Calendar.current.component(.weekday, from: d) - 1)!)) \(Calendar.current.ordinality(of: .day, in: .year, for: d) ?? 1)")
        print("\(CS.format(d, "yyyy-MM-dd HH:mm:ss")) \(CS.format(d, "d MMM yy h:mm tt")) \(CS.format(d, "dddd, MMMM d")) \(CS.format(CS.addDays(d, 2.0), "MM/dd")) \(Calendar.current.component(.month, from: Calendar.current.date(byAdding: .month, value: 1, to: d)!)) \(Calendar.current.component(.day, from: d.addingTimeInterval(12.0 * 3600)))")
        print(CS.str(d))
        print("\(CS.format(d, "d")) \(CS.format(d, "s")) \(Calendar.current.component(.hour, from: Calendar.current.startOfDay(for: d)))")
        let t: TimeSpan = CS.difference(CS.date(2024, 3, 1), CS.date(2024, 2, 28))
        print("\(t.days) \(CS.str(t.totalSeconds / 3600)) \(CS.str(t)) \(CS.str(d > CS.date(2024, 1, 1))) \(CS.str(CS.difference(d, Calendar.current.startOfDay(for: d))))")
        let span: TimeSpan = TimeSpan(90.5 * 60)
        print("\(CS.str(span)) \(span.hours) \(span.minutes) \(span.seconds) \(CS.str(span.totalSeconds)) \(CS.str(CS.addTimes([span, TimeSpan(Double(1 * 3600 + 0 * 60 + 0))]).totalSeconds / 60)) \(CS.format(span, "hh\\:mm"))")
        var bad: Date = Date.distantPast
        try print("\(Calendar.current.component(.day, from: CS.parseDate("2024-12-31"))) \(CS.str(CS.tryParse("nope", &bad))) \(Calendar.current.component(.month, from: CS.parseDate("05.06.2024", "dd.MM.yyyy"))) \(CS.str(CS.daysInMonth(2024, 2) == 29)) \(CS.daysInMonth(2023, 2))")
        print(CS.str((CS.difference(Date(), Date()).totalSeconds / 86400) < 1.0))
        print("\(Swift.abs(-5)) \(Swift.max(2, 7)) \(CS.str(Swift.min(2.5, 1.0))) \(CS.str(pow(2.0, 10.0))) \(CS.str(81.0.squareRoot())) \(CS.str((-1.5).rounded(.down))) \(CS.str(1.2.rounded(.up))) \(CS.str((-1.7).rounded(.towardZero))) \(CS.order(-3, 0)) \(Swift.min(Swift.max(15, 0), 10))")
        print("\(CS.str(2.5.rounded(.toNearestOrEven))) \(CS.str(3.5.rounded(.toNearestOrEven))) \(CS.str(CS.round(2.345, 2))) \(CS.str(CS.round(2.5, 0, MidpointRounding.awayFromZero))) \(CS.str(CS.round(Decimal(string: "1.255")!, 2))) \(CS.format(Double.pi, "F4")) \(CS.str(sin(0.0))) \(CS.str(log10(1000.0))) \(CS.str(CS.floor(Decimal(string: "2.7")!)))")
        //! The same seed gives other numbers
        let r = CSRandom(1)
        let x: Int = r.next(1, 7)
        print(CS.str(x >= 1 && x < 7 && r.nextDouble() < 1.0 && r.next(0, 5) < 5))
        let g: UUID = UUID()
        try print("\(CS.length(g.uuidString.lowercased())) \(CS.length(CS.guid(g, "N"))) \(CS.str(g == UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)))) \(CS.str(CS.parseGuid(g.uuidString.lowercased()) == g))")
        let w: Stopwatch = Stopwatch.startNew()
        w.stop()
        print(CS.str(Int(w.elapsed.totalMilliseconds) < 1000))
        var s: Season = .spring
        try print("\(CS.str(CS.parseEnum("Summer", Season.self))) \(CS.str(CS.tryParseEnum("x", &s))) \(CS.str(s)) \(Season.allCases.map({ x in x.description }).joined(separator: ",")) \(Array(Season.allCases).count)")
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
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

    static func addDays(_ d: Date, _ days: Double) -> Date {
        let whole = days.rounded(.towardZero)
        return Calendar.current.date(byAdding: .day, value: Int(whole), to: d)!.addingTimeInterval((days - whole) * 86400)
    }

    static func difference(_ a: Date, _ b: Date) -> TimeSpan {
        // C# does not count the hour that summer time skips.
        let (za, zb) = (TimeZone.current.secondsFromGMT(for: a), TimeZone.current.secondsFromGMT(for: b))
        return TimeSpan(a.timeIntervalSince(b) + Double(za - zb))
    }

    static func addTimes(_ times: [TimeSpan]) -> TimeSpan { return TimeSpan(times.reduce(0) { $0 + $1.totalSeconds }) }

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

    static func daysInMonth(_ year: Int, _ month: Int) -> Int { return Calendar.current.range(of: .day, in: .month, for: CS.date(year, month, 1))!.count }

    static func order<T: Comparable>(_ a: T, _ b: T) -> Int { return a < b ? -1 : a == b ? 0 : 1 }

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

    static func floor(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, .down) }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func guid(_ u: UUID, _ format: String) -> String {
        let t = u.uuidString.lowercased()
        switch format.lowercased() {
        case "n": return t.replacingOccurrences(of: "-", with: "")
        case "b": return "{" + t + "}"
        case "p": return "(" + t + ")"
        default: return t
        }
    }

    static func parseGuid(_ text: String) throws -> UUID {
        var t = text.trimmingCharacters(in: CharacterSet(charactersIn: " {}()"))
        if t.count == 32 {
            let c = Array(t)
            t = [c[0..<8], c[8..<12], c[12..<16], c[16..<20], c[20..<32]].map { String($0) }.joined(separator: "-")
        }
        guard let u = UUID(uuidString: t) else { throw FormatException("Unrecognized Guid format.") }
        return u
    }

    static func parseEnum<T: CSEnum>(_ text: String, _ type: T.Type, ignoreCase: Bool = false) throws -> T {
        let name = text.trimmingCharacters(in: .whitespaces)
        if let n = Int(name), let value = T(rawValue: n) { return value }
        for value in T.allCases where value.description == name || ignoreCase && value.description.lowercased() == name.lowercased() { return value }
        throw ArgumentException("Requested value '" + name + "' was not found.")
    }

    static func tryParseEnum<T: CSEnum>(_ text: String?, _ value: inout T, ignoreCase: Bool = false) -> Bool {
        guard let t = text, let v = try? CS.parseEnum(t, T.self, ignoreCase: ignoreCase) else { return false }
        value = v
        return true
    }
    static func tryParseEnum<T: CSEnum>(_ text: String?, _ value: inout T?, ignoreCase: Bool = false) -> Bool {
        value = nil
        guard let t = text, let v = try? CS.parseEnum(t, T.self, ignoreCase: ignoreCase) else { return false }
        value = v
        return true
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

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
    }

    static func parseDecimal(_ text: String) throws -> Decimal {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseBool(_ text: String) throws -> Bool {
        switch text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "true": return true
        case "false": return false
        default: throw FormatException("String '" + text + "' was not recognized as a valid Boolean.")
        }
    }

    static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var (from, to) = (d, Decimal())
        NSDecimalRound(&to, &from, digits, mode)
        return to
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

enum DayOfWeek: Int, CSEnum {
    case sunday, monday, tuesday, wednesday, thursday, friday, saturday
    var description: String { return ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][rawValue] }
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

enum MidpointRounding { case toEven, awayFromZero, toZero, toNegativeInfinity, toPositiveInfinity }

/// Random numbers; the same seed always gives the same row of numbers.
class CSRandom {
    private var state: UInt64
    init() { state = UInt64.random(in: 1...UInt64.max) }
    init(_ seed: Int) { state = UInt64(bitPattern: Int64(seed)) &* 0x9E3779B97F4A7C15 | 1 }
    private func step() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    func next(_ from: Int, _ to: Int) -> Int { return to <= from ? from : from + Int(step() % UInt64(to - from)) }
    func nextDouble() -> Double { return Double(step() >> 11) / 9007199254740992 }
}

class Stopwatch {
    private var saved = 0.0
    private var since: Double?
    private var now: Double { return ProcessInfo.processInfo.systemUptime }
    var isRunning: Bool { return since != nil }
    var elapsed: TimeSpan { return TimeSpan(saved + (since.map { now - $0 } ?? 0)) }
    func start() { if since == nil { since = now } }
    func stop() { saved = elapsed.totalSeconds; since = nil }
    func reset() { saved = 0; since = nil }
    func restart() { saved = 0; since = now }
    static func startNew() -> Stopwatch { let s = Stopwatch(); s.start(); return s }
}

// ---- files ----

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

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}
