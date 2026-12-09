// Swift helpers that act like .NET. Only the ones a program uses are copied into its Swift.
//   "//# name"   starts a helper that is called as CS.name
//   "//## Name"  starts a type
// imports=A,B    the modules it needs (Foundation is always there)

//# todo
/// Stands for C# that could not be converted. Fails when the app gets here.
static func todo<T>(_ what: String, as type: T.Type) throws -> T {
    throw NotSupportedException("Not converted: " + what)
}

//# raise
static func raise<T>(_ error: Error) throws -> T { throw error }

//# exception
/// Every Swift error as an Exception, for "catch (Exception ex)".
static func exception(_ error: Error) -> Exception {
    if let e = error as? Exception { return e }
    if error is CancellationError { return OperationCanceledException() }
    return Exception(error.localizedDescription)
}

//# notNull
static func notNull(_ value: Any?, _ name: String) throws {
    if CS.plain(value) == nil { throw ArgumentNullException(name) }
}

//# unused
static func unused(_ value: Any?) { }

//# set
static func set<T>(_ variable: inout T, _ value: T) -> T { variable = value; return value }

//# setIfNil
static func setIfNil<T>(_ variable: inout T?, _ value: @autoclosure () throws -> T) rethrows -> T {
    if let old = variable { return old }
    let new = try value()
    variable = new
    return new
}

//# preIncrement
static func preIncrement<T: Numeric>(_ n: inout T) -> T { n += 1; return n }

//# preDecrement
static func preDecrement<T: Numeric>(_ n: inout T) -> T { n -= 1; return n }

//# postIncrement
static func postIncrement<T: Numeric>(_ n: inout T) -> T { let old = n; n += 1; return old }

//# postDecrement
static func postDecrement<T: Numeric>(_ n: inout T) -> T { let old = n; n -= 1; return old }

//# bind
/// For "x is Type name": fills the variable and tells if there was something.
static func bind<T>(_ variable: inout T?, _ value: T?) -> Bool { variable = value; return value != nil }
static func bind<T>(_ variable: inout T, _ value: T?) -> Bool {
    guard let v = value else { return false }
    variable = v
    return true
}

//# with
/// For "new Person { Name = ... }".
static func with<T>(_ value: T, _ change: (inout T) throws -> Void) rethrows -> T {
    var copy = value
    try change(&copy)
    return copy
}

//# char
static func char(_ code: Int) -> Unicode.Scalar { return Unicode.Scalar(UInt32(truncatingIfNeeded: code)) ?? "\u{FFFD}" }

//# int32
/// Keeps the lowest 32 bits, like (int) in C#.
static func int32(_ n: Int) -> Int { return Int(Int32(truncatingIfNeeded: n)) }

//# int
static func int(_ d: Decimal) -> Int { return NSDecimalNumber(decimal: CS.truncate(d)).intValue }

//# double
static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

//# lift
/// Calculating with values that can be nil: the result is nil when one of them is.
static func lift<A, B, R>(_ a: A?, _ b: B?, _ f: (A, B) throws -> R) rethrows -> R? {
    guard let x = a, let y = b else { return nil }
    return try f(x, y)
}

//# and
static func and(_ a: Bool, _ b: Bool) -> Bool { return a && b }

//# or
static func or(_ a: Bool, _ b: Bool) -> Bool { return a || b }

//# without
static func without<T: OptionSet>(_ flags: T) -> T where T.RawValue == Int { return T(rawValue: ~flags.rawValue) }

//# remainder
static func remainder(_ a: Decimal, _ b: Decimal) -> Decimal { return a - CS.truncate(a / b) * b }

//# truncate
static func truncate(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, d < 0 ? .up : .down) }

//# floor
static func floor(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, .down) }

//# rounded
static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
    var (from, to) = (d, Decimal())
    NSDecimalRound(&to, &from, digits, mode)
    return to
}

//# round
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

//# order
static func order<T: Comparable>(_ a: T, _ b: T) -> Int { return a < b ? -1 : a == b ? 0 : 1 }

//# plain
/// The value without any optionals around it.
static func plain(_ value: Any?) -> Any? {
    guard let v = value else { return nil }
    let mirror = Mirror(reflecting: v)
    if mirror.displayStyle != .optional { return v }
    return mirror.children.first.flatMap { CS.plain($0.value) }
}

//# same
/// object.Equals: equal values, or the same object.
static func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let x = CS.plain(a) else { return CS.plain(b) == nil }
    guard let y = CS.plain(b), type(of: x) == type(of: y) else { return false }
    if let h = x as? AnyHashable, let k = y as? AnyHashable { return h == k }
    return type(of: x) is AnyClass && (x as AnyObject) === (y as AnyObject)
}

//# hash
static func hash(_ value: Any?) -> Int {
    guard let v = CS.plain(value) else { return 0 }
    if let h = v as? AnyHashable { return Int(Int32(truncatingIfNeeded: h.hashValue)) }
    return Int(Int32(truncatingIfNeeded: ObjectIdentifier(v as AnyObject).hashValue))
}

//# raiseEvent
static func raiseEvent<H>(_ handlers: [H], _ call: (H) throws -> Void) rethrows {
    for handler in handlers { try call(handler) }
}

//# parseEnum
static func parseEnum<T: CSEnum>(_ text: String, _ type: T.Type, ignoreCase: Bool = false) throws -> T {
    let name = text.trimmingCharacters(in: .whitespaces)
    if let n = Int(name), let value = T(rawValue: n) { return value }
    for value in T.allCases where value.description == name || ignoreCase && value.description.lowercased() == name.lowercased() { return value }
    throw ArgumentException("Requested value '" + name + "' was not found.")
}

//# tryParseEnum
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

//## CSEnum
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

//## CSFlags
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

//## CSGrid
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

//## MidpointRounding
enum MidpointRounding { case toEven, awayFromZero, toZero, toNegativeInfinity, toPositiveInfinity }

//## ConsoleColor
enum ConsoleColor: Int, CSEnum {
    case black, darkBlue, darkGreen, darkCyan, darkRed, darkMagenta, darkYellow, gray, darkGray, blue, green, cyan, red, magenta, yellow, white
    var description: String {
        switch self { case .black: return "Black"; case .darkBlue: return "DarkBlue"; case .darkGreen: return "DarkGreen"; case .darkCyan: return "DarkCyan"; case .darkRed: return "DarkRed"; case .darkMagenta: return "DarkMagenta"; case .darkYellow: return "DarkYellow"; case .gray: return "Gray"; case .darkGray: return "DarkGray"; case .blue: return "Blue"; case .green: return "Green"; case .cyan: return "Cyan"; case .red: return "Red"; case .magenta: return "Magenta"; case .yellow: return "Yellow"; case .white: return "White" }
    }
}

//## IDisposable
protocol IDisposable: AnyObject { func dispose() throws }

//## EventArgs
class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

//## EventHandler
typealias EventHandler = (Any?, EventArgs) throws -> Void

//## CSRandom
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

//## Exception
class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

//## ArgumentException
class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

//## ArgumentNullException
class ArgumentNullException: ArgumentException, @unchecked Sendable {
    init(_ name: String) { super.init("Value cannot be null.", name) }
    init(_ name: String, _ message: String) { super.init(message, name) }
}

//## ArgumentOutOfRangeException
class ArgumentOutOfRangeException: ArgumentException, @unchecked Sendable {
    init(_ name: String) { super.init("Specified argument was out of the range of valid values.", name) }
    init(_ name: String, _ message: String) { super.init(message, name) }
}

//## InvalidOperationException
class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

//## ObjectDisposedException
class ObjectDisposedException: InvalidOperationException, @unchecked Sendable {
    init(_ name: String) { super.init("Cannot access a disposed object.\nObject name: '" + name + "'.", nil) }
}

//## FormatException
class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

//## NotImplementedException
class NotImplementedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The method or operation is not implemented." }
}

//## NotSupportedException
class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

//## TimeoutException
class TimeoutException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation has timed out." }
}

//## OperationCanceledException
class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

//## UnauthorizedAccessException
class UnauthorizedAccessException: Exception, @unchecked Sendable { }

//## ApplicationException
class ApplicationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Error in the application." }
}

//## IndexOutOfRangeException
class IndexOutOfRangeException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Index was outside the bounds of the array." }
}

//## NullReferenceException
class NullReferenceException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Object reference not set to an instance of an object." }
}

//## DivideByZeroException
class DivideByZeroException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Attempted to divide by zero." }
}

//## OverflowException
class OverflowException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Arithmetic operation resulted in an overflow." }
}

//## InvalidCastException
class InvalidCastException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified cast is not valid." }
}

//## CSOtherException
/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

//## KeyNotFoundException
class KeyNotFoundException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The given key was not present in the dictionary." }
}

//## IOException
class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}

//## FileNotFoundException
class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}

//## DirectoryNotFoundException
class DirectoryNotFoundException: IOException, @unchecked Sendable { }

//## InvalidDataException
class InvalidDataException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Found invalid data while decoding." }
}

//## HttpRequestException
class HttpRequestException: Exception, @unchecked Sendable {
    var statusCode: HttpStatusCode?
}

//## JsonException
class JsonException: Exception, @unchecked Sendable { }

//# hasFlag
static func hasFlag<T: RawRepresentable>(_ value: T, _ flag: T) -> Bool where T.RawValue == Int { return value.rawValue & flag.rawValue == flag.rawValue }

//# check
static func check(_ ok: Bool, _ text: String? = nil) { assert(ok, text ?? "") }
