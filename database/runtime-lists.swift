// Lists, dictionaries, LINQ and regular expressions. See runtime-core.swift for how this file works.

//# sort
static func sort<T: Comparable>(_ list: inout [T]) { list.sort() }
static func sort(_ list: inout [String]) { list.sort { CS.compare($0, $1, .currentCulture) < 0 } }
static func sort<T>(_ list: inout [T], by compare: (T, T) throws -> Int) rethrows { try list.sort { try compare($0, $1) < 0 } }

//# removeAll
@discardableResult static func removeAll<T>(_ list: inout [T], where test: (T) throws -> Bool) rethrows -> Int {
    let before = list.count
    try list.removeAll(where: test)
    return before - list.count
}

//# removeWhere
@discardableResult static func removeWhere<T>(_ set: inout Set<T>, _ test: (T) throws -> Bool) rethrows -> Int {
    let before = set.count
    set = try set.filter { try !test($0) }
    return before - set.count
}

//# add
static func add<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) throws {
    if dictionary[key] != nil { throw ArgumentException("An item with the same key has already been added. Key: " + CS.str(key)) }
    dictionary[key] = value
}

//# tryAdd
@discardableResult static func tryAdd<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) -> Bool {
    if dictionary[key] != nil { return false }
    dictionary[key] = value
    return true
}

//# tryGet
static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V) -> Bool {
    guard let v = dictionary[key] else { return false }
    value = v
    return true
}
static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V?) -> Bool {
    value = dictionary[key]
    return value != nil
}

//# tryTake
static func tryTake<T>(_ list: inout [T], _ item: inout T, first: Bool) -> Bool {
    if list.isEmpty { return false }
    item = first ? list.removeFirst() : list.removeLast()
    return true
}
static func tryTake<T>(_ list: inout [T], _ item: inout T?, first: Bool) -> Bool {
    item = list.isEmpty ? nil : first ? list.removeFirst() : list.removeLast()
    return item != nil
}

//# less
/// The order C# uses: text by the rules of the language, other things by size.
static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
    if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
    return a < b
}

//# orderBy
static func orderBy<T, K: Comparable>(_ list: [T], _ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> {
    return try CSOrdered(list.map { ($0, [Int]()) }, key, descending)
}
static func orderBy<T>(_ list: [T], _ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> {
    return try CSOrdered(list.map { ($0, [Int]()) }, { try key($0) ? 1 : 0 }, descending)
}
static func orderBy<T>(_ list: [T], _ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> {
    return try CSOrdered(list.map { ($0, [Int]()) }, { CSTextKey(try key($0), how) }, descending)
}

//# groupBy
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

//# select
static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

//# filter
/// Where, also with the place of each item: list.Where((x, i) => ...).
static func filter<S: Sequence>(_ list: S, _ f: (S.Element) throws -> Bool) rethrows -> [S.Element] { return try list.filter(f) }
static func filter<S: Sequence>(_ list: S, _ f: (S.Element, Int) throws -> Bool) rethrows -> [S.Element] { return try list.enumerated().filter { try f($0.element, $0.offset) }.map { $0.element } }

//# toDictionary
static func toDictionary<T, K: Hashable, V>(_ list: [T], _ key: (T) throws -> K, _ value: (T) throws -> V) throws -> [K: V] {
    var all = [K: V]()
    for item in list { try CS.add(&all, try key(item), try value(item)) }
    return all
}

//# first
static func first<T>(_ list: [T]) throws -> T {
    guard let x = list.first else { throw InvalidOperationException("Sequence contains no elements") }
    return x
}
static func first<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
    guard let x = try list.first(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
    return x
}

//# last
static func last<T>(_ list: [T]) throws -> T {
    guard let x = list.last else { throw InvalidOperationException("Sequence contains no elements") }
    return x
}
static func last<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
    guard let x = try list.last(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
    return x
}

//# single
static func single<T>(_ list: [T]) throws -> T {
    if list.count != 1 { throw InvalidOperationException(list.isEmpty ? "Sequence contains no elements" : "Sequence contains more than one element") }
    return list[0]
}

//# singleOrNil
static func singleOrNil<T>(_ list: [T]) throws -> T? { return list.isEmpty ? nil : try CS.single(list) }

//# itemOrNil
static func itemOrNil<T>(_ list: [T], _ i: Int) -> T? { return list.indices.contains(i) ? list[i] : nil }

//# sum
static func sum<T, N: Numeric>(_ list: [T], _ f: (T) throws -> N) rethrows -> N { return try list.reduce(0) { $0 + (try f($1)) } }

//# average
static func average<T>(_ list: [T], _ f: (T) throws -> Int) throws -> Double { return try CS.average(list, { Double(try f($0)) }) }
static func average<T>(_ list: [T], _ f: (T) throws -> Double) throws -> Double {
    if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
    return try CS.sum(list, f) / Double(list.count)
}
static func average<T>(_ list: [T], _ f: (T) throws -> Decimal) throws -> Decimal {
    if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
    return try CS.sum(list, f) / Decimal(list.count)
}

//# min
static func min<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
    guard let x = try list.map(f).min(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
    return x
}

//# max
static func max<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
    guard let x = try list.map(f).max(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
    return x
}

//# aggregate
static func aggregate<T>(_ list: [T], _ f: (T, T) throws -> T) throws -> T { return try list.dropFirst().reduce(try CS.first(list), f) }

//# distinct
static func distinct<T, K: Hashable>(_ list: [T], _ key: (T) throws -> K) rethrows -> [T] {
    var seen = Set<K>()
    return try list.filter { seen.insert(try key($0)).inserted }
}

//# intersect
static func intersect<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
    let other = Set(b)
    return CS.distinct(a, { $0 }).filter { other.contains($0) }
}

//# except
static func except<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
    let other = Set(b)
    return CS.distinct(a, { $0 }).filter { !other.contains($0) }
}

//# chunk
static func chunk<T>(_ list: [T], _ size: Int) -> [[T]] { return stride(from: 0, to: list.count, by: size).map { Array(list[$0..<Swift.min($0 + size, list.count)]) } }

//# joinLists
static func joinLists<A, B, K: Hashable, R>(_ a: [A], _ b: [B], _ keyA: (A) throws -> K, _ keyB: (B) throws -> K, _ result: (A, B) throws -> R) rethrows -> [R] {
    let groups = try Dictionary(grouping: b, by: keyB)
    return try a.flatMap { x in try (groups[try keyA(x)] ?? []).map { try result(x, $0) } }
}

//# ofType
static func ofType<T, R>(_ list: [T], _ type: R.Type) -> [R] { return list.compactMap { $0 as? R } }

//# cast
static func cast<T, R>(_ list: [T], to type: R.Type) -> [R] { return list.map { $0 as! R } }

//# ifEmpty
static func ifEmpty<T>(_ list: [T], _ item: T) -> [T] { return list.isEmpty ? [item] : list }

//## CSTextKey
/// Text to sort by, with its own rules.
struct CSTextKey: Comparable {
    let text: String, how: StringComparison
    init(_ text: String, _ how: StringComparison) { self.text = text; self.how = how }
    static func == (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) == 0 }
    static func < (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) < 0 }
}

//## CSOrdered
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

//## CSGroup
struct CSGroup<K, T> {
    let key: K
    var items: [T]
}

//## CSRegex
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

//## CSCapture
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

//## CSMatch
class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) {
        groups = CSGroups(result, text, count, aliases)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
    }
}

//## CSGroups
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

//## RegexOptions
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
