// yt-dlp and ffmpeg inside an iPhone app: an app cannot start them, so CSPrograms runs these instead.
// They download an HLS (.m3u8) or DASH (.mpd) stream, or a plain file, and save it as an MP4 without re-encoding:
// fragmented MP4 pieces are joined, MPEG-TS pieces (H.264, HEVC, AAC) are repacked by CSTSRemux and CSMp4Writer,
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
        // One stream that was repacked is a whole MP4 file already: no second copy is needed.
        if tracks.count == 1, video.pathExtension == "mp4" {
            try? FileManager.default.removeItem(at: out)
            try FileManager.default.moveItem(at: video, to: out)
            return
        }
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
        let isTS = initURL == nil && CSTSRemux.start([UInt8](probe.prefix(65536))) != nil
        if isTS {
            let file = work.appendingPathComponent(name + ".mp4")
            let remux = try CSTSRemux(file)
            try pieces(list, o, label) { k, d in try remux.add(try decrypt(d, k)) }
            if !remux.otherSound.isEmpty { o.log("WARNING: The sound of this stream is not AAC, so the video is saved without it.") }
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
            if !interrupted || attempt == 5 {
                var why = "unknown error"
                if let e = e { why = "\(e.localizedDescription) (\(e.domain) \(e.code))" }
                throw Failure("The video could not be saved as MP4: " + why)
            }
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

//## CSTSRemux
/// MPEG-TS (H.264 or HEVC video, AAC audio) into an MP4 file without re-encoding, a piece at a time.
/// It reads the stream itself and leaves the file to CSMp4Writer, so it does not depend on AVAssetWriter, which
/// gives up on a whole movie ("The operation could not be completed") when one time in the stream is not after the last.
final class CSTSRemux {
    private let out: CSMp4Writer
    private var pmt = -1, videoPid = -1, audioPid = -1, hevc = false
    private var pes = [Int: [UInt8]]()
    private var sets = [[UInt8]]()
    private var seenKey = false
    private var cut = [UInt8]()
    private var skip = 0
    /// Kinds of sound in the stream that are not AAC, and so are not in the file.
    private(set) var otherSound = [Int]()

    init(_ file: URL) throws { out = try CSMp4Writer(file) }

    /// Where the packets begin: each is 188 bytes and starts with 0x47. Some servers put other bytes before them.
    static func start(_ b: [UInt8], _ from: Int = 0) -> Int? {
        var i = from
        while i + 188 <= b.count {
            if b[i] == 0x47 && (i + 188 >= b.count || b[i + 188] == 0x47) && (i + 376 >= b.count || b[i + 376] == 0x47) { return i }
            i += 1
        }
        return nil
    }

    /// One piece of the stream.
    func add(_ d: Data) throws {
        let b = [UInt8](d)
        var i = 0
        while i + 188 <= b.count {
            if b[i] != 0x47 { guard let next = CSTSRemux.start(b, i) else { break }; i = next }
            packet(b, i)
            i += 188
        }
        try out.flush()
    }
    func finish() throws {
        for pid in Array(pes.keys) { if let p = pes[pid], !p.isEmpty { complete(pid, p) } }
        pes = [:]
        try out.flush()
        guard out.hasSamples else { throw CSMediaDownload.Failure("The stream has no H.264, HEVC or AAC that can be saved as MP4.") }
        if videoPid >= 0 && !seenKey { throw CSMediaDownload.Failure("The video in the stream has no picture to start from.") }
        try out.finish()
    }

    private func packet(_ b: [UInt8], _ from: Int) {
        let end = from + 188
        let start = b[from + 1] & 0x40 != 0
        let pid = Int(b[from + 1] & 0x1F) << 8 | Int(b[from + 2])
        let field = (b[from + 3] >> 4) & 3
        var at = from + 4
        if field == 2 || field == 3 { at += 1 + Int(b[from + 4]) }
        guard field == 1 || field == 3, at < end else { return }
        if pid == 0 || pid == pmt {
            guard start else { return }
            let s = at + 1 + Int(b[at])
            guard s + 12 <= end else { return }
            // Program Association Table: where the Program Map Table is.
            if pid == 0 { if b[s] == 0 { pmt = Int(b[s + 10] & 0x1F) << 8 | Int(b[s + 11]) }; return }
            guard b[s] == 2 else { return }
            let length = Int(b[s + 1] & 0x0F) << 8 | Int(b[s + 2])
            var k = s + 12 + (Int(b[s + 10] & 0x0F) << 8 | Int(b[s + 11]))
            let stop = min(end, s + 3 + length - 4)
            var video = -1, audio = -1, isHevc = false, other = [Int]()
            while k + 5 <= stop {
                let type = Int(b[k]), epid = Int(b[k + 1] & 0x1F) << 8 | Int(b[k + 2])
                if (type == 0x1B || type == 0x24) && video < 0 { video = epid; isHevc = type == 0x24 }
                else if type == 0x0F { if audio < 0 { audio = epid } }
                else if [0x03, 0x04, 0x11, 0x81, 0x87].contains(type) { other.append(type) }
                k += 5 + (Int(b[k + 3] & 0x0F) << 8 | Int(b[k + 4]))
            }
            // After a join the same video can go on under another number.
            if video >= 0 && video != videoPid && (videoPid < 0 || isHevc == hevc) { move(videoPid); videoPid = video; hevc = isHevc }
            if audio >= 0 && audio != audioPid { move(audioPid); audioPid = audio }
            if audioPid < 0 { otherSound = other }
            return
        }
        guard pid == videoPid || pid == audioPid else { return }
        if start {
            if let old = pes[pid], !old.isEmpty { complete(pid, old) }
            pes[pid] = Array(b[at..<end])
        } else if pes[pid] != nil { pes[pid]!.append(contentsOf: b[at..<end]) }
    }
    private func move(_ pid: Int) { if let old = pes.removeValue(forKey: pid), !old.isEmpty { complete(pid, old) } }

    private static func time(_ b: [UInt8], _ i: Int) -> Int64 {
        return Int64(b[i] & 0x0E) << 29 | Int64(b[i + 1]) << 22 | Int64(b[i + 2] & 0xFE) << 14 | Int64(b[i + 3]) << 7 | Int64(b[i + 4]) >> 1
    }

    /// A whole PES packet: one picture, or several AAC frames.
    private func complete(_ pid: Int, _ b: [UInt8]) {
        guard b.count > 9, b[0] == 0, b[1] == 0, b[2] == 1 else { return }
        let flags = b[7], body = 9 + Int(b[8])
        guard body <= b.count else { return }
        let hasTime = flags & 0x80 != 0 && body >= 14
        // A length that is given is kept to: what follows it is padding.
        let length = Int(b[4]) << 8 | Int(b[5])
        let stop = length > 0 ? min(b.count, 6 + length) : b.count
        guard body < stop else { return }
        if pid == audioPid { frames(Array(b[body..<stop]), hasTime ? CSTSRemux.time(b, 9) : nil); return }
        guard hasTime else { return }
        let pts = CSTSRemux.time(b, 9)
        picture(b, body, stop, pts, flags & 0x40 != 0 && body >= 19 ? CSTSRemux.time(b, 14) : pts)
    }

    private func picture(_ b: [UInt8], _ from: Int, _ to: Int, _ pts: Int64, _ dts: Int64) {
        // Annex B start codes into 4-byte lengths; what the decoder must know first goes to the header of the file.
        var units = [Range<Int>](), i = from, begin = -1
        func close(_ at: Int) { var e = at; while e > begin && b[e - 1] == 0 { e -= 1 }; if begin >= 0 && e > begin { units.append(begin..<e) } }
        while i + 3 <= to {
            if b[i + 2] > 1 { i += 3; continue }
            if b[i] == 0 && b[i + 1] == 0 && b[i + 2] == 1 { close(i); i += 3; begin = i } else { i += 1 }
        }
        close(to)
        var sample = [UInt8](), key = false, pictures = false
        sample.reserveCapacity(to - from + 16)
        for u in units {
            let type = hevc ? Int(b[u.lowerBound] >> 1) & 0x3F : Int(b[u.lowerBound] & 0x1F)
            if type == (hevc ? 35 : 9) { continue }
            if hevc ? (32...34).contains(type) : (type == 7 || type == 8) {
                let set = Array(b[u])
                if sets.contains(set) { continue }
                // Before the first picture they go to the header; a new one later stays with its picture.
                if !seenKey { sets.append(set); continue }
            } else if hevc ? type < 32 : (1...5).contains(type) { pictures = true }
            if hevc ? (16...21).contains(type) : type == 5 { key = true }
            // Open groups: an I picture with its settings before it is also a place to start.
            if !hevc && type == 6 && !key && CSTSRemux.recovery(b, u) { key = true }
            let n = u.count
            sample += [UInt8(n >> 24 & 255), UInt8(n >> 16 & 255), UInt8(n >> 8 & 255), UInt8(n & 255)]
            sample += b[u]
        }
        guard pictures else { return }
        if !seenKey {
            guard key, out.setVideo(hevc: hevc, sets: sets) else { return }
            seenKey = true
        }
        out.video(sample, pts: pts, dts: dts, key: key)
    }
    /// An SEI message that says the picture can be started from.
    private static func recovery(_ b: [UInt8], _ u: Range<Int>) -> Bool {
        var i = u.lowerBound + 1
        while i + 2 < u.upperBound {
            var type = 0, size = 0
            while i < u.upperBound && b[i] == 255 { type += 255; i += 1 }
            if i >= u.upperBound { return false }
            type += Int(b[i]); i += 1
            while i < u.upperBound && b[i] == 255 { size += 255; i += 1 }
            if i >= u.upperBound { return false }
            size += Int(b[i]); i += 1
            if type == 6 { return i < u.upperBound && b[i] & 0x80 != 0 }
            i += size
        }
        return false
    }

    private func frames(_ new: [UInt8], _ pts: Int64?) {
        // The last frame can go on in the next packet.
        let old = cut.count, body = cut + new
        cut = []
        var i = 0, time = pts
        while i + 7 <= body.count {
            let rate = Int(body[i + 2] >> 2) & 0x0F
            let length = Int(body[i + 3] & 3) << 11 | Int(body[i + 4]) << 3 | Int(body[i + 5] >> 5)
            let header = body[i + 1] & 1 == 1 ? 7 : 9
            guard body[i] == 0xFF, body[i + 1] & 0xF6 == 0xF0, rate < 13, length > header else { i += 1; continue }
            // The next frame must begin where this one ends; if not, these bytes only look like a beginning.
            if i + length + 1 < body.count && !(body[i + length] == 0xFF && body[i + length + 1] & 0xF6 == 0xF0) { i += 1; continue }
            if i + length > body.count { break }
            out.setAudio(objectType: Int(body[i + 2] >> 6) + 1, rate: rate, channels: Int(body[i + 2] & 1) << 2 | Int(body[i + 3] >> 6))
            if i >= old, let t = time { skip = out.audioTime(t); time = nil }
            if skip > 0 { skip -= 1 } else { out.audio(body[(i + header)..<(i + length)]) }
            i += length
        }
        if i < body.count { cut = Array(body[i...]); if cut.count > 8192 { cut = [] } }
    }
}

//## CSMp4Writer
/// Writes one video and one AAC track into an MP4 file. The samples go to the file as they come; the header comes last.
final class CSMp4Writer {
    private final class Track {
        var sizes = [UInt32](), steps = [UInt32](), shifts = [Int32](), keys = [UInt32]()
        var chunks = [(at: UInt64, count: UInt32)]()
        /// The time of the first and the last sample, in the time of the stream (1/90000 s) without its jumps.
        var first: Int64 = 0, last: Int64 = 0
        /// The latest time at which a picture is shown.
        var latest: Int64 = 0
        var offset: Int64?
        var seen = false
    }
    private static let rates = [96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350]
    private let handle: FileHandle
    private var at: UInt64 = 0, dataStart: UInt64 = 0
    private var buffer = Data()
    private var lastTrack: Track?
    private let v = Track(), a = Track()
    private var offset: Int64 = 0
    private var videoEntry = [UInt8](), width = 0, height = 0
    private var sound: (objectType: Int, rate: Int, channels: Int)?
    private var ticks: Int64 = 0

    init(_ file: URL) throws {
        try? FileManager.default.removeItem(at: file)
        guard FileManager.default.createFile(atPath: file.path, contents: nil) else { throw CSMediaDownload.Failure("The video could not be saved: " + file.path + " cannot be made.") }
        handle = try FileHandle(forWritingTo: file)
        let head = CSMp4Writer.box("ftyp", Array("isom".utf8) + CSMp4Writer.n32(0x200) + Array("isomiso2mp41".utf8))
        dataStart = UInt64(head.count)
        // mdat with a 64-bit size, filled in at the end.
        buffer.append(contentsOf: head + CSMp4Writer.n32(1) + Array("mdat".utf8) + [UInt8](repeating: 0, count: 8))
        at = UInt64(buffer.count)
    }
    deinit { try? handle.close() }
    var hasSamples: Bool { return !v.sizes.isEmpty || !a.sizes.isEmpty }

    private func write(_ d: Data) throws {
        do { try handle.write(contentsOf: d) }
        catch {
            let e = error as NSError
            let under = (e.userInfo[NSUnderlyingErrorKey] as? NSError) ?? e
            if e.code == 640 || under.code == 28 { throw CSMediaDownload.Failure("The phone is too full to save the video. Free some space (Settings, General, iPhone Storage) and try again.") }
            throw CSMediaDownload.Failure("The video could not be saved: " + e.localizedDescription + " (" + e.domain + " " + String(e.code) + ")")
        }
    }
    func flush() throws {
        if !buffer.isEmpty { try write(buffer); buffer = Data() }
        lastTrack = nil
    }
    private func put(_ t: Track, _ d: ArraySlice<UInt8>) {
        if t === lastTrack { t.chunks[t.chunks.count - 1].count += 1 } else { t.chunks.append((at, 1)); lastTrack = t }
        buffer.append(contentsOf: d)
        at += UInt64(d.count)
        t.sizes.append(UInt32(d.count))
    }

    /// The time of the stream without its jumps: after an advertisement or a join it can begin again anywhere, and it
    /// starts at 0 again after 26 hours. Both tracks jump, but not at the same moment, so each changes over by itself.
    private func steady(_ raw: Int64, _ t: Track) -> Int64 {
        guard t.seen else { t.seen = true; t.offset = offset; return raw + offset }
        func near(_ o: Int64) -> Bool { let d = raw + o - t.last; return d > -90_000 && d < 900_000 }
        if let o = t.offset, near(o) { return raw + o }
        if !near(offset) { offset = t.last + 3000 - raw }
        t.offset = offset
        return raw + offset
    }

    func video(_ sample: [UInt8], pts: Int64, dts: Int64, key: Bool) {
        var shift = pts - dts
        if shift < -(1 << 32) { shift += 1 << 33 } else if shift > 1 << 32 { shift -= 1 << 33 }
        let start = !v.seen
        let wanted = steady(dts, v)
        // Each picture comes after the one before it, whatever the stream says; it is still shown at its own time.
        let time = start ? wanted : max(wanted, v.last + 1)
        if start { v.first = time } else { v.steps.append(UInt32(time - v.last)) }
        v.last = time
        v.shifts.append(Int32(clamping: shift + wanted - time))
        v.latest = start ? wanted + shift : max(v.latest, wanted + shift)
        if key { v.keys.append(UInt32(v.sizes.count + 1)) }
        put(v, sample[...])
    }

    /// The time of the next AAC frame. AAC frames follow each other without a gap, so it only matters when the stream
    /// left something out (then the last frame is made longer) or repeats something: gives back how many frames to skip.
    func audioTime(_ raw: Int64) -> Int {
        guard let s = sound else { return 0 }
        let start = !a.seen
        if !start { a.last = a.first + ticks * 90_000 / Int64(s.rate) }
        let time = steady(raw, a)
        if start { a.first = time; a.last = time; return 0 }
        let off = time - a.last
        if off > 4500, !a.steps.isEmpty { let n = off * Int64(s.rate) / 90_000; a.steps[a.steps.count - 1] += UInt32(n); ticks += n }
        return off < -4500 ? Int(-off * Int64(s.rate) / 90_000 / 1024) : 0
    }
    func audio(_ frame: ArraySlice<UInt8>) {
        guard a.seen else { return }
        a.steps.append(1024)
        ticks += 1024
        put(a, frame)
    }
    func setAudio(objectType: Int, rate: Int, channels: Int) { if sound == nil { sound = (objectType, CSMp4Writer.rates[rate], channels) } }

    // ---- the header ----

    private static func n16(_ n: Int) -> [UInt8] { return [UInt8(n >> 8 & 255), UInt8(n & 255)] }
    private static func n32(_ n: Int) -> [UInt8] { return [UInt8(n >> 24 & 255), UInt8(n >> 16 & 255), UInt8(n >> 8 & 255), UInt8(n & 255)] }
    private static func n64(_ n: UInt64) -> [UInt8] { return (0..<8).map { UInt8(n >> UInt64(56 - 8 * $0) & 255) } }
    private static func box(_ name: String, _ parts: [UInt8]...) -> [UInt8] {
        var r = n32(8 + parts.reduce(0) { $0 + $1.count }) + Array(name.utf8)
        for p in parts { r += p }
        return r
    }
    private static let matrix: [UInt8] = n32(0x10000) + n32(0) + n32(0) + n32(0) + n32(0x10000) + n32(0) + n32(0) + n32(0) + n32(0x40000000)

    func finish() throws {
        try flush()
        let end = at
        // The last picture stays as long as pictures do here.
        let usual = v.sizes.count > 1 ? max(1, (v.last - v.first) / Int64(v.sizes.count - 1)) : 3000
        if !v.sizes.isEmpty { v.steps.append(UInt32(usual)) }
        var tracks = [[UInt8]](), longest = 0
        // Both tracks begin at the first thing seen or heard.
        let videoStart = v.sizes.isEmpty ? Int64.max : v.first + Int64(v.shifts[0]), audioStart = a.sizes.isEmpty ? Int64.max : a.first
        let zero = min(videoStart, audioStart)
        if !v.sizes.isEmpty {
            let length = Int(v.last - v.first + usual), shown = max(1, Int(v.latest - videoStart + usual))
            tracks.append(trak(v, 1, scale: 90_000, length: length, shown: shown, wait: Int(videoStart - zero), from: max(0, Int(v.shifts[0])), entry: videoEntry, isVideo: true))
            longest = max(longest, shown + Int(videoStart - zero))
        }
        if !a.sizes.isEmpty, let s = sound {
            let shown = Int(ticks * 90_000 / Int64(s.rate))
            tracks.append(trak(a, 2, scale: s.rate, length: Int(ticks), shown: shown, wait: Int(audioStart - zero), from: 0, entry: audioEntry(s), isVideo: false))
            longest = max(longest, shown + Int(audioStart - zero))
        }
        let mvhd = CSMp4Writer.box("mvhd", CSMp4Writer.n32(0) + CSMp4Writer.n32(0) + CSMp4Writer.n32(0) + CSMp4Writer.n32(90_000) + CSMp4Writer.n32(longest),
                                   CSMp4Writer.n32(0x10000) + CSMp4Writer.n16(0x100) + [UInt8](repeating: 0, count: 10) + CSMp4Writer.matrix, [UInt8](repeating: 0, count: 24) + CSMp4Writer.n32(3))
        try write(Data(CSMp4Writer.box("moov", mvhd, tracks.flatMap { $0 })))
        do {
            try handle.seek(toOffset: dataStart + 8)
            try handle.write(contentsOf: Data(CSMp4Writer.n64(end - dataStart)))
            try handle.close()
        } catch { throw CSMediaDownload.Failure("The video could not be saved: " + error.localizedDescription) }
    }

    private func trak(_ t: Track, _ id: Int, scale: Int, length: Int, shown: Int, wait: Int, from: Int, entry: [UInt8], isVideo: Bool) -> [UInt8] {
        let n32 = CSMp4Writer.n32, n16 = CSMp4Writer.n16
        func box(_ name: String, _ d: [UInt8]) -> [UInt8] { return CSMp4Writer.box(name, d) }
        let tkhd = box("tkhd", n32(3) + n32(0) + n32(0) + n32(id) + n32(0) + n32(wait + shown) + n32(0) + n32(0) + n32(0) + n16(isVideo ? 0 : 0x100) + n16(0)
                       + CSMp4Writer.matrix + n32(isVideo ? width << 16 : 0) + n32(isVideo ? height << 16 : 0))
        var edits = [[UInt8]]()
        if wait > 0 { edits.append(n32(wait) + n32(0xFFFF_FFFF) + n32(0x10000)) }
        edits.append(n32(shown) + n32(from) + n32(0x10000))
        let edts = box("edts", box("elst", n32(0) + n32(edits.count) + edits.flatMap { $0 }))
        let mdhd = box("mdhd", n32(0) + n32(0) + n32(0) + n32(scale) + n32(length) + n16(0x55C4) + n16(0))
        let hdlr = box("hdlr", n32(0) + n32(0) + Array((isVideo ? "vide" : "soun").utf8) + [UInt8](repeating: 0, count: 12) + Array((isVideo ? "Video" : "Sound").utf8) + [0])
        let media = isVideo ? box("vmhd", n32(1) + n32(0) + n32(0)) : box("smhd", n32(0) + n32(0))
        let dinf = box("dinf", box("dref", n32(0) + n32(1) + box("url ", n32(1))))
        var stbl = box("stsd", n32(0) + n32(1) + entry)
        // Runs of the same value.
        func runs<T: Equatable>(_ all: [T], _ bytes: (T) -> [UInt8]) -> [UInt8] {
            var r = [UInt8](), count = 0, i = 0
            while i < all.count { var j = i; while j < all.count && all[j] == all[i] { j += 1 }; r += n32(j - i) + bytes(all[i]); count += 1; i = j }
            return n32(count) + r
        }
        stbl += box("stts", n32(0) + runs(t.steps) { n32(Int($0)) })
        if isVideo {
            // Version 1 also has times before the decoding time, which only a stream with broken times needs.
            if t.shifts.contains(where: { $0 != 0 }) { stbl += box("ctts", n32(t.shifts.contains { $0 < 0 } ? 0x0100_0000 : 0) + runs(t.shifts) { n32(Int($0)) }) }
            if t.keys.count < t.sizes.count { stbl += box("stss", n32(0) + n32(t.keys.count) + t.keys.flatMap { n32(Int($0)) }) }
        }
        var groups = [UInt8](), count = 0, before: UInt32 = 0
        for (i, c) in t.chunks.enumerated() where c.count != before { groups += n32(i + 1) + n32(Int(c.count)) + n32(1); count += 1; before = c.count }
        stbl += box("stsc", n32(0) + n32(count) + groups)
        stbl += box("stsz", n32(0) + n32(0) + n32(t.sizes.count) + t.sizes.flatMap { n32(Int($0)) })
        stbl += box("co64", n32(0) + n32(t.chunks.count) + t.chunks.flatMap { CSMp4Writer.n64($0.at) })
        return box("trak", tkhd + edts + box("mdia", mdhd + hdlr + box("minf", media + dinf + box("stbl", stbl))))
    }

    private func audioEntry(_ s: (objectType: Int, rate: Int, channels: Int)) -> [UInt8] {
        let n32 = CSMp4Writer.n32, n16 = CSMp4Writer.n16
        let index = CSMp4Writer.rates.firstIndex(of: s.rate) ?? 4
        let config: [UInt8] = [UInt8(s.objectType << 3 | index >> 1), UInt8((index & 1) << 7 | s.channels << 3)]
        let total = a.sizes.reduce(0) { $0 + Int($1) }, rate = Int(Int64(total) * 8 * Int64(s.rate) / max(1, ticks))
        let decoder: [UInt8] = [0x04, UInt8(13 + 2 + config.count), 0x40, 0x15, 0, 0, 0] + n32(rate) + n32(rate) + [0x05, UInt8(config.count)] + config
        let es: [UInt8] = [0x03, UInt8(3 + decoder.count + 3)] + n16(2) + [0] + decoder + [0x06, 1, 2]
        return CSMp4Writer.box("mp4a", [UInt8](repeating: 0, count: 6) + n16(1) + n32(0) + n32(0) + n16(s.channels == 0 ? 2 : s.channels == 7 ? 8 : s.channels) + n16(16) + n32(0) + n32(s.rate < 65536 ? s.rate << 16 : 0),
                               CSMp4Writer.box("esds", n32(0) + es))
    }

    /// The description of the video from its parameter sets; false when they are not all there yet.
    func setVideo(hevc: Bool, sets: [[UInt8]]) -> Bool {
        func of(_ type: Int) -> [[UInt8]] { return sets.filter { hevc ? Int($0[0] >> 1) & 0x3F == type : Int($0[0] & 0x1F) == type } }
        let n16 = CSMp4Writer.n16
        func list(_ l: [[UInt8]]) -> [UInt8] { return l.flatMap { n16($0.count) + $0 } }
        var config: [UInt8], shape = [UInt8]()
        if hevc {
            let vps = of(32), sps = of(33), pps = of(34)
            guard !vps.isEmpty, !pps.isEmpty, let s = sps.first, let p = Bits.hevc(s) else { return false }
            (width, height) = (p.width, p.height)
            config = [1] + p.profile + [0xF0, 0, 0xFC, UInt8(0xFC | p.chroma), UInt8(0xF8 | p.luma), UInt8(0xF8 | p.colour), 0, 0, UInt8(p.layers << 3 | p.nested << 2 | 3), 3]
            for (type, l) in [(32, vps), (33, sps), (34, pps)] { config += [UInt8(0x80 | type)] + n16(l.count) + list(l) }
        } else {
            let sps = of(7), pps = of(8)
            guard !pps.isEmpty, let s = sps.first, s.count > 4, let p = Bits.h264(s) else { return false }
            (width, height) = (p.width, p.height)
            config = [1, s[1], s[2], s[3], 0xFF, UInt8(0xE0 | min(31, sps.count))] + list(sps) + [UInt8(min(255, pps.count))] + list(pps)
            if [100, 110, 122, 144, 244].contains(s[1]) { config += [UInt8(0xFC | p.chroma), UInt8(0xF8 | p.luma), UInt8(0xF8 | p.colour), 0] }
            if p.across != p.down { shape = CSMp4Writer.box("pasp", CSMp4Writer.n32(p.across) + CSMp4Writer.n32(p.down)) }
        }
        videoEntry = CSMp4Writer.box(hevc ? "hvc1" : "avc1", [UInt8](repeating: 0, count: 6) + n16(1) + [UInt8](repeating: 0, count: 16) + n16(width) + n16(height),
                                     CSMp4Writer.n32(0x480000) + CSMp4Writer.n32(0x480000) + CSMp4Writer.n32(0) + n16(1) + [UInt8](repeating: 0, count: 32) + n16(24) + n16(0xFFFF),
                                     CSMp4Writer.box(hevc ? "hvcC" : "avcC", config), shape)
        return true
    }

    /// Reads a parameter set bit by bit.
    private struct Bits {
        private let b: [UInt8]
        private var i = 0
        /// Without the 3 that keeps a start code from appearing inside (0 0 3).
        private init(_ unit: [UInt8]) {
            var r = [UInt8](), zeros = 0
            for x in unit { if zeros >= 2 && x == 3 { zeros = 0; continue }; zeros = x == 0 ? zeros + 1 : 0; r.append(x) }
            b = r
        }
        private var over: Bool { return i > b.count * 8 }
        private mutating func u(_ n: Int) -> Int {
            var r = 0
            for _ in 0..<n { let bit = i >> 3 < b.count ? Int(b[i >> 3] >> UInt8(7 - i & 7)) & 1 : 0; r = r << 1 | bit; i += 1 }
            return r
        }
        private mutating func ue() -> Int { var z = 0; while u(1) == 0 && z < 32 && !over { z += 1 }; return (1 << z) - 1 + u(z) }
        private mutating func se() -> Int { let k = ue(); return k & 1 == 1 ? (k + 1) / 2 : -(k / 2) }

        static func h264(_ unit: [UInt8]) -> (width: Int, height: Int, chroma: Int, luma: Int, colour: Int, across: Int, down: Int)? {
            var r = Bits(unit), chroma = 1, luma = 0, colour = 0, planes = 0
            _ = r.u(8)
            let profile = r.u(8)
            _ = r.u(16); _ = r.ue()
            if [100, 110, 122, 244, 44, 83, 86, 118, 128, 138, 139, 134, 135].contains(profile) {
                chroma = r.ue()
                if chroma == 3 { planes = r.u(1) }
                luma = r.ue(); colour = r.ue(); _ = r.u(1)
                if r.u(1) == 1 {
                    for k in 0..<(chroma == 3 ? 12 : 8) where r.u(1) == 1 {
                        var last = 8, next = 8
                        for _ in 0..<(k < 6 ? 16 : 64) { if next != 0 { next = (last + r.se() + 256) % 256 }; if next != 0 { last = next } }
                    }
                }
            }
            _ = r.ue()
            let order = r.ue()
            if order == 0 { _ = r.ue() } else if order == 1 { _ = r.u(1); _ = r.se(); _ = r.se(); let n = r.ue(); if n > 255 { return nil }; for _ in 0..<n { _ = r.se() } }
            _ = r.ue(); _ = r.u(1)
            let w = r.ue() + 1, h = r.ue() + 1, frames = r.u(1)
            if frames == 0 { _ = r.u(1) }
            _ = r.u(1)
            var crop = [0, 0, 0, 0]
            if r.u(1) == 1 { crop = [r.ue(), r.ue(), r.ue(), r.ue()] }
            let kind = planes == 1 ? 0 : chroma
            let x = kind == 1 || kind == 2 ? 2 : 1, y = (kind == 1 ? 2 : 1) * (2 - frames)
            let width = w * 16 - x * (crop[0] + crop[1]), height = h * 16 * (2 - frames) - y * (crop[2] + crop[3])
            var across = 1, down = 1
            if r.u(1) == 1 && r.u(1) == 1 {
                let known = [(1, 1), (1, 1), (12, 11), (10, 11), (16, 11), (40, 33), (24, 11), (20, 11), (32, 11), (80, 33), (18, 11), (15, 11), (64, 33), (160, 99), (4, 3), (3, 2), (2, 1)]
                let k = r.u(8)
                if k == 255 { across = r.u(16); down = r.u(16) } else if k < known.count { (across, down) = known[k] }
                if across == 0 || down == 0 { across = 1; down = 1 }
            }
            guard !r.over, width > 0, height > 0, width < 65536, height < 65536, chroma < 4, luma < 8, colour < 8 else { return nil }
            return (width, height, chroma, luma, colour, across, down)
        }

        static func hevc(_ unit: [UInt8]) -> (width: Int, height: Int, profile: [UInt8], chroma: Int, luma: Int, colour: Int, layers: Int, nested: Int)? {
            var r = Bits(unit)
            guard r.b.count > 16 else { return nil }
            _ = r.u(20)
            let sub = r.u(3), nested = r.u(1), profile = Array(r.b[3..<15])
            _ = r.u(96)
            if sub > 0 {
                var has = [(Int, Int)]()
                for _ in 0..<sub { has.append((r.u(1), r.u(1))) }
                for _ in sub..<8 { _ = r.u(2) }
                for (p, l) in has { if p == 1 { _ = r.u(88) }; if l == 1 { _ = r.u(8) } }
            }
            _ = r.ue()
            let chroma = r.ue()
            var planes = 0
            if chroma == 3 { planes = r.u(1) }
            var width = r.ue(), height = r.ue()
            if r.u(1) == 1 {
                let c = [r.ue(), r.ue(), r.ue(), r.ue()], kind = planes == 1 ? 0 : chroma
                width -= (kind == 1 || kind == 2 ? 2 : 1) * (c[0] + c[1]); height -= (kind == 1 ? 2 : 1) * (c[2] + c[3])
            }
            let luma = r.ue(), colour = r.ue()
            guard !r.over, width > 0, height > 0, width < 65536, height < 65536, chroma < 4, luma < 8, colour < 8 else { return nil }
            return (width, height, profile, chroma, luma, colour, sub + 1, nested)
        }
    }
}
