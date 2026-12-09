// Older parts of .NET: collections without a type, text and numbers of any type.
// See runtime-core.swift for how this file works.

// ---- collections without a type ----

//## CSItems
/// IEnumerable: anything foreach can go through.
protocol CSItems { var csItems: [Any?] { get } }
extension Array: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Set: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Dictionary: CSItems { var csItems: [Any?] { return map { DictionaryEntry($0.key, $0.value) } } }
extension String: CSItems { var csItems: [Any?] { return unicodeScalars.map { $0 as Any? } } }

//## CSCollection
/// ICollection: a collection that knows its size.
protocol CSCollection: CSItems { var csCount: Int { get } }
extension Array: CSCollection { var csCount: Int { return count } }
extension Set: CSCollection { var csCount: Int { return count } }
extension Dictionary: CSCollection { var csCount: Int { return count } }

//# copyChange
static func copyChange() -> Exception { return NotSupportedException("This collection is a copy in Swift, so changing it here would be lost. Use an ArrayList or a Hashtable.") }

//## CSList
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

//## ArrayList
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

//## DictionaryEntry
struct DictionaryEntry {
    let key: Any, value: Any?
    init(_ key: Any, _ value: Any?) { self.key = key; self.value = CS.plain(value) }
}

//## CSMap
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

//## Hashtable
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

//## OrderedDictionary
class OrderedDictionary: Hashtable {
    func at(_ i: Int) -> Any? { return csValues[i] }
    func setAt(_ i: Int, _ value: Any?) { put(csKeys[i], value) }
    func insert(_ i: Int, _ key: Any?, _ value: Any?) throws { try addNew(key, value); order.insert(order.removeLast(), at: i) }
    func removeAt(_ i: Int) { drop(csKeys[i]) }
}

//## CSIterator
/// IEnumerator: goes through items by hand.
class CSIterator {
    private let items: [Any?]
    private var at = -1
    init(_ from: CSItems) { items = from.csItems }
    func moveNext() -> Bool { at = Swift.min(at + 1, items.count); return at < items.count }
    var current: Any? { return items.indices.contains(at) ? items[at] : nil }
    func reset() { at = -1 }
}

//# orderOf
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

//# rethrow
static func rethrow(_ error: Error) throws { throw error }

//# place
static func place<T>(_ list: [T], _ item: Any?) -> Int { return list.firstIndex { CS.same($0, item) } ?? -1 }

//# copyItems
static func copyItems<T>(_ from: [T], _ start: Int, _ to: inout [T], _ place: Int, _ count: Int) throws {
    if start < 0 || place < 0 || count < 0 || start + count > from.count || place + count > to.count { throw ArgumentException("Source array or destination array was not long enough. Check the index and length.") }
    to.replaceSubrange(place..<(place + count), with: from[start..<(start + count)])
}

//# isPrimitive
static func isPrimitive(_ type: Any.Type) -> Bool {
    let all: [Any.Type] = [Bool.self, Unicode.Scalar.self, Int.self, Int8.self, Int16.self, UInt8.self, UInt16.self, UInt32.self, UInt64.self, Double.self, Float.self]
    return all.contains { $0 == type }
}

//# typeOf
/// object.GetType(): the type of what the value holds, not of the optional around it.
static func typeOf(_ v: Any?) -> Any.Type {
    guard let x = CS.plain(v) else { return Any.self }
    return type(of: x)
}

//## DBNull
/// The empty value of a database.
final class DBNull: CustomStringConvertible {
    static let value = DBNull()
    var description: String { return "" }
}

//## CSVersion
struct CSVersion: Hashable, Comparable, CustomStringConvertible {
    let major: Int, minor: Int, build: Int, revision: Int
    init(_ major: Int, _ minor: Int, _ build: Int = -1, _ revision: Int = -1) { (self.major, self.minor, self.build, self.revision) = (major, minor, build, revision) }
    init(_ text: String) throws {
        let parts = text.components(separatedBy: ".").map { Int($0.trimmingCharacters(in: .whitespaces)) ?? -1 }
        if parts.count < 2 || parts.count > 4 { throw ArgumentException("Version string portion was too short or too long.") }
        if parts.contains(where: { $0 < 0 }) { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        self.init(parts[0], parts[1], parts.count > 2 ? parts[2] : -1, parts.count > 3 ? parts[3] : -1)
    }
    private var all: [Int] { return [major, minor, build, revision] }
    static func < (a: CSVersion, b: CSVersion) -> Bool { return a.all.lexicographicallyPrecedes(b.all) }
    var description: String { return all.filter { $0 >= 0 }.map { String($0) }.joined(separator: ".") }
}

// ---- text, numbers and dates ----

//# htmlDecode
static func htmlDecode(_ text: String) -> String {
    let names: [String: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": "\u{A0}", "copy": "\u{A9}", "reg": "\u{AE}", "trade": "\u{2122}", "euro": "\u{20AC}", "pound": "\u{A3}", "cent": "\u{A2}", "deg": "\u{B0}",
        "middot": "\u{B7}", "bull": "\u{2022}", "hellip": "\u{2026}", "ndash": "\u{2013}", "mdash": "\u{2014}", "lsquo": "\u{2018}", "rsquo": "\u{2019}", "ldquo": "\u{201C}", "rdquo": "\u{201D}", "laquo": "\u{AB}", "raquo": "\u{BB}",
        "times": "\u{D7}", "eacute": "\u{E9}", "egrave": "\u{E8}", "agrave": "\u{E0}", "ccedil": "\u{E7}", "ouml": "\u{F6}", "uuml": "\u{FC}", "auml": "\u{E4}", "ntilde": "\u{F1}", "szlig": "\u{DF}"]
    var out = "", rest = Substring(text)
    while let start = rest.firstIndex(of: "&") {
        out += String(rest[..<start])
        rest = rest[rest.index(after: start)...]
        guard let end = rest.prefix(12).firstIndex(of: ";") else { out += "&"; continue }
        let name = String(rest[..<end])
        var found = names[name]
        if name.hasPrefix("#") {
            let code = name.lowercased().hasPrefix("#x") ? UInt32(name.dropFirst(2), radix: 16) : UInt32(name.dropFirst())
            found = code.flatMap { Unicode.Scalar($0) }.map { String(Character($0)) }
        }
        guard let f = found else { out += "&"; continue }
        out += f
        rest = rest[rest.index(after: end)...]
    }
    return out + String(rest)
}

//# encodingOf
static func encodingOf(_ number: Int) throws -> String.Encoding {
    let all: [Int: String.Encoding] = [65001: .utf8, 1200: .utf16LittleEndian, 1201: .utf16BigEndian, 12000: .utf32LittleEndian, 20127: .ascii, 28591: .isoLatin1, 28592: .isoLatin2, 1250: .windowsCP1250, 1251: .windowsCP1251, 1252: .windowsCP1252, 932: .shiftJIS]
    guard let e = all[number] else { throw NotSupportedException("No data is available for encoding \(number).") }
    return e
}
static func encodingOf(_ name: String) throws -> String.Encoding {
    let all: [String: Int] = ["utf-8": 65001, "utf-16": 1200, "utf-16le": 1200, "unicode": 1200, "utf-16be": 1201, "utf-32": 12000, "us-ascii": 20127, "ascii": 20127, "iso-8859-1": 28591, "latin1": 28591, "iso-8859-2": 28592, "windows-1250": 1250, "windows-1251": 1251, "windows-1252": 1252, "shift_jis": 932]
    guard let n = all[name.lowercased()] else { throw ArgumentException("'" + name + "' is not a supported encoding name.") }
    return try CS.encodingOf(n)
}

//# lastIndexOfAny
static func lastIndexOfAny(_ s: String, _ chars: [Unicode.Scalar]) -> Int { return Array(s.unicodeScalars).lastIndex(where: { chars.contains($0) }) ?? -1 }

//# parseTimeSpan
static func parseTimeSpan(_ text: String) throws -> TimeSpan {
    let wrong = FormatException("String '" + text + "' was not recognized as a valid TimeSpan.")
    var t = text.trimmingCharacters(in: .whitespaces)
    let minus = t.hasPrefix("-")
    if minus { t.removeFirst() }
    var parts = t.components(separatedBy: ":")
    var days = 0
    if parts.count == 1 {
        guard let d = Int(t) else { throw wrong }
        return TimeSpan(Double(minus ? -d : d) * 86400)
    }
    if parts.count == 4 {
        guard let d = Int(parts.removeFirst()) else { throw wrong }
        days = d
    } else if let dot = parts[0].firstIndex(of: ".") {
        guard let d = Int(parts[0][..<dot]) else { throw wrong }
        days = d
        parts[0] = String(parts[0][parts[0].index(after: dot)...])
    }
    guard parts.count == 2 || parts.count == 3, let h = Int(parts[0]), let m = Int(parts[1]), let s = Double(parts.count == 3 ? parts[2] : "0") else { throw wrong }
    guard h >= 0, h < 24, m >= 0, m < 60, s >= 0, s < 60 else { throw OverflowException("The TimeSpan string '" + text + "' could not be parsed because at least one of the numeric components is out of range or contains too many digits.") }
    let all = Double(days * 86400 + h * 3600 + m * 60) + s
    return TimeSpan(minus ? -all : all)
}

//# wholeNumber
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

//# realNumber
static func realNumber(_ value: Any?) throws -> Double {
    guard let v = CS.plain(value) else { return 0 }
    if let d = v as? Double { return d }
    if let f = v as? Float { return Double(f) }
    if let d = v as? Decimal { return CS.double(d) }
    if let s = v as? String { return try CS.parseDouble(s) }
    return Double(try CS.wholeNumber(v))
}

//# exactNumber
static func exactNumber(_ value: Any?) throws -> Decimal {
    guard let v = CS.plain(value) else { return 0 }
    if let d = v as? Decimal { return d }
    if let s = v as? String { return try CS.parseDecimal(s) }
    if v is Double || v is Float { return Decimal(string: "\(v)") ?? 0 }
    return Decimal(try CS.wholeNumber(v))
}

//# oneChar
static func oneChar(_ text: String) throws -> Unicode.Scalar {
    guard let c = text.unicodeScalars.first, text.unicodeScalars.count == 1 else { throw FormatException("String must be exactly one character long.") }
    return c
}

//# fromTicks
/// Ticks are ten-millionths of a second since the year 1.
static func fromTicks(_ ticks: Int) -> Date {
    let seconds = ticks / 10_000_000
    let day = Calendar.current.dateComponents([.year, .month, .day], from: CS.addDays(CS.date(2000, 1, 1), Double(seconds / 86400 - 730119)))
    let rest = seconds % 86400
    return CS.date(day.year!, day.month!, day.day!, rest / 3600, rest / 60 % 60, rest % 60).addingTimeInterval(Double(ticks % 10_000_000) / 10_000_000)
}

// ---- the phone as a computer ----

//# setEnvironment
static func setEnvironment(_ name: String, _ value: String?) { if let v = value, v != "" { setenv(name, v, 1) } else { unsetenv(name) } }

//# environment
static func environment(_ name: String) -> String? { return getenv(name).map { String(cString: $0) } }

//# allEnvironment
static func allEnvironment() -> Hashtable {
    let all = Hashtable()
    for (k, v) in ProcessInfo.processInfo.environment.sorted(by: { $0.key < $1.key }) { all.put(k, v) }
    return all
}

//# expandEnvironment
static func expandEnvironment(_ text: String) -> String {
    let parts = text.components(separatedBy: "%")
    var out = parts[0], i = 1
    while i < parts.count {
        if i + 1 < parts.count, let v = CS.environment(parts[i]) { out += v + parts[i + 1]; i += 2 } else { out += "%" + parts[i]; i += 1 }
    }
    return out
}

//# systemVersion
static func systemVersion() -> CSVersion {
    let v = ProcessInfo.processInfo.operatingSystemVersion
    return CSVersion(v.majorVersion, v.minorVersion, v.patchVersion, 0)
}

//# consoleWriter
static func consoleWriter() -> StreamWriter { return StreamWriter(put: { print($0, terminator: "") }, save: { }, done: { }) }

// ---- JSON without a class ----

//# jsonObject
/// Dictionaries, arrays and plain values, like JavaScriptSerializer.DeserializeObject.
static func jsonObject(_ text: String) throws -> Any? {
    func plain(_ v: Any) -> Any? {
        if v is NSNull { return nil }
        if let s = v as? String { return s }
        if let d = v as? [String: Any] { return d.mapValues { plain($0) as Any } }
        if let a = v as? [Any] { return a.map { plain($0) as Any } }
        guard let n = v as? NSNumber else { return nil }
        if CFGetTypeID(n) == CFBooleanGetTypeID() { return n.boolValue }
        if CFNumberIsFloatType(n) { return n.decimalValue }
        return n.intValue
    }
    do { return plain(try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])) } catch { throw ArgumentException("Invalid JSON primitive: " + String(text.prefix(30)) + ".") }
}
