// Converted from 06-linq.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

class Person {
    var name: String? = nil
    var age: Int = 0
    var city: String? = nil
}

class Program {

    static func main() throws {
        let n: [Int] = [5, 3, 8, 1, 9, 2]
        let people: [Person] = [
            CS.with(Person(), { $0.name = "Ann"; $0.age = 30; $0.city = "Oslo" }),
            CS.with(Person(), { $0.name = "bob"; $0.age = 25; $0.city = "Rome" }),
            CS.with(Person(), { $0.name = "Cid"; $0.age = 30; $0.city = "Rome" })
        ]
        //= n.filter(
        print("\(CS.join(",", CS.filter(n, { x in x > 2 }))) \(CS.join(",", CS.select(n, { x in x * 2 })))")
        print("\(CS.join(",", CS.orderBy(n, { x in x }).items)) \(CS.join(",", Array(CS.orderBy(n, { x in x }, descending: true).items.prefix(Swift.max(0, 2))))) \(CS.join(",", Array(n.dropFirst(Swift.max(0, 4)))))")
        try print("\(n.reduce(0, +)) \(CS.max(n, { x in x })) \(CS.min(n, { x in x })) \(CS.format(CS.average(n, { x in x }), "F2")) \(n.count) \(n.filter({ x in x % 2 == 0 }).count)")
        try print("\(CS.first(n)) \(CS.last(n)) \(CS.first(n, { x in x > 5 })) \(n.first(where: { x in x > 50 }) ?? 0) \(CS.str(n.contains(where: { x in x == 8 }))) \(CS.str(n.allSatisfy({ x in x > 0 }))) \(CS.str(!n.isEmpty))")
        //= .thenBy(
        print(CS.join(" ", CS.select(CS.orderBy(people, { p in p.age }).thenBy({ p in p.name! }, descending: true).items, { p in p.name! })))
        print(CS.join(" ", CS.select(CS.orderBy(people, { p in p.name! }).items, { p in p.name! })))
        print(CS.str(people.first(where: { p in p.city == "Paris" }) == nil))
        let ann: Person? = people.first(where: { p in p.name == "Ann" })
        if ann != nil {
            print(String(ann!.age))
        }
        try print("\(CS.single(people.filter({ p in p.name == "bob" })).age) \(CS.sum(people, { p in p.age })) \(CS.max(people, { p in p.age })) \(CS.format(CS.average(people, { p in p.age }), "0.0"))")
        for g in (CS.orderBy(CS.groupBy(people, { p in p.city! }), { g in g.key }).items) {
            print("\(g.key) \(g.items.count) \(CS.join("/", CS.select(g.items, { p in p.name! })))")
        }
        let ages: [String: Int] = try CS.toDictionary(people, { p in p.name! }, { p in p.age })
        print("\(ages["Cid"]!) \(ages.count)")
        print("\(CS.join(",", CS.distinct([1, 2, 2, 3], { x in x }))) \(CS.join(",", [1, 2] + [3])) \(CS.join(",", CS.distinct([1, 2] + [2, 3], { x in x }))) \(CS.join(",", CS.except([1, 2], [2]))) \(CS.join(",", CS.intersect([1, 2], [2])))")
        try print("\(CS.join(",", Array(Array(1..<(1 + 5)).reversed()))) \(CS.join(",", Array(repeating: "x", count: 3))) \(CS.aggregate(n, { a, b in a * 2 + b })) \(n.reduce(100, { a, b in a - b }))")
        print("\(CS.join(",", Array(people.flatMap({ p in Array(p.name!.unicodeScalars) }).prefix(Swift.max(0, 4))))) \(CS.join(",", Array(n.prefix(while: { x in x != 1 })))) \(CS.join(",", Array(n.drop(while: { x in x != 1 }))))")
        print("\(CS.join(" ", CS.select(n, { x, i in "\(i):\(x)" }))) \(CS.join(",", zip([1, 2], ["a", "b"]).map({ a, b in "\(a)\(b)" }))) \(CS.str(n.contains(9))) \(n[2])")
        let query: [String] = CS.orderBy(people.filter({ p in p.age >= 30 }), { p in p.name! }, descending: true).items.map({ p in "\(p.name ?? "") \(p.city ?? "")" })
        for q in query {
            print(q)
        }
        let shapes: [(name: String, old: Bool)] = CS.filter(CS.select(people, { p in (name: p.name!, old: p.age > 26) }), { x in x.old })
        print("\(shapes.count) \(shapes[0].name)")
        do {
            try print(String(CS.first([Int]())))
        } catch let e as InvalidOperationException {
            print(e.message)
        }
        print("\(CS.str(Array([1, 2, 3]) == Array([1, 2, 3]))) \(CS.distinct(CS.select(people, { p in p.city! }), { x in x }).count) \(Array("hello".unicodeScalars).filter({ c in c == "l" }).count) \(CS.join("", CS.filter(Array("hello".unicodeScalars), { c in c != "l" })))")
        let mixed: [Any] = [1, "a", 2]
        print("\(CS.ofType(mixed, Int.self).reduce(0, +)) \(CS.orderBy(people, { p in p.age }, descending: true).items.first!.name ?? "") \(CS.chunk(n, 4).count)")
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

    static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

    /// Where, also with the place of each item: list.Where((x, i) => ...).
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element) throws -> Bool) rethrows -> [S.Element] { return try list.filter(f) }
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element, Int) throws -> Bool) rethrows -> [S.Element] { return try list.enumerated().filter { try f($0.element, $0.offset) }.map { $0.element } }

    static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
    static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

    static func orderBy<T, K: Comparable>(_ list: [T], _ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, key, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { try key($0) ? 1 : 0 }, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { CSTextKey(try key($0), how) }, descending)
    }

    static func max<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
        guard let x = try list.map(f).max(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }

    static func min<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
        guard let x = try list.map(f).min(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
        return x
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

    static func average<T>(_ list: [T], _ f: (T) throws -> Int) throws -> Double { return try CS.average(list, { Double(try f($0)) }) }
    static func average<T>(_ list: [T], _ f: (T) throws -> Double) throws -> Double {
        if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
        return try CS.sum(list, f) / Double(list.count)
    }
    static func average<T>(_ list: [T], _ f: (T) throws -> Decimal) throws -> Decimal {
        if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
        return try CS.sum(list, f) / Decimal(list.count)
    }

    static func first<T>(_ list: [T]) throws -> T {
        guard let x = list.first else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }
    static func first<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
        guard let x = try list.first(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
        return x
    }

    static func last<T>(_ list: [T]) throws -> T {
        guard let x = list.last else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }
    static func last<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
        guard let x = try list.last(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
        return x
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

    static func single<T>(_ list: [T]) throws -> T {
        if list.count != 1 { throw InvalidOperationException(list.isEmpty ? "Sequence contains no elements" : "Sequence contains more than one element") }
        return list[0]
    }

    static func sum<T, N: Numeric>(_ list: [T], _ f: (T) throws -> N) rethrows -> N { return try list.reduce(0) { $0 + (try f($1)) } }

    static func groupBy<T, K: Hashable>(_ list: [T], _ key: (T) throws -> K) rethrows -> [CSGroup<K, T>] { return try CS.groupBy(list, key, { $0 }) }
    static func groupBy<T, K: Hashable, V>(_ list: [T], _ key: (T) throws -> K, _ value: (T) throws -> V) rethrows -> [CSGroup<K, V>] {
        var (groups, places) = ([CSGroup<K, V>](), [K: Int]())
        for item in list {
            let k = try key(item)
            if places[k] == nil { places[k] = groups.count; groups.append(CSGroup(key: k, items: [])) }
            groups[places[k]!].items.append(try value(item))
        }
        return groups
    }

    static func toDictionary<T, K: Hashable, V>(_ list: [T], _ key: (T) throws -> K, _ value: (T) throws -> V) throws -> [K: V] {
        var all = [K: V]()
        for item in list { try CS.add(&all, try key(item), try value(item)) }
        return all
    }

    static func distinct<T, K: Hashable>(_ list: [T], _ key: (T) throws -> K) rethrows -> [T] {
        var seen = Set<K>()
        return try list.filter { seen.insert(try key($0)).inserted }
    }

    static func except<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
        let other = Set(b)
        return CS.distinct(a, { $0 }).filter { !other.contains($0) }
    }

    static func intersect<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
        let other = Set(b)
        return CS.distinct(a, { $0 }).filter { other.contains($0) }
    }

    static func aggregate<T>(_ list: [T], _ f: (T, T) throws -> T) throws -> T { return try list.dropFirst().reduce(try CS.first(list), f) }

    static func ofType<T, R>(_ list: [T], _ type: R.Type) -> [R] { return list.compactMap { $0 as? R } }

    static func chunk<T>(_ list: [T], _ size: Int) -> [[T]] { return stride(from: 0, to: list.count, by: size).map { Array(list[$0..<Swift.min($0 + size, list.count)]) } }

    /// The order C# uses: text by the rules of the language, other things by size.
    static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
        if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
        return a < b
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

    static func add<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) throws {
        if dictionary[key] != nil { throw ArgumentException("An item with the same key has already been added. Key: " + CS.str(key)) }
        dictionary[key] = value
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

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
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

struct CSGroup<K, T> {
    let key: K
    var items: [T]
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
