// Stand-ins for low-level Windows parts: WebSockets, pinned memory, and the AES-GCM of bcrypt.dll.
// See runtime-core.swift for how this file works.

//## CSArraySegment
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

//## WebSocketState
enum WebSocketState: Int, CSEnum {
    case none, connecting, open, closeSent, closeReceived, closed, aborted
    var description: String {
        switch self { case .none: return "None"; case .connecting: return "Connecting"; case .open: return "Open"; case .closeSent: return "CloseSent"; case .closeReceived: return "CloseReceived"; case .closed: return "Closed"; case .aborted: return "Aborted" }
    }
}

//## WebSocketMessageType
enum WebSocketMessageType: Int, CSEnum {
    case text, binary, close
    var description: String {
        switch self { case .text: return "Text"; case .binary: return "Binary"; case .close: return "Close" }
    }
}

//## WebSocketReceiveResult
final class WebSocketReceiveResult {
    let count: Int
    let messageType: WebSocketMessageType
    let endOfMessage: Bool
    init(_ count: Int, _ messageType: WebSocketMessageType, _ endOfMessage: Bool) { (self.count, self.messageType, self.endOfMessage) = (count, messageType, endOfMessage) }
}

//## ClientWebSocket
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

//## WebSocketException
class WebSocketException: Exception, @unchecked Sendable { }

//## CSPin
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

//## CSBCrypt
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

//# sizeOf
/// Marshal.SizeOf(typeof(T)): the size of the Swift type, which can differ from the C# struct.
static func sizeOf(_ t: Any.Type) -> Int {
    func size<T>(_: T.Type) -> Int { return MemoryLayout<T>.size }
    return _openExistential(t, do: size)
}
