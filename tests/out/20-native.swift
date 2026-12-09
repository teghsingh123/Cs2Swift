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
        let part = CSArraySegment(get: { bytes }, set: { v in bytes = v })
        try await socket.send(part, WebSocketMessageType.text, true)
        var buffer = [UInt8](repeating: 0, count: 1024)
        //= set: { v in buffer = v }
        let part2 = CSArraySegment(get: { buffer }, set: { v in buffer = v })
        let segment = part2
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
        let part2 = CSArraySegment(get: { buffer }, set: { v in buffer = v }, 2, 4)
        let part = part2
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
    /// ws://127.0.0.1:port/devtools/... of the in-app browser that stands in for Chrome.
    private var local: CSDevToolsSession?

    func connect(_ url: URL) async throws {
        state = .connecting
        if let l = CSDevTools.connect(url) { local = l; state = .open; return }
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
        if let l = local, rest.isEmpty {
            guard let text = await l.next() else { state = .closeReceived; return WebSocketReceiveResult(0, .close, true) }
            rest = Array(text.utf8); restIsText = true
        }
        if local != nil {
            let n = Swift.min(segment.count, rest.count)
            segment.put(Array(rest.prefix(n)))
            rest.removeFirst(n)
            return WebSocketReceiveResult(n, .text, rest.isEmpty)
        }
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
        guard state == .open, socket != nil || local != nil else { throw InvalidOperationException("The WebSocket is not connected.") }
        outgoing += segment.items
        if !endOfMessage { return }
        let all = outgoing
        outgoing = []
        if let l = local { if l.closed { state = .aborted; throw WebSocketException("The browser was closed.") }; l.send(String(decoding: all, as: UTF8.self)); return }
        guard let s = socket else { return }
        try await s.send(type == .text ? .string(String(decoding: all, as: UTF8.self)) : .data(Data(all)))
    }
    func close() async throws { socket?.cancel(with: .normalClosure, reason: nil); local = nil; state = .closed }
    func dispose() { socket?.cancel(); socket = nil; local = nil; if state != .none { state = .closed } }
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

/// One WebSocket to the in-app browser: what the program sends goes to the browser, its answers wait here.
final class CSDevToolsSession: @unchecked Sendable {
    private let lock = NSLock()
    private var queue = [String]()
    private var waiting = [CheckedContinuation<String?, Never>]()
    private(set) var closed = false
    let handle: (CSDevToolsSession, String) -> Void
    init(_ handle: @escaping (CSDevToolsSession, String) -> Void) { self.handle = handle }

    /// A message for the program.
    func push(_ text: String) {
        lock.lock()
        if closed { lock.unlock(); return }
        if !waiting.isEmpty { let w = waiting.removeFirst(); lock.unlock(); w.resume(returning: text); return }
        queue.append(text)
        lock.unlock()
    }
    /// The next message for the program; nil once the browser is closed.
    func next() async -> String? {
        return await withCheckedContinuation { (c: CheckedContinuation<String?, Never>) in
            lock.lock()
            if !queue.isEmpty { let s = queue.removeFirst(); lock.unlock(); c.resume(returning: s); return }
            if closed { lock.unlock(); c.resume(returning: nil); return }
            waiting.append(c)
            lock.unlock()
        }
    }
    func send(_ text: String) { handle(self, text) }
    func close() {
        lock.lock(); closed = true; let w = waiting; waiting = []; lock.unlock()
        for c in w { c.resume(returning: nil) }
    }
}

#if canImport(WebKit)
import WebKit
#endif
/// The in-app stand-ins for Chrome and Edge, by their DevTools port.
enum CSDevTools {
    /// chrome.exe and msedge.exe "exist" in an iPhone app: starting one opens the in-app browser.
    static func isBrowser(_ file: String) -> Bool {
        let n = ((file.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        return ["chrome", "msedge", "chromium", "google-chrome", "brave"].contains(n)
    }
    #if canImport(WebKit)
    private static let lock = NSLock()
    private static var browsers = [Int: CSBrowser]()
    private static var nextPort = 9222
    static func browser(_ port: Int) -> CSBrowser? { lock.lock(); defer { lock.unlock() }; return browsers[port] }
    static func forget(_ port: Int) { lock.lock(); browsers[port] = nil; lock.unlock() }

    /// Starts the in-app browser with Chrome's command line: --remote-debugging-port, --user-data-dir and a first address.
    static func launch(_ args: [String]) throws -> CSBrowser {
        var port = 0, profile: String? = nil, first = "about:blank"
        for a in args {
            let v = a.split(separator: "=", maxSplits: 1).map(String.init)
            switch v[0].lowercased() {
            case "--remote-debugging-port": port = Int(v.count > 1 ? v[1] : "0") ?? 0
            case "--user-data-dir": profile = v.count > 1 ? v[1].trimmingCharacters(in: CharacterSet(charactersIn: "\"'")) : nil
            default: if !a.hasPrefix("-") { first = a }
            }
        }
        lock.lock()
        if port == 0 { while browsers[nextPort] != nil { nextPort += 1 }; port = nextPort; nextPort += 1 }
        let b = CSBrowser(port)
        browsers[port] = b
        lock.unlock()
        CSDevToolsHTTP.register()
        b.start(first)
        // Chrome writes the port it uses here.
        if let dir = profile {
            let folder = dir.replacingOccurrences(of: "\\", with: "/")
            try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
            try? (String(port) + "\n/devtools/browser/" + b.browserId).write(toFile: folder + "/DevToolsActivePort", atomically: true, encoding: .utf8)
        }
        return b
    }
    /// ws://127.0.0.1:port/devtools/...: a session with the in-app browser, or nil for a real address.
    static func connect(_ url: URL) -> CSDevToolsSession? {
        guard let host = url.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(host), let port = url.port, let b = browser(port), url.path.hasPrefix("/devtools/") else { return nil }
        return b.session()
    }
    #else
    static func launch(_ args: [String]) throws -> AnyObject { throw CSOtherException("This system has no WebKit for the in-app browser.") }
    static func connect(_ url: URL) -> CSDevToolsSession? { return nil }
    #endif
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

#if canImport(WebKit)
import WebKit
#if canImport(UIKit)
import UIKit
#endif
/// The in-app browser: a hidden WKWebView that answers DevTools commands.
final class CSBrowser: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, @unchecked Sendable {
    let port: Int
    let browserId = UUID().uuidString.lowercased()
    let targetId = UUID().uuidString.replacingOccurrences(of: "-", with: "").uppercased()
    private var web: WKWebView?
    /// Windows the page opened (window.open, target=_blank): hidden too, and their requests are reported.
    private var popups = [WKWebView]()
    private let lock = NSLock()
    private var sessions = [CSDevToolsSession]()
    private var url = "about:blank", title = ""
    private var nextRequest = 1000
    private var navigation: (session: CSDevToolsSession, id: Any, sessionId: String?)?
    private var closed = false

    init(_ port: Int) { self.port = port }

    /// Every request of the page and its frames, reported to the app: fetch, XMLHttpRequest, WebSocket and loaded resources.
    private static let watch = """
    (function () {
      if (window.__csWatch) return; window.__csWatch = true;
      var post = function (u, type, method) {
        try { window.webkit.messageHandlers.csNetwork.postMessage({ url: String(new URL(String(u), location.href)), type: type, method: method || 'GET' }); } catch (e) { }
      };
      var f = window.fetch;
      if (f) window.fetch = function (input, options) {
        try { post(typeof input === 'string' || input instanceof URL ? input : input.url, 'Fetch', (options && options.method) || (input && input.method)); } catch (e) { }
        return f.apply(this, arguments);
      };
      var open = XMLHttpRequest.prototype.open;
      XMLHttpRequest.prototype.open = function (method, u) { post(u, 'XHR', method); return open.apply(this, arguments); };
      var W = window.WebSocket;
      if (W) {
        var S = function (u, protocols) { post(u, 'WebSocket'); return protocols === undefined ? new W(u) : new W(u, protocols); };
        S.prototype = W.prototype; S.CONNECTING = 0; S.OPEN = 1; S.CLOSING = 2; S.CLOSED = 3;
        window.WebSocket = S;
      }
      var beacon = navigator.sendBeacon;
      if (beacon) navigator.sendBeacon = function (u) { post(u, 'Ping', 'POST'); return beacon.apply(navigator, arguments); };
      try {
        new PerformanceObserver(function (list) {
          list.getEntries().forEach(function (e) {
            var t = e.initiatorType;
            post(e.name, t === 'xmlhttprequest' ? 'XHR' : t === 'fetch' ? 'Fetch' : t === 'script' ? 'Script' : t === 'img' ? 'Image' : t === 'css' || t === 'link' ? 'Stylesheet' : t === 'video' || t === 'audio' ? 'Media' : 'Other');
          });
        }).observe({ type: 'resource', buffered: true });
      } catch (e) { }
    })();
    """

    /// Makes the web view; WebKit wants the main thread.
    func start(_ first: String) {
        CSBrowser.onMain {
            let config = WKWebViewConfiguration()
            config.websiteDataStore = .nonPersistent()
            config.defaultWebpagePreferences.preferredContentMode = .desktop
            config.mediaTypesRequiringUserActionForPlayback = []
            #if canImport(UIKit)
            config.allowsInlineMediaPlayback = true
            #endif
            config.userContentController.add(self, name: "csNetwork")
            config.userContentController.addUserScript(WKUserScript(source: CSBrowser.watch, injectionTime: .atDocumentStart, forMainFrameOnly: false))
            let w = WKWebView(frame: CGRect(x: 0, y: 0, width: 1280, height: 800), configuration: config)
            w.navigationDelegate = self
            w.uiDelegate = self
            #if canImport(UIKit)
            // In a window, but too small to see: pages and their timers run as in a visible browser.
            let holder = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
            holder.clipsToBounds = true
            holder.isUserInteractionEnabled = false
            holder.addSubview(w)
            let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.windows.first }.first
            window?.addSubview(holder)
            window?.sendSubviewToBack(holder)
            #endif
            self.web = w
            if first != "about:blank", let u = URL(string: first) { w.load(URLRequest(url: u)) }
        }
    }
    static func onMain(_ work: @escaping () -> Void) {
        if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
    }

    func version() -> [String: Any] {
        return ["Browser": "Chrome/120.0.0.0 (in-app WebKit)", "Protocol-Version": "1.3", "User-Agent": "Mozilla/5.0 (Macintosh) AppleWebKit/605.1.15 (KHTML, like Gecko)",
                "V8-Version": "", "WebKit-Version": "605.1.15", "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/browser/" + browserId]
    }
    func target() -> [String: Any] {
        lock.lock(); defer { lock.unlock() }
        return ["description": "", "devtoolsFrontendUrl": "", "id": targetId, "title": title, "type": "page", "url": url,
                "webSocketDebuggerUrl": "ws://127.0.0.1:" + String(port) + "/devtools/page/" + targetId]
    }
    func session() -> CSDevToolsSession {
        let s = CSDevToolsSession { [weak self] s, text in self?.command(s, text) }
        lock.lock(); sessions.append(s); lock.unlock()
        return s
    }
    func load(_ address: String) {
        guard let u = URL(string: address) else { return }
        CSBrowser.onMain { self.web?.load(URLRequest(url: u)) }
    }

    /// Sends an event to every session.
    private func event(_ method: String, _ params: [String: Any]) {
        lock.lock(); let all = sessions; lock.unlock()
        guard let data = try? JSONSerialization.data(withJSONObject: ["method": method, "params": params]), let text = String(data: data, encoding: .utf8) else { return }
        for s in all { s.push(text) }
    }
    private func reply(_ s: CSDevToolsSession, _ id: Any, _ sessionId: String?, result: [String: Any]? = nil, error: String? = nil) {
        var m: [String: Any] = ["id": id]
        if let e = error { m["error"] = ["code": -32000, "message": e] } else { m["result"] = result ?? [String: Any]() }
        if let sid = sessionId { m["sessionId"] = sid }
        guard let data = try? JSONSerialization.data(withJSONObject: m), let text = String(data: data, encoding: .utf8) else { return }
        s.push(text)
    }
    private var now: Double { return Date().timeIntervalSince1970 }

    /// One DevTools command from the program.
    private func command(_ s: CSDevToolsSession, _ text: String) {
        guard let m = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any], let id = m["id"], let method = m["method"] as? String else { return }
        let p = m["params"] as? [String: Any] ?? [:], sid = m["sessionId"] as? String
        switch method {
        case "Page.navigate":
            guard let address = p["url"] as? String, let u = URL(string: address) else { reply(s, id, sid, error: "Cannot navigate to invalid URL"); return }
            lock.lock(); navigation = (s, id, sid); lock.unlock()
            CSBrowser.onMain {
                guard let w = self.web else { return }
                w.load(URLRequest(url: u))
                // The answer comes when the page starts to arrive, or fails.
            }
        case "Page.reload": CSBrowser.onMain { self.web?.reload() }; reply(s, id, sid)
        case "Page.stopLoading": CSBrowser.onMain { self.web?.stopLoading() }; reply(s, id, sid)
        case "Runtime.evaluate", "Runtime.callFunctionOn":
            var code = p["expression"] as? String ?? ""
            if method == "Runtime.callFunctionOn", let f = p["functionDeclaration"] as? String { code = "(" + f + ")()" }
            let wait = p["awaitPromise"] as? Bool ?? false
            CSBrowser.onMain {
                guard let w = self.web else { self.reply(s, id, sid, error: "The browser was closed."); return }
                let done: (Result<Any, Error>) -> Void = { r in
                    switch r {
                    case .success(let v): self.reply(s, id, sid, result: ["result": CSBrowser.remote(v)])
                    case .failure(let e):
                        let message = (e as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? e.localizedDescription
                        if message.contains("unsupported type") { self.reply(s, id, sid, result: ["result": ["type": "undefined"]]); return }
                        self.reply(s, id, sid, result: ["result": ["type": "object", "subtype": "error", "description": message],
                                                        "exceptionDetails": ["exceptionId": 1, "text": "Uncaught", "lineNumber": 0, "columnNumber": 0, "exception": ["type": "object", "subtype": "error", "description": message]]])
                    }
                }
                if wait { w.callAsyncJavaScript("return await (" + code + ")", arguments: [:], in: nil, in: .page) { done($0.map { $0 as Any }) } }
                else { w.evaluateJavaScript(code) { v, e in if let e = e { done(.failure(e)) } else { done(.success(v ?? NSNull())) } } }
            }
        case "Target.getTargets":
            reply(s, id, sid, result: ["targetInfos": [["targetId": targetId, "type": "page", "title": title, "url": url, "attached": true]]])
        case "Target.attachToTarget":
            reply(s, id, sid, result: ["sessionId": targetId])
        case "Target.createTarget":
            if let a = p["url"] as? String { load(a) }
            reply(s, id, sid, result: ["targetId": targetId])
        case "Browser.getVersion":
            let v = version()
            reply(s, id, sid, result: ["protocolVersion": "1.3", "product": v["Browser"] ?? "", "revision": "", "userAgent": v["User-Agent"] ?? "", "jsVersion": ""])
        case "Browser.close", "Target.closeTarget":
            reply(s, id, sid, result: method == "Target.closeTarget" ? ["success": true] : nil)
            close()
        case "Network.getResponseBody":
            reply(s, id, sid, error: "No resource with given identifier found")
        default:
            // Network.enable, Page.enable, Target.setAutoAttach and the like: nothing to change.
            reply(s, id, sid)
        }
    }

    /// A JavaScript value as DevTools describes it.
    static func remote(_ v: Any) -> [String: Any] {
        switch v {
        case is NSNull: return ["type": "object", "subtype": "null", "value": NSNull()]
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return ["type": "boolean", "value": n.boolValue] }
            return ["type": "number", "value": n, "description": n.stringValue]
        case let s as String: return ["type": "string", "value": s]
        case let a as [Any]: return ["type": "object", "subtype": "array", "value": a, "description": "Array(" + String(a.count) + ")"]
        case let d as [String: Any]: return ["type": "object", "value": d, "description": "Object"]
        default: return ["type": "undefined"]
        }
    }

    private func request(_ address: String, _ type: String, _ method: String, main: Bool) {
        lock.lock(); nextRequest += 1; let rid = String(nextRequest); if main { url = address }; lock.unlock()
        event("Network.requestWillBeSent", ["requestId": rid, "loaderId": rid, "documentURL": url, "frameId": targetId, "type": type,
                                            "request": ["url": address, "method": method, "headers": [String: Any]()], "timestamp": now, "wallTime": now, "initiator": ["type": "other"]])
    }

    // ---- what the page does ----

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let m = message.body as? [String: Any], let u = m["url"] as? String, u.hasPrefix("http") || u.hasPrefix("ws") else { return }
        request(u, m["type"] as? String ?? "Other", m["method"] as? String ?? "GET", main: false)
    }
    func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") {
            request(u, "Document", action.request.httpMethod ?? "GET", main: action.targetFrame?.isMainFrame ?? false)
        }
        decisionHandler(.allow)
    }
    func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if let r = response.response as? HTTPURLResponse, let u = r.url?.absoluteString {
            lock.lock(); nextRequest += 1; let rid = String(nextRequest); lock.unlock()
            var headers = [String: Any]()
            for (k, v) in r.allHeaderFields { headers[CS.str(k)] = CS.str(v) }
            event("Network.responseReceived", ["requestId": rid, "loaderId": rid, "frameId": targetId, "type": "Document", "timestamp": now,
                                               "response": ["url": u, "status": r.statusCode, "statusText": HTTPURLResponse.localizedString(forStatusCode: r.statusCode), "headers": headers, "mimeType": r.mimeType ?? ""]])
        }
        decisionHandler(.allow)
    }
    /// A new window, as Chrome would open a new tab. Its user script and message handler come with the configuration.
    func webView(_ w: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url?.absoluteString, u.hasPrefix("http") { request(u, "Document", action.request.httpMethod ?? "GET", main: false) }
        let v = WKWebView(frame: w.frame, configuration: configuration)
        v.navigationDelegate = self
        v.uiDelegate = self
        w.superview?.addSubview(v)
        popups.append(v)
        return v
    }
    func webViewDidClose(_ w: WKWebView) {
        guard w !== web else { return }
        w.removeFromSuperview()
        popups.removeAll { $0 === w }
    }
    func webView(_ w: WKWebView, didCommit n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); let nav = navigation; navigation = nil; url = w.url?.absoluteString ?? url; lock.unlock()
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "loaderId": targetId]) }
        event("Page.frameNavigated", ["frame": ["id": targetId, "loaderId": targetId, "url": url, "securityOrigin": "", "mimeType": "text/html"]])
    }
    func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
        guard w === web else { return }
        lock.lock(); title = w.title ?? ""; url = w.url?.absoluteString ?? url; lock.unlock()
        event("Page.domContentEventFired", ["timestamp": now])
        event("Page.loadEventFired", ["timestamp": now])
    }
    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { if w === web { failed(e) } }
    private func failed(_ e: Error) {
        lock.lock(); let nav = navigation; navigation = nil; lock.unlock()
        if (e as NSError).code == NSURLErrorCancelled { if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId]) }; return }
        if let n = nav { reply(n.session, n.id, n.sessionId, result: ["frameId": targetId, "errorText": "net::ERR_FAILED (" + e.localizedDescription + ")"]) }
    }

    /// Ends the browser: its sessions get a Close.
    func close() {
        lock.lock(); if closed { lock.unlock(); return }; closed = true; let all = sessions; sessions = []; lock.unlock()
        for s in all { s.close() }
        CSDevTools.forget(port)
        CSBrowser.onMain {
            for p in self.popups { p.stopLoading(); p.removeFromSuperview() }
            self.popups = []
            self.web?.stopLoading()
            self.web?.configuration.userContentController.removeScriptMessageHandler(forName: "csNetwork")
            #if canImport(UIKit)
            self.web?.superview?.removeFromSuperview()
            #endif
            self.web = nil
        }
    }
}
#endif

/// http://127.0.0.1:port/json/list and /json/version of the in-app browser, answered without the network.
final class CSDevToolsHTTP: URLProtocol {
    private static let once: Void = { _ = URLProtocol.registerClass(CSDevToolsHTTP.self) }()
    static func register() { _ = once }
    #if canImport(WebKit)
    private static func browser(_ r: URLRequest) -> CSBrowser? {
        guard let u = r.url, let h = u.host?.lowercased(), ["127.0.0.1", "localhost", "[::1]", "::1"].contains(h), let p = u.port, u.scheme?.lowercased() == "http" else { return nil }
        return CSDevTools.browser(p)
    }
    override class func canInit(with request: URLRequest) -> Bool { return browser(request) != nil }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() {
        guard let url = request.url, let b = CSDevToolsHTTP.browser(request) else { client?.urlProtocol(self, didFailWithError: URLError(.cannotConnectToHost)); return }
        let path = url.path.lowercased()
        var body: Any = [String: Any]()
        if path.hasPrefix("/json/version") { body = b.version() }
        else if path == "/json" || path.hasPrefix("/json/list") { body = [b.target()] }
        else if path.hasPrefix("/json/new") { if let q = url.query, !q.isEmpty { b.load(q.removingPercentEncoding ?? q) }; body = b.target() }
        else if path.hasPrefix("/json/activate") || path.hasPrefix("/json/close") { body = "Target is closing" }
        let data = (try? JSONSerialization.data(withJSONObject: body, options: [.fragmentsAllowed])) ?? Data()
        let answer = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json; charset=UTF-8"])!
        client?.urlProtocol(self, didReceive: answer, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }
    #else
    override class func canInit(with request: URLRequest) -> Bool { return false }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() { }
    #endif
    override func stopLoading() { }
}

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}
