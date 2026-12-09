// Converted from 20-native.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()

import Foundation

enum Gcm {

    struct AuthInfo {
        var cbSize: Int = 0
        var dwInfoVersion: Int = 0
        var pbNonce: Int = 0
        var cbNonce: Int = 0
        var pbAuthData: Int = 0
        var cbAuthData: Int = 0
        var pbTag: Int = 0
        var cbTag: Int = 0
        var pbMacContext: Int = 0
        var cbMacContext: Int = 0
        var cbAAD: Int = 0
        var cbData: Int = 0
        var dwFlags: Int = 0
    }

    static func bCryptOpenAlgorithmProvider(_ alg: inout Int, _ id: String, _ impl: String?, _ flags: Int) -> Int {
        return CSBCrypt.openAlgorithm(&alg, id)
    }

    static func bCryptSetProperty(_ obj: Int, _ name: String, _ value: String, _ size: Int, _ flags: Int) -> Int {
        return CSBCrypt.setProperty(obj, name, value)
    }

    static func bCryptGenerateSymmetricKey(_ alg: Int, _ key: inout Int, _ obj: Int, _ objLen: Int, _ secret: [UInt8], _ secretLen: Int, _ flags: Int) -> Int {
        return CSBCrypt.generateKey(alg, &key, secret)
    }

    static func bCryptDecrypt(_ key: Int, _ input: [UInt8], _ inputLen: Int, _ info: inout Gcm.AuthInfo, _ iv: Int, _ ivLen: Int, _ output: inout [UInt8], _ outputLen: Int, _ written: inout Int, _ flags: Int) -> Int {
        return CSBCrypt.decrypt(key, input, info.pbNonce, info.pbTag, &output, &written)
    }

    static func bCryptDestroyKey(_ key: Int) -> Int {
        return CSBCrypt.destroyKey(key)
    }

    static func bCryptCloseAlgorithmProvider(_ alg: Int, _ flags: Int) -> Int {
        return CSBCrypt.closeAlgorithm(alg)
    }

    private static func check(_ status: Int) throws {
        if status == -1073700862 {
            throw Exception("Wrong key, or the message was changed.")
        }
        if status != 0 {
            throw Exception("Crypto error \(status)")
        }
    }

    static func decrypt(_ secret: [UInt8], _ nonce: [UInt8], _ cipher: [UInt8], _ tag: [UInt8]) throws -> [UInt8] {
        var alg: Int = 0
        var key: Int = 0
        //= CSPin(nonce, 3)
        let n: CSPin = CSPin(nonce, 3)
        let t: CSPin = CSPin(tag, 3)
        do {
            defer {
                if key != 0 {
                    _ = Gcm.bCryptDestroyKey(key)
                }
                if alg != 0 {
                    _ = Gcm.bCryptCloseAlgorithmProvider(alg, 0)
                }
                n.free()
                t.free()
            }
            try Gcm.check(Gcm.bCryptOpenAlgorithmProvider(&alg, "AES", nil, 0))
            let mode = "ChainingModeGCM"
            try Gcm.check(Gcm.bCryptSetProperty(alg, "ChainingMode", mode, (CS.length(mode) + 1) * 2, 0))
            try Gcm.check(Gcm.bCryptGenerateSymmetricKey(alg, &key, 0, 0, secret, secret.count, 0))
            var info = Gcm.AuthInfo()
            info.cbSize = CS.sizeOf(Gcm.AuthInfo.self)
            info.dwInfoVersion = 1
            info.pbNonce = n.address
            info.cbNonce = nonce.count
            info.pbTag = t.address
            info.cbTag = tag.count
            var plain = [UInt8](repeating: 0, count: cipher.count)
            var written: Int = 0
            try Gcm.check(Gcm.bCryptDecrypt(key, cipher, cipher.count, &info, 0, 0, &plain, plain.count, &written, 0))
            return plain
        }
    }
}

class Program {

    // Only compiled: it needs a server to talk to.
    private static func echo(_ address: URL, _ text: String) async throws -> String {
        let socket = ClientWebSocket()
        //= try await socket.connect(address)
        try await socket.connect(address)
        var bytes = [UInt8](text.data(using: String.Encoding.utf8, allowLossyConversion: true) ?? Data())
        try await socket.send(CSArraySegment(get: { bytes }, set: { v in bytes = v }), WebSocketMessageType.text, true)
        var buffer = [UInt8](repeating: 0, count: 1024)
        //= set: { v in buffer = v }
        let segment = CSArraySegment(get: { buffer }, set: { v in buffer = v })
        let got: WebSocketReceiveResult = try await socket.receive(segment)
        let answer: String = got.messageType == WebSocketMessageType.close ? "" : CS.decode(Array(buffer[0..<0 + got.count]), String.Encoding.utf8)
        if socket.state == WebSocketState.`open` {
            try await socket.close()
        }
        socket.dispose()
        return answer
    }

    static func main() throws {
        var ages = [String: Int]()
        ages[CS.str("Anna").lowercased()] = 30
        //= ages[CS.str("ANNA").lowercased()] = 31
        ages[CS.str("ANNA").lowercased()] = 31
        try CS.add(&ages, CS.str("Ben").lowercased(), 40)
        print("Ages: \(ages.count) \(ages[CS.str("anna").lowercased()]!) \(CS.str(ages[CS.str("BEN").lowercased()] != nil))")
        var age: Int = 0
        print("Found: \(CS.str(CS.tryGet(ages, CS.str("bEn").lowercased(), &age))) \(age)")
        var tags = Set<String>()
        _ = tags.insert(CS.str("Drama").lowercased()).inserted
        _ = tags.insert(CS.str("DRAMA").lowercased()).inserted
        print("Tags: \(tags.count) \(CS.str(tags.contains(CS.str("drama").lowercased())))")
        var exact = [String: Int]()
        exact["A"] = 1
        exact["a"] = 2
        print("Exact: \(exact.count)")
        var key = [UInt8](repeating: 0, count: 32)
        for i in 0..<32 {
            key[i] = UInt8(truncatingIfNeeded: i * 7 + 1)
        }
        var nonce = [UInt8](repeating: 0, count: 12)
        for i in 0..<12 {
            nonce[i] = UInt8(truncatingIfNeeded: 200 - i)
        }
        let cipher: [UInt8] = try CS.fromBase64("qsrzc+KWImddJKup")
        var tag: [UInt8] = try CS.fromBase64("STiM0dkndTDQvWgPhOeexQ==")
        try print("Decrypted: \(CS.decode(Gcm.decrypt(key, nonce, cipher, tag), String.Encoding.utf8))")
        tag[0] = UInt8(truncatingIfNeeded: Int(tag[0]) ^ 1)
        do {
            _ = try Gcm.decrypt(key, nonce, cipher, tag)
        } catch {
            let e = CS.exception(error)
            print("Changed: \(e.message)")
        }
        var buffer = [UInt8](repeating: 0, count: 8)
        let part = CSArraySegment(get: { buffer }, set: { v in buffer = v }, 2, 4)
        print("Segment: \(part.offset) \(part.count)")
        print("Socket: \(CS.str(ClientWebSocket().state))")
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    /// Marshal.SizeOf(typeof(T)): the size of the Swift type, which can differ from the C# struct.
    static func sizeOf(_ t: Any.Type) -> Int {
        func size<T>(_: T.Type) -> Int { return MemoryLayout<T>.size }
        return _openExistential(t, do: size)
    }

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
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

    static func add<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) throws {
        if dictionary[key] != nil { throw ArgumentException("An item with the same key has already been added. Key: " + CS.str(key)) }
        dictionary[key] = value
    }

    static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V) -> Bool {
        guard let v = dictionary[key] else { return false }
        value = v
        return true
    }
    static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V?) -> Bool {
        value = dictionary[key]
        return value != nil
    }

    static func fromBase64(_ text: String) throws -> [UInt8] {
        guard let d = Data(base64Encoded: text, options: .ignoreUnknownCharacters) else { throw FormatException("The input is not a valid Base-64 string.") }
        return [UInt8](d)
    }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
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

#if canImport(CryptoKit)
import CryptoKit
#endif
/// bcrypt.dll on Windows: AES in GCM mode, done with CryptoKit. The handles are numbers.
enum CSBCrypt {
    static let authFailed = Int(Int32(bitPattern: 0xC000A002))
    static let notSupported = Int(Int32(bitPattern: 0xC00000BB))
    private static let lock = NSLock()
    private static var algorithms = [Int: String]()
    private static var keys = [Int: [UInt8]]()
    private static var next = 0x100
    private static func handle() -> Int { next += 1; return next }

    static func openAlgorithm(_ h: inout Int, _ id: String?) -> Int {
        guard (id ?? "").uppercased() == "AES" else { return notSupported }
        lock.lock(); defer { lock.unlock() }
        h = handle(); algorithms[h] = "ChainingModeCBC"
        return 0
    }
    static func setProperty(_ h: Int, _ name: String?, _ value: String?) -> Int {
        lock.lock(); defer { lock.unlock() }
        if name == "ChainingMode", algorithms[h] != nil { algorithms[h] = (value ?? "").trimmingCharacters(in: CharacterSet(charactersIn: "\0")); return 0 }
        return 0
    }
    static func generateKey(_ alg: Int, _ h: inout Int, _ secret: [UInt8]) -> Int {
        lock.lock(); defer { lock.unlock() }
        guard algorithms[alg] == "ChainingModeGCM" else { return notSupported }
        h = handle(); keys[h] = secret
        return 0
    }
    static func destroyKey(_ h: Int) -> Int { lock.lock(); keys[h] = nil; lock.unlock(); return 0 }
    static func closeAlgorithm(_ h: Int) -> Int { lock.lock(); algorithms[h] = nil; lock.unlock(); return 0 }

    /// The nonce and the tag come from addresses of pinned bytes (see CSPin).
    static func decrypt(_ key: Int, _ input: [UInt8], _ nonceAt: Int, _ tagAt: Int, _ output: inout [UInt8], _ written: inout Int) -> Int {
        lock.lock(); let secret = keys[key]; lock.unlock()
        guard let k = secret else { return notSupported }
        #if canImport(CryptoKit)
        do {
            let box = try AES.GCM.SealedBox(nonce: AES.GCM.Nonce(data: CSPin.bytes(nonceAt)), ciphertext: input, tag: CSPin.bytes(tagAt))
            let plain = [UInt8](try AES.GCM.open(box, using: SymmetricKey(data: k)))
            for (i, b) in plain.enumerated() where i < output.count { output[i] = b }
            written = plain.count
            return 0
        } catch { return authFailed }
        #else
        return notSupported
        #endif
    }
    static func encrypt(_ key: Int, _ input: [UInt8], _ nonceAt: Int, _ tagAt: Int, _ output: inout [UInt8], _ written: inout Int) -> Int {
        lock.lock(); let secret = keys[key]; lock.unlock()
        guard let k = secret else { return notSupported }
        #if canImport(CryptoKit)
        do {
            let box = try AES.GCM.seal(input, using: SymmetricKey(data: k), nonce: AES.GCM.Nonce(data: CSPin.bytes(nonceAt)))
            let sealed = [UInt8](box.ciphertext)
            for (i, b) in sealed.enumerated() where i < output.count { output[i] = b }
            written = sealed.count
            CSBCrypt.lastTag = [UInt8](box.tag)
            return 0
        } catch { return notSupported }
        #else
        return notSupported
        #endif
    }
    /// The tag of the last encryption: Swift cannot write it to the pinned address of the program.
    static var lastTag = [UInt8]()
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

/// GCHandle.Alloc(bytes, GCHandleType.Pinned): the bytes get a number that stands for their address.
final class CSPin {
    private static let lock = NSLock()
    private static var pinned = [Int: Any]()
    private static var next = 0x10000
    private(set) var address = 0
    init(_ value: Any?, _ type: Int = 3) {
        CSPin.lock.lock(); defer { CSPin.lock.unlock() }
        CSPin.next += 0x1000
        address = CSPin.next
        CSPin.pinned[address] = CS.plain(value) ?? [UInt8]()
    }
    var target: Any? { CSPin.lock.lock(); defer { CSPin.lock.unlock() }; return CSPin.pinned[address] }
    var isAllocated: Bool { return target != nil }
    func free() { CSPin.lock.lock(); CSPin.pinned[address] = nil; CSPin.lock.unlock() }
    /// The bytes at an address that AddrOfPinnedObject gave.
    static func bytes(_ address: Int) -> [UInt8] {
        lock.lock(); defer { lock.unlock() }
        return pinned[address] as? [UInt8] ?? []
    }
}

/// A WebSocket, on URLSessionWebSocketTask. A message that does not fit in the buffer comes in several parts, as in .NET.
final class ClientWebSocket: @unchecked Sendable {
    private var socket: URLSessionWebSocketTask?
    private(set) var state = WebSocketState.none
    private var rest = [UInt8]()
    private var restIsText = true
    private var outgoing = [UInt8]()

    func connect(_ url: URL) async throws {
        state = .connecting
        let s = URLSession.shared.webSocketTask(with: url)
        socket = s
        s.resume()
        // The task connects when it is first used: a ping says whether it worked.
        do {
            try await withCheckedThrowingContinuation { (done: CheckedContinuation<Void, Error>) in
                s.sendPing { e in if let e = e { done.resume(throwing: e) } else { done.resume() } }
            }
        } catch { state = .aborted; throw WebSocketException("Unable to connect to the remote server: " + error.localizedDescription) }
        state = .open
    }
    func receive(_ segment: CSArraySegment<UInt8>) async throws -> WebSocketReceiveResult {
        guard let s = socket else { throw InvalidOperationException("The WebSocket is not connected.") }
        if rest.isEmpty {
            do {
                switch try await s.receive() {
                case .string(let text): rest = Array(text.utf8); restIsText = true
                case .data(let data): rest = [UInt8](data); restIsText = false
                @unknown default: rest = []
                }
            } catch {
                if s.closeCode != .invalid { state = .closeReceived; return WebSocketReceiveResult(0, .close, true) }
                state = .aborted
                throw WebSocketException(error.localizedDescription)
            }
        }
        let n = Swift.min(segment.count, rest.count)
        segment.put(Array(rest.prefix(n)))
        rest.removeFirst(n)
        return WebSocketReceiveResult(n, restIsText ? .text : .binary, rest.isEmpty)
    }
    func send(_ segment: CSArraySegment<UInt8>, _ type: WebSocketMessageType, _ endOfMessage: Bool) async throws {
        guard let s = socket, state == .open else { throw InvalidOperationException("The WebSocket is not connected.") }
        outgoing += segment.items
        if !endOfMessage { return }
        let all = outgoing
        outgoing = []
        try await s.send(type == .text ? .string(String(decoding: all, as: UTF8.self)) : .data(Data(all)))
    }
    func close() async throws { socket?.cancel(with: .normalClosure, reason: nil); state = .closed }
    func dispose() { socket?.cancel(); socket = nil; if state != .none { state = .closed } }
}

/// ArraySegment: a part of an array. Swift arrays are values, so it reads and writes the variable it was made from.
final class CSArraySegment<T> {
    private let read: () -> [T]
    private let write: ([T]) -> Void
    let offset: Int
    let count: Int
    init() { read = { [] }; write = { _ in }; offset = 0; count = 0 }
    init(get: @escaping () -> [T], set: @escaping ([T]) -> Void, _ offset: Int = 0, _ count: Int? = nil) {
        read = get; write = set
        self.offset = offset
        self.count = count ?? Swift.max(0, get().count - offset)
    }
    var array: [T] { return read() }
    var items: [T] { let a = read(); return Array(a[Swift.min(offset, a.count)..<Swift.min(offset + count, a.count)]) }
    /// Writes items at the start of the part.
    func put(_ new: [T]) {
        var a = read()
        for (i, x) in new.prefix(count).enumerated() where offset + i < a.count { a[offset + i] = x }
        write(a)
    }
}

enum WebSocketMessageType: Int, CSEnum {
    case text, binary, close
    var description: String {
        switch self { case .text: return "Text"; case .binary: return "Binary"; case .close: return "Close" }
    }
}

final class WebSocketReceiveResult {
    let count: Int
    let messageType: WebSocketMessageType
    let endOfMessage: Bool
    init(_ count: Int, _ messageType: WebSocketMessageType, _ endOfMessage: Bool) { (self.count, self.messageType, self.endOfMessage) = (count, messageType, endOfMessage) }
}

enum WebSocketState: Int, CSEnum {
    case none, connecting, open, closeSent, closeReceived, closed, aborted
    var description: String {
        switch self { case .none: return "None"; case .connecting: return "Connecting"; case .open: return "Open"; case .closeSent: return "CloseSent"; case .closeReceived: return "CloseReceived"; case .closed: return "Closed"; case .aborted: return "Aborted" }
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

class WebSocketException: Exception, @unchecked Sendable { }

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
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

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}
