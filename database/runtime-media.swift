// yt-dlp and ffmpeg inside an iPhone app: an app cannot start them, so CSPrograms runs these instead.
// They download an HLS (.m3u8) or DASH (.mpd) stream, or a plain file, and save it as an MP4 without re-encoding:
// fragmented MP4 pieces are joined, MPEG-TS pieces (H.264, HEVC, AAC) are repacked with AVAssetWriter,
// and separate video and audio are put together with AVAssetExportSession. AES-128 pieces are decrypted.
// Streams with DRM cannot be saved. Progress is written as yt-dlp writes it: [download]  42.0% ...

//## CSMediaDownload imports=AVFoundation
#if canImport(CommonCrypto)
import CommonCrypto
#endif
#if canImport(UIKit)
import UIKit
#endif
enum CSMediaDownload {
    struct Failure: Error { let message: String; init(_ m: String) { message = m } }

    #if canImport(UIKit)
    /// While a download runs, the screen stays on (a locked phone stops the app), and iOS gives a little more time
    /// if the app is put away. Nested downloads count.
    private static var busy = 0
    private static var task = UIBackgroundTaskIdentifier.invalid
    private static func awake(_ on: Bool) {
        let work = {
            busy += on ? 1 : -1
            if on && busy == 1 {
                UIApplication.shared.isIdleTimerDisabled = true
                task = UIApplication.shared.beginBackgroundTask(withName: "Download") {
                    UIApplication.shared.endBackgroundTask(task); task = .invalid
                }
            }
            if !on && busy == 0 {
                UIApplication.shared.isIdleTimerDisabled = false
                if task != .invalid { UIApplication.shared.endBackgroundTask(task); task = .invalid }
            }
        }
        if Thread.isMainThread { work() } else { DispatchQueue.main.sync(execute: work) }
    }
    /// Waits until the app is on the screen again (up to an hour).
    private static func waitUntilActive() {
        for _ in 0..<3600 {
            var active = false
            DispatchQueue.main.sync { active = UIApplication.shared.applicationState == .active }
            if active { return }
            Thread.sleep(forTimeInterval: 1)
        }
    }
    #else
    private static func awake(_ on: Bool) { }
    private static func waitUntilActive() { }
    #endif
    final class Options {
        // As yt-dlp does, a browser's user agent unless one is given: some servers turn away the app's own.
        var headers = ["User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"]
        var threads = 4
        var retries = 10
        var timeout = 30.0
        var output = ""
        var lines = [String]()
        let lock = NSLock()
        /// Each line as it is written, for a program that reads the output while the download runs.
        var onLine: ((String) -> Void)?
        func log(_ s: String) { lock.lock(); lines.append(s); lock.unlock(); onLine?(s) }
    }

    // ---- the command lines ----

    /// yt-dlp [options] URL: -o, -N, --concurrent-fragments, --add-header, --user-agent, --referer, --retries.
    static func ytDlp(_ args: [String], onLine: ((String) -> Void)? = nil) -> (out: String, err: String, code: Int) {
        let o = Options()
        o.onLine = onLine
        var input: String? = nil, i = 0, afterDashes = false
        let valued: Set<String> = ["--merge-output-format", "--remux-video", "--downloader", "--fragment-retries", "--retry-sleep", "--format", "-f",
                                   "--limit-rate", "-r", "--http-chunk-size", "--external-downloader", "--external-downloader-args", "--ffmpeg-location",
                                   "--cookies", "-P", "--paths", "--sleep-requests", "--throttled-rate", "--audio-format", "--recode-video", "--postprocessor-args"]
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            if afterDashes { input = a; i += 1; continue }
            switch a {
            case "--": afterDashes = true
            case "-o", "--output": o.output = next().replacingOccurrences(of: "%%", with: "%")
            case "-N", "--concurrent-fragments": o.threads = Int(next()) ?? o.threads
            case "--retries", "-R": o.retries = Int(next()) ?? o.retries
            case "--socket-timeout": o.timeout = Double(next()) ?? o.timeout
            case "--add-header":
                let h = next()
                if let c = h.firstIndex(of: ":") { o.headers[String(h[..<c]).trimmingCharacters(in: .whitespaces)] = String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces) }
            case "--user-agent": o.headers["User-Agent"] = next()
            case "--referer": o.headers["Referer"] = next()
            default:
                if valued.contains(a) { _ = next() }
                else if !a.hasPrefix("-") { input = a }
            }
            i += 1
        }
        guard let source = input else { return ("", "ERROR: You must provide at least one URL.\n", 2) }
        if o.output == "" || o.output.contains("%(") { o.output = "video.mp4" }
        return run(source, o, tool: "yt-dlp")
    }

    /// ffmpeg -i input [options] output, for copying a stream into a file (-c copy).
    static func ffmpeg(_ args: [String], onLine: ((String) -> Void)? = nil) -> (out: String, err: String, code: Int) {
        let o = Options()
        o.onLine = onLine
        var input: String? = nil, i = 0, last: String? = nil
        let valued: Set<String> = ["-loglevel", "-v", "-threads", "-protocol_whitelist", "-thread_queue_size", "-probesize", "-analyzeduration", "-f", "-c", "-c:v",
                                   "-c:a", "-codec", "-map", "-bsf:a", "-bsf:v", "-movflags", "-t", "-ss", "-to", "-rw_timeout", "-timeout", "-reconnect",
                                   "-reconnect_streamed", "-reconnect_delay_max", "-max_reload", "-http_persistent", "-allowed_extensions", "-fflags", "-b:v", "-b:a"]
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            switch a {
            case "-i": input = next()
            case "-user_agent": o.headers["User-Agent"] = next()
            case "-referer": o.headers["Referer"] = next()
            case "-headers":
                for line in next().components(separatedBy: "\n") {
                    let h = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let c = h.firstIndex(of: ":") { o.headers[String(h[..<c]).trimmingCharacters(in: .whitespaces)] = String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces) }
                }
            default:
                if valued.contains(a) { _ = next() } else if !a.hasPrefix("-") { last = a }
            }
            i += 1
        }
        guard let source = input, let out = last else { return ("", "At least one output file must be specified\n", 1) }
        o.output = out
        return run(source, o, tool: "ffmpeg")
    }

    private static func run(_ source: String, _ o: Options, tool: String) -> (out: String, err: String, code: Int) {
        do {
            try download(source, o)
            return (o.lines.joined(separator: "\n") + "\n", "", 0)
        } catch let f as Failure {
            return (o.lines.joined(separator: "\n") + "\n", (tool == "yt-dlp" ? "ERROR: " : "") + f.message + "\n", 1)
        } catch {
            return (o.lines.joined(separator: "\n") + "\n", (tool == "yt-dlp" ? "ERROR: " : "") + error.localizedDescription + "\n", 1)
        }
    }

    // ---- downloading ----

    /// The address or file as a URL: file:///..., C:\..., a path or http(s)://...
    static func url(_ s: String) -> URL {
        if let u = URL(string: s), let scheme = u.scheme, scheme.count > 1 { return u }
        return URL(fileURLWithPath: s.replacingOccurrences(of: "\\", with: "/"))
    }
    /// The bytes at an address, tried again a few times.
    static func fetch(_ u: URL, _ o: Options, range: String? = nil) throws -> Data {
        if u.isFileURL { return try Data(contentsOf: u) }
        var lastError = "no answer"
        for attempt in 0...max(0, o.retries) {
            if attempt > 0 { Thread.sleep(forTimeInterval: min(5, 0.5 * pow(2, Double(attempt - 1)))) }
            var r = URLRequest(url: u, timeoutInterval: o.timeout)
            for (k, v) in o.headers { r.setValue(v, forHTTPHeaderField: k) }
            if let range = range { r.setValue("bytes=" + range, forHTTPHeaderField: "Range") }
            let done = DispatchSemaphore(value: 0)
            let box = CSBox<(Data?, URLResponse?, Error?)>((nil, nil, nil))
            URLSession.shared.dataTask(with: r) { d, a, e in box.value = (d, a, e); done.signal() }.resume()
            done.wait()
            if let e = box.value.2 { lastError = e.localizedDescription; continue }
            if let h = box.value.1 as? HTTPURLResponse, !(200..<300).contains(h.statusCode) {
                lastError = "HTTP Error " + String(h.statusCode)
                if h.statusCode == 404 || h.statusCode == 403 || h.statusCode == 410 { break }
                continue
            }
            return box.value.0 ?? Data()
        }
        throw Failure("Unable to download " + u.absoluteString + ": " + lastError)
    }
    static func text(_ u: URL, _ o: Options) throws -> String {
        let d = try fetch(u, o)
        return String(data: d, encoding: .utf8) ?? String(decoding: d, as: UTF8.self)
    }

    /// Downloads many pieces, several at a time, and hands them on in order.
    static func pieces(_ list: [(URL, String?)], _ o: Options, _ label: String, _ each: (Int, Data) throws -> Void) throws {
        let batch = max(1, o.threads)
        var start = 0
        var lastShown = -1
        while start < list.count {
            let end = min(list.count, start + batch)
            var got = [Int: Data](), failed: Error? = nil
            let lock = NSLock(), group = DispatchGroup()
            for k in start..<end {
                group.enter()
                DispatchQueue.global().async {
                    do { let d = try fetch(list[k].0, o, range: list[k].1); lock.lock(); got[k] = d; lock.unlock() }
                    catch { lock.lock(); failed = error; lock.unlock() }
                    group.leave()
                }
            }
            group.wait()
            if let f = failed { throw f }
            for k in start..<end { try each(k, got[k] ?? Data()) }
            start = end
            let pct = Int(Double(start) * 1000 / Double(list.count))
            if pct / 10 != lastShown / 10 || start == list.count {
                lastShown = pct
                o.log(String(format: "[download] %5.1f%% of %@ (frag %d/%d)", Double(pct) / 10, label, start, list.count))
            }
        }
    }

    static func download(_ source: String, _ o: Options) throws {
        awake(true)
        defer { awake(false) }
        let u = url(source)
        let outURL = URL(fileURLWithPath: o.output.replacingOccurrences(of: "\\", with: "/"))
        try? FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        o.log("[generic] Extracting URL: " + source)
        let ext = u.pathExtension.lowercased()
        var head = ""
        if ["m3u8", "m3u", "mpd", ""].contains(ext) || u.isFileURL { head = (try? text(u, o)) ?? "" }
        let work = outURL.deletingLastPathComponent().appendingPathComponent(".part-" + UUID().uuidString)
        clean([outURL.deletingLastPathComponent()])
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        using(work, true)
        defer { try? FileManager.default.removeItem(at: work); using(work, false) }
        if head.hasPrefix("#EXTM3U") { try hls(head, u, o, work, outURL) }
        else if head.contains("<MPD") { try dash(head, u, o, work, outURL) }
        else {
            o.log("[download] Destination: " + outURL.path)
            let d = try fetch(u, o)
            try? FileManager.default.removeItem(at: outURL)
            try d.write(to: outURL)
            o.log("[download] 100% of " + size(d.count))
        }
        o.log("[download] Saved " + outURL.path)
    }
    static func size(_ n: Int) -> String { return String(format: "%.2fMiB", Double(n) / 1048576) }

    // ---- HLS ----

    private static func attributes(_ line: String) -> [String: String] {
        var r = [String: String](), key = "", value = "", inKey = true, quoted = false
        let body = line.split(separator: ":", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
        for c in body {
            if inKey { if c == "=" { inKey = false } else { key.append(c) } }
            else if c == "\"" { quoted.toggle() }
            else if c == "," && !quoted { r[key.trimmingCharacters(in: .whitespaces).uppercased()] = value; key = ""; value = ""; inKey = true }
            else { value.append(c) }
        }
        if !key.isEmpty { r[key.trimmingCharacters(in: .whitespaces).uppercased()] = value }
        return r
    }

    private static func hls(_ text: String, _ base: URL, _ o: Options, _ work: URL, _ out: URL) throws {
        var playlist = text, at = base
        var audio: URL? = nil
        if text.contains("#EXT-X-STREAM-INF") {
            // The best picture, and its audio if that comes apart.
            let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
            var best: (Int, URL, String?)? = nil
            var groups = [String: URL]()
            for (n, l) in lines.enumerated() {
                if l.hasPrefix("#EXT-X-MEDIA:") {
                    let a = attributes(l)
                    if a["TYPE"] == "AUDIO", let g = a["GROUP-ID"], let uri = a["URI"], let u = URL(string: uri, relativeTo: base) {
                        if groups[g] == nil || a["DEFAULT"] == "YES" { groups[g] = u.absoluteURL }
                    }
                }
                if l.hasPrefix("#EXT-X-STREAM-INF:") {
                    let a = attributes(l)
                    let bw = Int(a["BANDWIDTH"] ?? "0") ?? 0
                    if let next = lines[(n + 1)...].first(where: { !$0.isEmpty && !$0.hasPrefix("#") }), let u = URL(string: next, relativeTo: base), bw >= (best?.0 ?? -1) {
                        best = (bw, u.absoluteURL, a["AUDIO"])
                    }
                }
            }
            guard let b = best else { throw Failure("The HLS playlist has no streams.") }
            o.log("[info] Downloading format with bandwidth " + String(b.0))
            at = b.1
            playlist = try self.text(at, o)
            if let g = b.2 { audio = groups[g] }
        }
        let video = try hlsTrack(playlist, at, o, work, "video", "video")
        var tracks = [video]
        if let a = audio { tracks.append(try hlsTrack(try self.text(a, o), a, o, work, "audio", "audio")) }
        try finish(tracks, o, work, out)
    }

    /// One media playlist into one file: .mp4 for fragmented MP4 pieces, or repacked from MPEG-TS.
    private static func hlsTrack(_ text: String, _ base: URL, _ o: Options, _ work: URL, _ name: String, _ label: String) throws -> URL {
        var list = [(URL, String?)]()
        var keys = [(method: String, key: URL?, iv: [UInt8]?)]()
        var initURL: URL? = nil, initRange: String? = nil
        var key: (method: String, key: URL?, iv: [UInt8]?) = ("NONE", nil, nil)
        var sequence = 0, range: String? = nil, lastEnd = 0
        var ivs = [Int]()
        for raw in text.components(separatedBy: .newlines) {
            let l = raw.trimmingCharacters(in: .whitespaces)
            if l.hasPrefix("#EXT-X-MEDIA-SEQUENCE:") { sequence = Int(l.dropFirst(22)) ?? 0 }
            else if l.hasPrefix("#EXT-X-KEY:") {
                let a = attributes(l)
                let iv = a["IV"].flatMap { hex($0) }
                key = (a["METHOD"] ?? "NONE", a["URI"].flatMap { URL(string: $0, relativeTo: base)?.absoluteURL }, iv)
                if key.method != "NONE" && key.method != "AES-128" { throw Failure("This stream is protected with " + key.method + " (DRM), which cannot be saved.") }
            }
            else if l.hasPrefix("#EXT-X-MAP:") {
                let a = attributes(l)
                initURL = a["URI"].flatMap { URL(string: $0, relativeTo: base)?.absoluteURL }
                if let r = a["BYTERANGE"] { let p = r.split(separator: "@"); if p.count == 2, let n = Int(p[0]), let s = Int(p[1]) { initRange = String(s) + "-" + String(s + n - 1) } }
            }
            else if l.hasPrefix("#EXT-X-BYTERANGE:") {
                let p = l.dropFirst(17).split(separator: "@")
                let n = Int(p[0]) ?? 0, s = p.count > 1 ? Int(p[1]) ?? lastEnd : lastEnd
                range = String(s) + "-" + String(s + n - 1); lastEnd = s + n
            }
            else if !l.isEmpty && !l.hasPrefix("#"), let u = URL(string: l, relativeTo: base) {
                list.append((u.absoluteURL, range)); keys.append(key); ivs.append(sequence); sequence += 1; range = nil
            }
        }
        if list.isEmpty { throw Failure("The HLS playlist has no pieces.") }
        o.log("[hlsnative] Total fragments: " + String(list.count))
        var keyCache = [URL: [UInt8]]()
        func decrypt(_ d: Data, _ k: Int) throws -> Data {
            let m = keys[k]
            guard m.method == "AES-128", let ku = m.key else { return d }
            if keyCache[ku] == nil { keyCache[ku] = [UInt8](try fetch(ku, o)) }
            var iv = m.iv ?? [UInt8](repeating: 0, count: 16)
            if m.iv == nil { var n = UInt64(ivs[k]).bigEndian; withUnsafeBytes(of: &n) { for (j, b) in $0.enumerated() { iv[8 + j] = b } } }
            return try aes128(d, keyCache[ku]!, iv)
        }
        var first = Data()
        if let iu = initURL { first = try fetch(iu, o, range: initRange) }
        let probe = try decrypt(try fetch(list[0].0, o, range: list[0].1), 0)
        let isTS = initURL == nil && probe.first == 0x47
        if isTS {
            let file = work.appendingPathComponent(name + ".mp4")
            let remux = try CSTSRemux(file)
            try pieces(list, o, label) { k, d in try remux.add(try decrypt(d, k)) }
            try remux.finish()
            return file
        }
        let file = work.appendingPathComponent(name + ".m4s")
        FileManager.default.createFile(atPath: file.path, contents: first)
        let h = try FileHandle(forWritingTo: file)
        defer { try? h.close() }
        h.seekToEndOfFile()
        try pieces(list, o, label) { k, d in h.write(try decrypt(d, k)) }
        return file
    }

    private static func hex(_ s: String) -> [UInt8]? {
        var t = s.lowercased(); if t.hasPrefix("0x") { t.removeFirst(2) }
        var r = [UInt8](), i = t.startIndex
        while i < t.endIndex { let j = t.index(i, offsetBy: 2, limitedBy: t.endIndex) ?? t.endIndex; guard let b = UInt8(t[i..<j], radix: 16) else { return nil }; r.append(b); i = j }
        return r.count == 16 ? r : nil
    }
    private static func aes128(_ d: Data, _ key: [UInt8], _ iv: [UInt8]) throws -> Data {
        #if canImport(CommonCrypto)
        var out = [UInt8](repeating: 0, count: d.count + 16), moved = 0
        let status = d.withUnsafeBytes { p in CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding), key, key.count, iv, p.baseAddress, d.count, &out, out.count, &moved) }
        if status != kCCSuccess { throw Failure("A piece of the stream could not be decrypted.") }
        return Data(out.prefix(moved))
        #else
        throw Failure("This system cannot decrypt AES-128 streams.")
        #endif
    }

    // ---- DASH ----

    /// A small XML tree, enough for an MPD.
    final class Node {
        let name: String; var attributes: [String: String]; var children = [Node](); var text = ""; weak var parent: Node?
        init(_ name: String, _ attributes: [String: String]) { self.name = name; self.attributes = attributes }
        func all(_ n: String) -> [Node] { return children.filter { $0.name == n } }
        func first(_ n: String) -> Node? { return children.first { $0.name == n } }
        /// An attribute here or on a parent: SegmentTemplate and the like are inherited.
        func inherited(_ n: String) -> Node? { var p: Node? = self; while let x = p { if let f = x.first(n) { return f }; p = x.parent }; return nil }
    }
    private final class TreeMaker: NSObject, XMLParserDelegate {
        let root = Node("#root", [:]); var current: Node
        override init() { current = root }
        func parser(_ p: XMLParser, didStartElement e: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
            let n = Node(e.split(separator: ":").last.map(String.init) ?? e, a); n.parent = current; current.children.append(n); current = n
        }
        func parser(_ p: XMLParser, didEndElement e: String, namespaceURI: String?, qualifiedName: String?) { current = current.parent ?? root }
        func parser(_ p: XMLParser, foundCharacters s: String) { current.text += s }
    }
    /// PT1H2M3.5S in seconds.
    private static func seconds(_ s: String?) -> Double {
        guard let s = s?.uppercased(), s.hasPrefix("P") else { return 0 }
        var total = 0.0, number = "", time = false
        for c in s.dropFirst() {
            if c == "T" { time = true; continue }
            if c.isNumber || c == "." { number.append(c); continue }
            let v = Double(number) ?? 0; number = ""
            switch c { case "D": total += v * 86400; case "H": total += v * 3600; case "M": total += time ? v * 60 : v * 2592000; case "S": total += v; default: break }
        }
        return total
    }
    private static func fill(_ template: String, _ id: String, _ bandwidth: String, number: Int, time: Int) -> String {
        var r = template.replacingOccurrences(of: "$RepresentationID$", with: id).replacingOccurrences(of: "$Bandwidth$", with: bandwidth).replacingOccurrences(of: "$$", with: "$")
        for (name, value) in [("Number", number), ("Time", time)] {
            while let a = r.range(of: "$" + name) {
                guard let b = r[a.upperBound...].firstIndex(of: "$") else { break }
                let format = String(r[a.upperBound..<b])
                var v = String(value)
                if format.hasPrefix("%0"), let w = Int(format.dropFirst(2).dropLast()) { v = String(repeating: "0", count: max(0, w - v.count)) + v }
                r.replaceSubrange(a.lowerBound...b, with: v)
            }
        }
        return r
    }

    private static func dash(_ text: String, _ source: URL, _ o: Options, _ work: URL, _ out: URL) throws {
        let parser = XMLParser(data: Data(text.utf8)), maker = TreeMaker()
        parser.delegate = maker
        guard parser.parse(), let mpd = maker.root.first("MPD") else { throw Failure("The MPD manifest could not be read: " + (parser.parserError?.localizedDescription ?? "")) }
        guard let period = mpd.first("Period") else { throw Failure("The MPD manifest has no Period.") }
        if mpd.attributes["type"] == "dynamic" { throw Failure("Live DASH streams cannot be saved.") }
        let total = seconds(period.attributes["duration"] ?? mpd.attributes["mediaPresentationDuration"])
        func base(_ n: Node) -> URL {
            var chain = [String](); var p: Node? = n
            while let x = p { if let b = x.first("BaseURL")?.text.trimmingCharacters(in: .whitespacesAndNewlines), !b.isEmpty { chain.insert(b, at: 0) }; p = x.parent }
            var u = source
            for b in chain { u = URL(string: b, relativeTo: u)?.absoluteURL ?? u }
            return u
        }
        var tracks = [URL]()
        for kind in ["video", "audio"] {
            let sets = period.all("AdaptationSet").filter { s in
                let t = (s.attributes["contentType"] ?? s.attributes["mimeType"] ?? s.all("Representation").first?.attributes["mimeType"] ?? "").lowercased()
                return t.hasPrefix(kind)
            }
            let all = sets.flatMap { s in s.all("Representation") }
            // VP9, AV1 and Opus do not play on every iPhone: taken only when there is nothing else.
            let plays = all.filter { r in
                let codec = (r.attributes["codecs"] ?? r.parent?.attributes["codecs"] ?? "").lowercased()
                return !["vp8", "vp9", "vp08", "vp09", "av01", "opus", "vorbis"].contains { codec.hasPrefix($0) }
            }
            let reps = plays.isEmpty ? all : plays
            guard let rep = reps.max(by: { (Int($0.attributes["bandwidth"] ?? "0") ?? 0) < (Int($1.attributes["bandwidth"] ?? "0") ?? 0) }) else { continue }
            if rep.inherited("ContentProtection") != nil || rep.parent?.first("ContentProtection") != nil { throw Failure("This stream is protected with DRM, which cannot be saved.") }
            let id = rep.attributes["id"] ?? "", bw = rep.attributes["bandwidth"] ?? "0"
            let at = base(rep)
            var list = [(URL, String?)]()
            if let t = rep.inherited("SegmentTemplate") {
                let scale = Double(t.attributes["timescale"] ?? "1") ?? 1
                var number = Int(t.attributes["startNumber"] ?? "1") ?? 1
                if let i = t.attributes["initialization"], let u = URL(string: fill(i, id, bw, number: 0, time: 0), relativeTo: at) { list.append((u.absoluteURL, nil)) }
                let media = t.attributes["media"] ?? ""
                if let timeline = t.first("SegmentTimeline") {
                    var time = 0
                    for s in timeline.all("S") {
                        if let st = s.attributes["t"], let v = Int(st) { time = v }
                        let d = Int(s.attributes["d"] ?? "0") ?? 0
                        var repeats = Int(s.attributes["r"] ?? "0") ?? 0
                        if repeats < 0 { repeats = d > 0 ? Int(ceil((total * scale - Double(time)) / Double(d))) - 1 : 0 }
                        for _ in 0...max(0, repeats) {
                            if let u = URL(string: fill(media, id, bw, number: number, time: time), relativeTo: at) { list.append((u.absoluteURL, nil)) }
                            time += d; number += 1
                        }
                    }
                } else {
                    let d = Double(t.attributes["duration"] ?? "0") ?? 0
                    let count = d > 0 ? Int(ceil(total * scale / d)) : 0
                    for k in 0..<count { if let u = URL(string: fill(media, id, bw, number: number + k, time: Int(Double(k) * d)), relativeTo: at) { list.append((u.absoluteURL, nil)) } }
                }
            } else if let l = rep.inherited("SegmentList") {
                if let i = l.first("Initialization") {
                    let u = i.attributes["sourceURL"].flatMap { URL(string: $0, relativeTo: at)?.absoluteURL } ?? at
                    list.append((u, i.attributes["range"]))
                }
                for s in l.all("SegmentURL") {
                    let u = s.attributes["media"].flatMap { URL(string: $0, relativeTo: at)?.absoluteURL } ?? at
                    list.append((u, s.attributes["mediaRange"]))
                }
            } else {
                // One file for the whole track (SegmentBase).
                list.append((at, nil))
            }
            if list.isEmpty { continue }
            o.log("[dashsegments] Total fragments: " + String(list.count) + " (" + kind + ", " + bw + " bit/s)")
            let file = work.appendingPathComponent(kind + ".m4s")
            FileManager.default.createFile(atPath: file.path, contents: nil)
            let h = try FileHandle(forWritingTo: file)
            try pieces(list, o, kind) { _, d in h.write(d) }
            try? h.close()
            tracks.append(file)
        }
        if tracks.isEmpty { throw Failure("The MPD manifest has no video or audio.") }
        try finish(tracks, o, work, out)
    }

    // ---- into one MP4 ----

    /// The tracks into one MP4 without re-encoding; one track that is already MP4 is moved as it is if that fails.
    // ---- room on the phone ----

    /// The working folders of downloads running now.
    private static var working = Set<String>()
    private static let workingLock = NSLock()
    private static func using(_ folder: URL, _ on: Bool) {
        workingLock.lock(); if on { working.insert(folder.path) } else { working.remove(folder.path) }; workingLock.unlock()
    }
    /// Removes the working folders (.part-...) that a download stopped by iOS, a crash or a full phone left behind:
    /// each can hold a whole movie.
    static func clean(_ extra: [URL]) {
        var folders = extra
        if let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first { folders.append(d) }
        folders.append(URL(fileURLWithPath: NSTemporaryDirectory()))
        workingLock.lock(); let busy = working; workingLock.unlock()
        for folder in Set(folders.map { $0.standardizedFileURL }) {
            for name in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasPrefix(".part-") {
                let item = folder.appendingPathComponent(name)
                if !busy.contains(item.path) { try? FileManager.default.removeItem(at: item) }
            }
        }
    }
    /// The bytes free for the app on the phone.
    static func free(_ at: URL) -> Int64? {
        #if os(iOS)
        if let v = try? at.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage { return v }
        #endif
        if let v = try? at.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity { return Int64(v) }
        return nil
    }
    static func size(_ u: URL) -> Int64 { return Int64((try? u.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
    static func megabytes(_ n: Int64) -> String { return String(max(1, n / 1_000_000)) + " MB" }

    static func finish(_ tracks: [URL], _ o: Options, _ work: URL, _ out: URL) throws {
        o.log("[Merger] Merging formats into \"" + out.path + "\"")
        // Putting video and audio together writes a new file as big as both: check there is room first.
        if tracks.count > 1 {
            let needed = tracks.reduce(Int64(0)) { $0 + size($1) } + 50_000_000
            if let have = free(out.deletingLastPathComponent()), have < needed {
                throw Failure("The phone is too full to save the video: it needs about " + megabytes(needed - have) + " more free space. Free some space (Settings, General, iPhone Storage) and try again.")
            }
        }
        try? FileManager.default.removeItem(at: out)
        do { try merge(tracks, out) }
        catch {
            if tracks.count == 1, FileManager.default.fileExists(atPath: tracks[0].path) { try FileManager.default.moveItem(at: tracks[0], to: out); CSMp4Tag.fix(out); return }
            throw error
        }
    }
    static func merge(_ tracks: [URL], _ out: URL) throws {
        let total = tracks.reduce(Int64(0)) { $0 + size($1) }
        let mix = AVMutableComposition()
        for t in tracks {
            // A fragmented MP4 needs the .mp4 name for AVFoundation to read it.
            var file = t
            if t.pathExtension != "mp4" { file = t.deletingPathExtension().appendingPathExtension("mp4"); try? FileManager.default.removeItem(at: file); try FileManager.default.moveItem(at: t, to: file) }
            CSMp4Tag.fix(file)
            let asset = AVURLAsset(url: file)
            let range = CMTimeRange(start: .zero, duration: asset.duration)
            for source in asset.tracks where source.mediaType == .video || source.mediaType == .audio {
                guard let target = mix.addMutableTrack(withMediaType: source.mediaType, preferredTrackID: kCMPersistentTrackID_Invalid) else { continue }
                try target.insertTimeRange(range, of: source, at: .zero)
                target.preferredTransform = source.preferredTransform
            }
        }
        if mix.tracks.isEmpty { throw Failure("The downloaded stream has no video or audio that this phone can read.") }
        // iOS stops an export when the app goes to the background ("Operation Interrupted"): then it waits until
        // the app is back and tries again, so the download is not lost.
        for attempt in 1...5 {
            try? FileManager.default.removeItem(at: out)
            guard let export = AVAssetExportSession(asset: mix, presetName: AVAssetExportPresetPassthrough) else { throw Failure("The video could not be saved as MP4.") }
            export.outputURL = out
            export.outputFileType = .mp4
            export.shouldOptimizeForNetworkUse = true
            let done = DispatchSemaphore(value: 0)
            export.exportAsynchronously { done.signal() }
            done.wait()
            if export.status == .completed { return }
            let e = export.error as NSError?
            if e?.domain == AVFoundationErrorDomain && e?.code == -11807 {  // AVError.diskFull
                throw Failure("The phone is too full to save the video (it needs about " + megabytes(total) + " free while saving). Free some space (Settings, General, iPhone Storage) and try again.")
            }
            let interrupted = e?.domain == AVFoundationErrorDomain && e?.code == -11847  // AVError.operationInterrupted (iOS only by name)
            if !interrupted || attempt == 5 { throw Failure("The video could not be saved as MP4: " + (e?.localizedDescription ?? "unknown error")) }
            waitUntilActive()
        }
    }
}

//## CSMp4Tag
/// HEVC video in an MP4 is marked hev1 or hvc1. The video is the same, but Apple only plays hvc1.
/// This changes the mark in the file (4 bytes), as ffmpeg does with -tag:v hvc1.
enum CSMp4Tag {
    /// Gives back how many marks were changed.
    @discardableResult static func fix(_ file: URL) -> Int {
        guard let h = try? FileHandle(forUpdating: file) else { return 0 }
        defer { try? h.close() }
        guard let end = try? h.seekToEnd() else { return 0 }
        var at: UInt64 = 0, changed = 0
        // The boxes of the file: only the header (moov) is read, never the video itself.
        while at + 8 <= end {
            guard (try? h.seek(toOffset: at)) != nil, let head = try? h.read(upToCount: 16), head.count >= 8 else { break }
            let b = [UInt8](head)
            var size = number(b, 0, 4)
            if size == 1 { if b.count < 16 { break }; size = number(b, 8, 8) } else if size == 0 { size = end - at }
            if size < 8 || size > end - at { break }
            if name(b, 4) == "moov", size < 200_000_000 {
                guard (try? h.seek(toOffset: at)) != nil, let d = try? h.read(upToCount: Int(size)) else { break }
                for (place, tag) in marks([UInt8](d)) {
                    if (try? h.seek(toOffset: at + UInt64(place))) != nil, (try? h.write(contentsOf: Data(tag.utf8))) != nil { changed += 1 }
                }
            }
            at += size
        }
        return changed
    }
    private static func number(_ b: [UInt8], _ at: Int, _ count: Int) -> UInt64 { return b[at..<(at + count)].reduce(UInt64(0)) { ($0 & 0x00FF_FFFF_FFFF_FFFF) << 8 | UInt64($1) } }
    private static func name(_ b: [UInt8], _ at: Int) -> String { return String(decoding: b[at..<(at + 4)], as: UTF8.self) }
    /// Where the marks are in a moov box, and what they should be.
    static func marks(_ b: [UInt8]) -> [(Int, String)] {
        var found = [(Int, String)]()
        func boxes(_ from: Int, _ to: Int, _ each: (String, Int, Int) -> Void) {
            var i = from
            while i + 8 <= to {
                var size = Int(truncatingIfNeeded: number(b, i, 4)), header = 8
                if size == 1, i + 16 <= to { size = Int(truncatingIfNeeded: number(b, i + 8, 8)); header = 16 } else if size == 0 { size = to - i }
                if size < header || size > to - i { return }
                each(name(b, i + 4), i, header)
                i += size
            }
        }
        func length(_ i: Int, _ to: Int) -> Int { let n = Int(truncatingIfNeeded: number(b, i, 4)); return n == 0 ? to : n == 1 ? i + Int(truncatingIfNeeded: number(b, i + 8, 8)) : i + n }
        func inside(_ from: Int, _ to: Int) {
            boxes(from, to) { kind, i, header in
                let stop = Swift.min(to, length(i, to))
                if ["moov", "trak", "mdia", "minf", "stbl"].contains(kind) { inside(i + header, stop) }
                // stsd: 8 bytes, then the kinds of video or sound in the track.
                if kind == "stsd" {
                    boxes(i + header + 8, stop) { entry, e, _ in
                        if entry == "hev1" { found.append((e + 4, "hvc1")) }
                        if entry == "dvhe" { found.append((e + 4, "dvh1")) }
                    }
                }
            }
        }
        inside(0, b.count)
        return found
    }
}

//## CSTSRemux imports=AVFoundation
/// MPEG-TS (H.264 or HEVC video, AAC audio) into an MP4 file without re-encoding, a piece at a time.
final class CSTSRemux {
    private let writer: AVAssetWriter
    private var video: AVAssetWriterInput?, audio: AVAssetWriterInput?
    private var videoFormat: CMFormatDescription?, audioFormat: CMFormatDescription?
    private var started = false
    private var pmt = -1, videoPid = -1, audioPid = -1, hevc = false
    private var pes = [Int: [UInt8]]()
    private var waiting = [(isVideo: Bool, data: [UInt8], pts: Int64, dts: Int64, key: Bool)]()
    private var parameterSets = [Int: [UInt8]]()
    private var audioConfig: (objectType: Int, rateIndex: Int, channels: Int)?
    private var firstTime: Int64?

    init(_ file: URL) throws {
        try? FileManager.default.removeItem(at: file)
        writer = try AVAssetWriter(outputURL: file, fileType: .mp4)
    }

    /// One piece of the stream.
    func add(_ d: Data) throws {
        let b = [UInt8](d)
        var i = 0
        while i + 188 <= b.count {
            if b[i] != 0x47 { i += 1; continue }
            packet(Array(b[i..<i + 188]))
            i += 188
        }
        try flush(false)
    }
    func finish() throws {
        for pid in Array(pes.keys) { if let p = pes[pid], !p.isEmpty { complete(pid, p) } }
        pes = [:]
        try flush(true)
        guard started else { throw CSMediaDownload.Failure("The stream has no H.264, HEVC or AAC that can be saved as MP4.") }
        video?.markAsFinished(); audio?.markAsFinished()
        let done = DispatchSemaphore(value: 0)
        writer.finishWriting { done.signal() }
        done.wait()
        if writer.status != .completed { throw CSMediaDownload.Failure("The video could not be saved: " + (writer.error?.localizedDescription ?? "unknown error")) }
    }

    private func packet(_ p: [UInt8]) {
        let start = p[1] & 0x40 != 0
        let pid = Int(p[1] & 0x1F) << 8 | Int(p[2])
        let field = (p[3] >> 4) & 3
        var at = 4
        if field == 2 || field == 3 { at += 1 + Int(p[4]) }
        if field == 1 || field == 3, at < 188 {} else { return }
        let payload = Array(p[at...])
        if pid == 0 {
            // Program Association Table: where the Program Map Table is.
            let s = start ? 1 + Int(payload[0]) : 0
            if s + 12 <= payload.count { pmt = Int(payload[s + 10] & 0x1F) << 8 | Int(payload[s + 11]) }
            return
        }
        if pid == pmt {
            let s = start ? 1 + Int(payload[0]) : 0
            guard s + 12 <= payload.count else { return }
            let length = Int(payload[s + 1] & 0x0F) << 8 | Int(payload[s + 2])
            let info = Int(payload[s + 10] & 0x0F) << 8 | Int(payload[s + 11])
            var k = s + 12 + info
            let end = min(payload.count, s + 3 + length - 4)
            while k + 5 <= end {
                let type = payload[k], epid = Int(payload[k + 1] & 0x1F) << 8 | Int(payload[k + 2])
                let es = Int(payload[k + 3] & 0x0F) << 8 | Int(payload[k + 4])
                if (type == 0x1B || type == 0x24) && videoPid < 0 { videoPid = epid; hevc = type == 0x24 }
                if type == 0x0F && audioPid < 0 { audioPid = epid }
                k += 5 + es
            }
            return
        }
        guard pid == videoPid || pid == audioPid else { return }
        if start, let old = pes[pid], !old.isEmpty { complete(pid, old); pes[pid] = [] }
        if start || pes[pid] != nil { pes[pid, default: []] += payload }
    }

    private static func time(_ b: [UInt8], _ i: Int) -> Int64 {
        return Int64(b[i] & 0x0E) << 29 | Int64(b[i + 1]) << 22 | Int64(b[i + 2] & 0xFE) << 14 | Int64(b[i + 3]) << 7 | Int64(b[i + 4]) >> 1
    }

    /// A whole PES packet: one picture, or several AAC frames.
    private func complete(_ pid: Int, _ b: [UInt8]) {
        guard b.count > 9, b[0] == 0, b[1] == 0, b[2] == 1 else { return }
        let flags = b[7], headerLength = Int(b[8])
        guard flags & 0x80 != 0, 9 + headerLength <= b.count else { return }
        let pts = CSTSRemux.time(b, 9)
        let dts = flags & 0x40 != 0 ? CSTSRemux.time(b, 14) : pts
        let body = Array(b[(9 + headerLength)...])
        if pid == videoPid { picture(body, pts, dts) } else { frames(body, pts) }
    }

    private func picture(_ body: [UInt8], _ pts: Int64, _ dts: Int64) {
        // Annex B start codes into 4-byte lengths; parameter sets go to the format.
        var units = [[UInt8]](), i = 0, begin = -1
        while i + 3 <= body.count {
            if body[i] == 0 && body[i + 1] == 0 && (body[i + 2] == 1 || (i + 3 < body.count && body[i + 2] == 0 && body[i + 3] == 1)) {
                if begin >= 0 { var u = Array(body[begin..<i]); while u.last == 0 { u.removeLast() }; units.append(u) }
                i += body[i + 2] == 1 ? 3 : 4
                begin = i
            } else { i += 1 }
        }
        if begin >= 0 && begin < body.count { units.append(Array(body[begin...])) }
        var sample = [UInt8](), key = false
        for u in units where !u.isEmpty {
            let type = hevc ? Int(u[0] >> 1) & 0x3F : Int(u[0] & 0x1F)
            if hevc {
                if type == 32 || type == 33 || type == 34 { if parameterSets[type] == nil { parameterSets[type] = u }; continue }
                if type == 35 { continue }
                if (16...21).contains(type) { key = true }
            } else {
                if type == 7 || type == 8 { if parameterSets[type] == nil { parameterSets[type] = u }; continue }
                if type == 9 { continue }
                if type == 5 { key = true }
            }
            var n = UInt32(u.count).bigEndian
            withUnsafeBytes(of: &n) { sample += $0 }
            sample += u
        }
        if !sample.isEmpty { waiting.append((true, sample, pts, dts, key)) }
    }

    private func frames(_ body: [UInt8], _ pts: Int64) {
        var i = 0, t = pts
        while i + 7 <= body.count {
            guard body[i] == 0xFF && body[i + 1] & 0xF0 == 0xF0 else { i += 1; continue }
            let protectionAbsent = body[i + 1] & 1 == 1
            let objectType = Int(body[i + 2] >> 6) + 1, rateIndex = Int(body[i + 2] >> 2) & 0x0F
            let channels = Int(body[i + 2] & 1) << 2 | Int(body[i + 3] >> 6)
            let length = Int(body[i + 3] & 3) << 11 | Int(body[i + 4]) << 3 | Int(body[i + 5] >> 5)
            let header = protectionAbsent ? 7 : 9
            guard length > header, i + length <= body.count else { break }
            if audioConfig == nil { audioConfig = (objectType, rateIndex, channels) }
            waiting.append((false, Array(body[(i + header)..<(i + length)]), t, t, true))
            let rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]
            t += Int64(1024 * 90000 / rates[min(rateIndex, rates.count - 1)])
            i += length
        }
    }

    private func formats() throws -> Bool {
        if videoPid >= 0 && videoFormat == nil {
            let sets = hevc ? [parameterSets[32], parameterSets[33], parameterSets[34]] : [parameterSets[7], parameterSets[8]]
            if sets.allSatisfy({ $0 != nil }) {
                let all = sets.map { $0! }
                var f: CMFormatDescription?
                let pointers = all.map { a -> UnsafePointer<UInt8> in let p = UnsafeMutablePointer<UInt8>.allocate(capacity: a.count); p.initialize(from: a, count: a.count); return UnsafePointer(p) }
                defer { for p in pointers { UnsafeMutablePointer(mutating: p).deallocate() } }
                let sizes = all.map { $0.count }
                let status = hevc
                    ? CMVideoFormatDescriptionCreateFromHEVCParameterSets(allocator: kCFAllocatorDefault, parameterSetCount: all.count, parameterSetPointers: pointers, parameterSetSizes: sizes, nalUnitHeaderLength: 4, extensions: nil, formatDescriptionOut: &f)
                    : CMVideoFormatDescriptionCreateFromH264ParameterSets(allocator: kCFAllocatorDefault, parameterSetCount: all.count, parameterSetPointers: pointers, parameterSetSizes: sizes, nalUnitHeaderLength: 4, formatDescriptionOut: &f)
                if status == noErr { videoFormat = f }
            }
        }
        if audioPid >= 0 && audioFormat == nil, let c = audioConfig {
            let rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]
            var asbd = AudioStreamBasicDescription(mSampleRate: Float64(rates[min(c.rateIndex, rates.count - 1)]), mFormatID: kAudioFormatMPEG4AAC, mFormatFlags: UInt32(c.objectType),
                                                   mBytesPerPacket: 0, mFramesPerPacket: 1024, mBytesPerFrame: 0, mChannelsPerFrame: UInt32(max(1, c.channels)), mBitsPerChannel: 0, mReserved: 0)
            let config: [UInt8] = [UInt8(c.objectType << 3 | c.rateIndex >> 1), UInt8((c.rateIndex & 1) << 7 | c.channels << 3)]
            var f: CMAudioFormatDescription?
            let status = config.withUnsafeBytes { CMAudioFormatDescriptionCreate(allocator: kCFAllocatorDefault, asbd: &asbd, layoutSize: 0, layout: nil, magicCookieSize: config.count, magicCookie: $0.baseAddress, extensions: nil, formatDescriptionOut: &f) }
            if status == noErr { audioFormat = f }
        }
        let needVideo = videoPid >= 0, needAudio = audioPid >= 0
        if (needVideo && videoFormat == nil) || (needAudio && audioFormat == nil) { return false }
        if let f = videoFormat { let v = AVAssetWriterInput(mediaType: .video, outputSettings: nil, sourceFormatHint: f); v.expectsMediaDataInRealTime = false; if writer.canAdd(v) { writer.add(v); video = v } }
        if let f = audioFormat { let a = AVAssetWriterInput(mediaType: .audio, outputSettings: nil, sourceFormatHint: f); a.expectsMediaDataInRealTime = false; if writer.canAdd(a) { writer.add(a); audio = a } }
        guard writer.startWriting() else { throw CSMediaDownload.Failure("The video could not be saved: " + (writer.error?.localizedDescription ?? "")) }
        firstTime = waiting.map { $0.dts }.min() ?? 0
        writer.startSession(atSourceTime: .zero)
        started = true
        return true
    }

    /// Hands the waiting samples to the writer, in the order of the stream.
    private func flush(_ last: Bool) throws {
        if !started {
            // The formats need the first parameter sets; with no video or audio at the end, start with what there is.
            if !(try formats()) {
                if !last { return }
                if videoFormat == nil { videoPid = -1 }; if audioFormat == nil { audioPid = -1 }
                if videoPid < 0 && audioPid < 0 { return }
                _ = try formats()
            }
        }
        let zero = firstTime ?? 0
        for s in waiting {
            guard let input = s.isVideo ? video : audio, let format = s.isVideo ? videoFormat : audioFormat else { continue }
            var block: CMBlockBuffer?
            guard CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: s.data.count, blockAllocator: kCFAllocatorDefault,
                                                     customBlockSource: nil, offsetToData: 0, dataLength: s.data.count, flags: 0, blockBufferOut: &block) == noErr, let bb = block else { continue }
            s.data.withUnsafeBytes { _ = CMBlockBufferReplaceDataBytes(with: $0.baseAddress!, blockBuffer: bb, offsetIntoDestination: 0, dataLength: s.data.count) }
            var timing = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: CMTime(value: max(0, s.pts - zero), timescale: 90000),
                                            decodeTimeStamp: s.isVideo ? CMTime(value: max(0, s.dts - zero), timescale: 90000) : .invalid)
            var size = s.data.count
            var sample: CMSampleBuffer?
            guard CMSampleBufferCreateReady(allocator: kCFAllocatorDefault, dataBuffer: bb, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 1,
                                            sampleTimingArray: &timing, sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sample) == noErr, let sb = sample else { continue }
            if s.isVideo && !s.key, let list = CMSampleBufferGetSampleAttachmentsArray(sb, createIfNecessary: true), CFArrayGetCount(list) > 0 {
                let d = unsafeBitCast(CFArrayGetValueAtIndex(list, 0), to: CFMutableDictionary.self)
                CFDictionarySetValue(d, Unmanaged.passUnretained(kCMSampleAttachmentKey_NotSync).toOpaque(), Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
            }
            var tries = 0
            while !input.isReadyForMoreMediaData && tries < 2000 { Thread.sleep(forTimeInterval: 0.005); tries += 1 }
            if !input.append(sb) { throw CSMediaDownload.Failure("The video could not be saved: " + (writer.error?.localizedDescription ?? "")) }
        }
        waiting.removeAll()
    }
}
