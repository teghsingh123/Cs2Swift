// WPF windows written in XAML, as PowerShell scripts make them: XamlReader.Load, FindName, Add_Click.
// CSXamlNode keeps the window as objects that the code reads and changes by name; it works everywhere.
// On an iPhone CSXamlView draws it with SwiftUI, and a MediaElement plays with AVPlayer.

//## CSXamlNode
#if canImport(AVFoundation)
import AVFoundation
#endif
#if canImport(Combine)
import Combine
#endif
/// One element of a XAML window: Window, Grid, Button, Slider, MediaElement and so on.
final class CSXamlNode: CSDynamic, CustomStringConvertible {
    let kind: String
    var name = ""
    private(set) var props = [String: Any]()
    private(set) var children = [CSXamlNode]()
    private(set) weak var parent: CSXamlNode?
    private var handlers = [String: [EventHandler]]()
    /// Where the element is on the screen, set when it is drawn.
    var frame = CGRect.zero
    /// The rows and columns of a Grid: "Auto", "*", "2*" or a number.
    var rows = [String](), columns = [String]()
    #if canImport(Combine)
    /// Tells the view of this element, and only that one, to draw again.
    let objectWillChange = ObservableObjectPublisher()
    #endif
    #if canImport(AVFoundation)
    lazy var player = AVPlayer()
    private var watching: NSKeyValueObservation?
    private var ended: NSObjectProtocol?
    /// The place a seek is on its way to: Position gives it at once, as in WPF.
    private var seeking: Double?
    private var time: Double {
        let now = player.currentTime().seconds
        return seeking ?? (now.isFinite ? now : 0)
    }
    private func seek(_ seconds: Double) {
        // A small step is exact; a jump may land up to half a second beside it, which is much faster.
        let near = CMTime(seconds: abs(seconds - time) < 2 ? 0 : 0.5, preferredTimescale: 600)
        seeking = seconds
        player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600), toleranceBefore: near, toleranceAfter: near) { [weak self] _ in
            DispatchQueue.main.async { if let me = self, me.seeking == seconds { me.seeking = nil } }
        }
    }
    private var speed: Float { return Float(props["speedratio"] as? Double ?? 1) }
    /// MediaOpened, MediaFailed and MediaEnded, on the main thread as WPF does.
    private func watch(_ item: AVPlayerItem) {
        watching = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            let status = item.status
            DispatchQueue.main.async {
                if status == .readyToPlay { self?.raise("mediaopened") }
                if status == .failed {
                    let why = item.error?.localizedDescription ?? "The video cannot be played."
                    print("The video cannot be played: " + why)
                    self?.raise("mediafailed", CSXamlArgs(["errorexception": CSOtherException(why)]))
                }
            }
        }
        if let e = ended { NotificationCenter.default.removeObserver(e) }
        ended = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in self?.raise("mediaended") }
    }
    #endif

    init(_ kind: String) {
        self.kind = kind
        switch kind {
        case "Slider": props["maximum"] = 10.0; props["value"] = 0.0
        case "ProgressBar": props["maximum"] = 100.0; props["value"] = 0.0
        case "MediaElement": props["volume"] = 0.5
        default: break
        }
    }
    var description: String { return "System.Windows.Controls." + kind }
    func add(_ child: CSXamlNode) { child.parent = self; children.append(child) }

    static let numbers: Set<String> = ["value", "minimum", "maximum", "volume", "width", "height", "opacity", "fontsize", "smallchange", "largechange", "balance", "speedratio", "left", "top", "maxwidth", "maxheight", "minwidth", "minheight"]
    static let flags: Set<String> = ["isenabled", "ischecked", "ismuted", "isreadonly", "topmost", "isvisible", "showintaskbar", "focusable", "ishittestvisible", "lastchildfill"]

    /// The value kept for a property, made from text when it came from the XAML.
    static func value(_ n: String, _ v: Any?) -> Any? {
        let v = CS.plain(v)
        if numbers.contains(n) {
            if let d = v as? Double { return d }
            if let i = v as? Int { return Double(i) }
            if let f = v as? Float { return Double(f) }
            if let s = v as? String, let d = Double(s.trimmingCharacters(in: .whitespaces)) { return d }
            return v
        }
        if flags.contains(n), let s = v as? String { return s.lowercased() == "true" }
        return v
    }
    func number(_ n: String) -> Double { return props[n] as? Double ?? 0 }
    func text(_ n: String) -> String { return props[n].map { CS.str($0) } ?? "" }
    var isEnabled: Bool { return props["isenabled"] as? Bool ?? true }
    var isVisible: Bool { let v = text("visibility").lowercased(); return v != "collapsed" && v != "hidden" }

    /// The element with this x:Name, here or below.
    func find(_ name: String) -> CSXamlNode? {
        if self.name.lowercased() == name.lowercased() { return self }
        for c in children { if let f = c.find(name) { return f } }
        return nil
    }
    var root: CSXamlNode { return parent?.root ?? self }
    /// Runs the handlers of an event, such as "click".
    func raise(_ event: String, _ args: EventArgs = EventArgs()) {
        do { for h in handlers[event] ?? [] { try h(self, args) } } catch { print(CS.exception(error).message) }
    }
    private func redraw() {
        #if canImport(Combine)
        DispatchQueue.main.async { self.objectWillChange.send() }
        #endif
    }

    // ---- touch, as the mouse of WPF ----

    // Kept by the window, for all that is in it.
    private weak var touched: CSXamlNode?
    private weak var captured: CSXamlNode?
    private var start = CGPoint.zero, finger: CGPoint?, hovered = false, appeared = 0, pressed = 0, lastDown = Date.distantPast, lastPlace = CGPoint.zero
    private var parents: [CSXamlNode] { var all = [CSXamlNode](), p = parent; while let x = p { all.append(x); p = x.parent }; return all }
    /// Does the code listen to the mouse on this element?
    var wantsTouch: Bool {
        if ["Button", "ToggleButton", "RepeatButton", "Slider", "TextBox", "PasswordBox", "CheckBox"].contains(kind) { return false }
        return ["mouseleftbuttondown", "mousedown", "mousemove", "mouseleftbuttonup", "mouseup"].contains { !(handlers[$0] ?? []).isEmpty }
    }
    /// Does the window have buttons or such of its own for a video?
    var hasControls: Bool { return wantsTouch || ["Button", "ToggleButton", "RepeatButton", "Slider"].contains(kind) || children.contains { $0.hasControls } }
    private func bubble(_ events: [String], _ args: CSXamlArgs) {
        for n in [self] + parents { for e in events where !args.handled { n.raise(e, args) } }
    }
    /// The finger is at p; it went down at from.
    func touch(_ p: CGPoint, from: CGPoint) {
        let top = root
        let args = CSXamlArgs(["leftbutton": "Pressed", "changedbutton": "Left", "originalsource": self, "source": self], at: p)
        top.finger = p
        if top.touched === self && top.start == from {
            if !top.hovered { bubble(["mousemove"], args) }
            return
        }
        top.touched = self
        top.start = from
        // There is no pointer to move first. A touch that makes something appear, such as controls that were hidden,
        // counts as moving the mouse only, as web pages do it on a phone; the next touch is the click.
        let before = top.appeared
        for n in parents.reversed() { n.raise("mousemove", args) }
        top.hovered = top.appeared != before
        if top.hovered { return }
        raise("mousemove", args)
        let now = Date()
        let near = abs(p.x - top.lastPlace.x) < 40 && abs(p.y - top.lastPlace.y) < 40
        top.pressed = near && now.timeIntervalSince(top.lastDown) < 0.35 ? top.pressed + 1 : 1
        top.lastDown = now
        top.lastPlace = p
        args.values["clickcount"] = top.pressed
        bubble(["mouseleftbuttondown", "mousedown"], args)
    }
    func touchEnded(_ p: CGPoint) {
        let top = root
        top.finger = p
        if !top.hovered { bubble(["mouseleftbuttonup", "mouseup"], CSXamlArgs(["leftbutton": "Released", "changedbutton": "Left", "originalsource": self, "source": self], at: p)) }
        top.touched = nil
        top.captured = nil
        top.finger = nil
        top.hovered = false
    }
    /// A button was tapped: the mouse moved there, then clicked.
    func click() {
        let top = root
        top.pressed += 1
        let p = CGPoint(x: frame.midX + CGFloat(top.pressed % 2) / 2, y: frame.midY)
        top.finger = p
        for n in parents.reversed() { n.raise("mousemove", CSXamlArgs([:], at: p)) }
        top.finger = nil
        raise("click")
    }

    // ---- for drawing ----

    /// A property of this element or the nearest one around it that has it, as Foreground and FontSize work in WPF.
    func inherited(_ n: String) -> Any? { return props[n] ?? parent?.inherited(n) }
    /// Margin and the like: "4", "8,4" or "left,top,right,bottom".
    func edges(_ n: String) -> (left: Double, top: Double, right: Double, bottom: Double) {
        let v = text(n).split(whereSeparator: { $0 == "," || $0 == " " }).compactMap { Double($0) }
        switch v.count {
        case 1: return (v[0], v[0], v[0], v[0])
        case 2: return (v[0], v[1], v[0], v[1])
        case 4: return (v[0], v[1], v[2], v[3])
        default: return (0, 0, 0, 0)
        }
    }
    var slot: CSXamlSlot {
        func side(_ n: String, _ known: [String]) -> String { let t = text(n).lowercased(); return known.contains(t) ? t : "stretch" }
        func at(_ n: String, _ none: Int) -> Int { return Int(text(n)) ?? none }
        let dock = text("dockpanel.dock").lowercased()
        return CSXamlSlot(h: side("horizontalalignment", ["left", "center", "right"]), v: side("verticalalignment", ["top", "center", "bottom"]),
                          dock: dock == "" ? "left" : dock, isText: kind == "TextBlock" || kind == "Label",
                          row: at("grid.row", 0), column: at("grid.column", 0), rowSpan: at("grid.rowspan", 1), columnSpan: at("grid.columnspan", 1))
    }

    func csGet(_ n: String) -> Any?? {
        switch n {
        case "name": return .some(name)
        case "children", "items", "inlines": return .some(children.map { $0 as Any })
        case "child": return .some(children.first)
        case "parent": return .some(parent)
        case "content":
            if let c = children.first, props["content"] == nil { return .some(c) }
            return .some(text("content"))
        case "text", "title", "header", "tooltip", "source": return .some(text(n))
        case "isvisible": return .some(isVisible)
        case "isenabled": return .some(isEnabled)
        case "visibility": return .some(props["visibility"] ?? "Visible")
        case "naturalvideowidth", "naturalvideoheight":
            #if canImport(AVFoundation)
            let size = player.currentItem?.presentationSize ?? .zero
            return .some(Int(n == "naturalvideowidth" ? size.width : size.height))
            #else
            return .some(0)
            #endif
        case "hasvideo":
            #if canImport(AVFoundation)
            return .some((player.currentItem?.presentationSize.width ?? 0) > 0)
            #else
            return .some(false)
            #endif
        case "actualwidth": return .some(frame.width > 0 ? Double(frame.width) : number("width"))
        case "actualheight": return .some(frame.height > 0 ? Double(frame.height) : number("height"))
        case "ismousecaptured": return .some(root.captured === self)
        case "ismouseover": return .some(root.finger.map { isVisible && frame.contains($0) } ?? false)
        case "windowstate": return .some(props[n] ?? "Normal")
        case "windowstyle": return .some(props[n] ?? "SingleBorderWindow")
        case "position":
            #if canImport(AVFoundation)
            return .some(TimeSpan(time))
            #else
            return .some(TimeSpan(0))
            #endif
        case "naturalduration":
            #if canImport(AVFoundation)
            let d = player.currentItem?.duration.seconds ?? 0
            return .some(CSDuration(d.isFinite && d > 0 ? d : nil))
            #else
            return .some(CSDuration(nil))
            #endif
        default:
            if let v = props[n] { return .some(v) }
            if CSXamlNode.numbers.contains(n) { return .some(0.0) }
            if CSXamlNode.flags.contains(n) { return .some(false) }
            return nil
        }
    }
    func csSet(_ n: String, _ value: Any?) throws -> Bool {
        let v = CSXamlNode.value(n, value)
        let before = props[n], wasVisible = isVisible
        props[n] = v
        if n == "visibility", !wasVisible, isVisible { root.appeared += 1 }
        switch n {
        case "name": name = CS.str(v)
        case "content", "child":
            if let node = v as? CSXamlNode { props[n] = nil; children = []; add(node) }
        case "value":
            let low = number("minimum"), high = props["maximum"] as? Double ?? low
            if let d = v as? Double { props[n] = Swift.min(Swift.max(d, low), Swift.max(low, high)) }
            if !CS.same(before, props[n]) { raise("valuechanged") }
        case "text": if !CS.same(before, v) { raise("textchanged") }
        case "ischecked": raise(v as? Bool == true ? "checked" : "unchecked")
        #if canImport(AVFoundation)
        case "volume": player.volume = Float(number("volume"))
        case "ismuted": player.isMuted = v as? Bool ?? false
        case "position": if let t = v as? TimeSpan { seek(t.totalSeconds) }
        case "speedratio": if props["isplaying"] as? Bool == true { player.rate = speed }
        case "source":
            let s = CS.str(v)
            if let url = s.contains("://") ? URL(string: s) : URL(fileURLWithPath: s) {
                if url.isFileURL, ["mp4", "m4v", "mov"].contains(url.pathExtension.lowercased()) { CSMp4Tag.fix(url) }
                seeking = nil
                let item = AVPlayerItem(url: url)
                watch(item)
                player.replaceCurrentItem(with: item)
                player.volume = Float(number("volume"))
            }
        #endif
        default: break
        }
        if !CS.same(before, props[n]) || n == "content" || n == "child" { redraw() }
        return true
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        if n.hasPrefix("add_") || n.hasPrefix("remove_") {
            let event = String(n.drop(while: { $0 != "_" }).dropFirst())
            if n.hasPrefix("remove_") { handlers[event] = []; return .some(nil) }
            guard let given = a.first ?? nil else { return .some(nil) }
            if let h = given as? EventHandler { handlers[event, default: []].append(h) }
            else if let h = given as? () throws -> Void { handlers[event, default: []].append { _, _ in try h() } }
            else if let h = given as? (Any?) throws -> Void { handlers[event, default: []].append { s, _ in try h(s) } }
            else { throw InvalidCastException("The handler of " + event + " must be a script block or a function.") }
            return .some(nil)
        }
        switch n {
        case "findname": return .some(find(CS.str(a.first ?? nil)))
        case "raiseevent", "performclick": raise("click"); return .some(nil)
        case "focus", "activate": return .some(true)
        case "capturemouse": root.captured = self; return .some(true)
        case "releasemousecapture": if root.captured === self { root.captured = nil }; return .some(nil)
        case "updatelayout", "invalidatevisual", "measure", "arrange", "dispatcher": return .some(nil)
        #if canImport(AVFoundation)
        case "play":
            #if os(iOS)
            // With sound, also when the switch on the side of the phone is on silent, as video apps do.
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try? AVAudioSession.sharedInstance().setActive(true)
            #endif
            player.play()
            if speed != 1 { player.rate = speed }
            props["isplaying"] = true
            return .some(nil)
        case "pause": player.pause(); props["isplaying"] = false; return .some(nil)
        case "stop": player.pause(); seek(0); props["isplaying"] = false; return .some(nil)
        case "close" where kind == "MediaElement": player.replaceCurrentItem(with: nil); return .some(nil)
        #endif
        case "show": CSXaml.present(self); return .some(nil)
        // As in C#, the code goes on once the window is closed.
        case "showdialog": CSXaml.showDialog(self); return .some(true as Any?)
        case "close", "hide": CSXaml.dismiss(self); return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Name"] + props.keys.sorted().map { $0.prefix(1).uppercased() + $0.dropFirst() } }
}

#if canImport(Combine)
extension CSXamlNode: ObservableObject { }
#endif

//## CSXamlArgs
/// What an event of a XAML window tells: where the mouse is, how many clicks, why a video failed.
final class CSXamlArgs: EventArgs, CSDynamic {
    var values: [String: Any]
    let point: CGPoint
    var handled: Bool { return values["handled"] as? Bool ?? false }
    init(_ values: [String: Any], at point: CGPoint = .zero) { self.values = values; self.point = point; super.init() }
    func csGet(_ n: String) -> Any?? {
        if let v = values[n] { return .some(v) }
        switch n {
        case "handled": return .some(false)
        case "clickcount": return .some(1)
        case "delta": return .some(0)
        default: return nil
        }
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool { values[n] = CS.plain(v); return true }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        guard n == "getposition" else { return nil }
        let from = (CS.plain(a.first ?? nil) as? CSXamlNode)?.frame.origin ?? .zero
        return .some(CGPoint(x: point.x - from.x, y: point.y - from.y))
    }
}

//## CSDuration
/// NaturalDuration of a MediaElement: HasTimeSpan is false until the length is known.
final class CSDuration: CSDynamic, CustomStringConvertible {
    let seconds: Double?
    init(_ seconds: Double?) { self.seconds = seconds }
    var description: String { return seconds == nil ? "Automatic" : CS.str(TimeSpan(seconds!)) }
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "hastimespan": return .some(seconds != nil)
        case "timespan": return .some(TimeSpan(seconds ?? 0))
        default: return CSReflect.get(TimeSpan(seconds ?? 0), n)
        }
    }
}

//## CSXamlSlot
/// How an element wants to be placed in the space it gets.
struct CSXamlSlot: Equatable {
    var h = "stretch", v = "stretch", dock = "left", isText = false
    var row = 0, column = 0, rowSpan = 1, columnSpan = 1
}

//## CSXamlPlaces
/// Where the elements of a panel go, by the rules of WPF. What does not fit beside each other on a phone goes on the next line.
struct CSXamlPlaces {
    let slots: [CSXamlSlot]
    /// Heights and widths of the rows and columns of a Grid: "Auto", "*", "2*" or a number.
    var rows = [String](), columns = [String]()
    /// The size an element takes when it is offered a width and height; nil asks for what it needs.
    let measure: (Int, CGFloat?, CGFloat?) -> CGSize

    /// One element inside the space it gets.
    func fit(_ i: Int, _ r: CGRect) -> CGRect {
        let s = slots[i], w: CGFloat? = s.h == "stretch" ? r.width : nil, h: CGFloat? = s.v == "stretch" ? r.height : nil
        var size = measure(i, w, h)
        if size.width > r.width && w == nil { size = measure(i, r.width, h) }
        size = CGSize(width: Swift.min(size.width, r.width), height: Swift.min(size.height, r.height))
        let x = s.h == "left" || (s.h == "stretch" && s.isText) ? r.minX : s.h == "right" ? r.maxX - size.width : r.midX - size.width / 2
        let y = s.v == "top" || (s.v == "stretch" && s.isText) ? r.minY : s.v == "bottom" ? r.maxY - size.height : r.midY - size.height / 2
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }
    private func ideal(_ i: Int) -> CGSize { return measure(i, nil, nil) }
    private func widest(_ w: CGFloat?) -> CGFloat { return w ?? slots.indices.map { ideal($0).width }.max() ?? 0 }
    /// What an element needs when it is at most this wide.
    private func need(_ i: Int, _ w: CGFloat) -> CGSize {
        if slots[i].h == "stretch" { return measure(i, w, nil) }
        let own = ideal(i)
        return own.width > w ? measure(i, w, nil) : own
    }

    // ---- Grid, Border, Window ----

    /// The sizes of rows or columns: fixed and Auto first, and the rest shared by the ones with a star.
    private func tracks(_ given: [String], _ total: CGFloat?, _ auto: (Int) -> CGFloat) -> [CGFloat] {
        let all = given.isEmpty ? ["*"] : given
        func star(_ t: String) -> CGFloat? { return t.hasSuffix("*") ? CGFloat(Double(t.dropLast()) ?? 1) : nil }
        var sizes = all.enumerated().map { (i, t) -> CGFloat in
            if star(t) != nil { return total == nil ? auto(i) : 0 }
            return Double(t).map { CGFloat($0) } ?? auto(i)
        }
        if let total = total {
            let parts = all.compactMap(star).reduce(0, +), rest = Swift.max(0, total - sizes.reduce(0, +))
            for (i, t) in all.enumerated() { if let s = star(t), parts > 0 { sizes[i] = rest * s / parts } }
        }
        return sizes
    }
    private func range(_ at: Int, _ span: Int, _ count: Int) -> Range<Int> {
        let a = Swift.min(Swift.max(0, at), count - 1)
        return a..<Swift.min(count, a + Swift.max(1, span))
    }
    private func table(_ w: CGFloat?, _ h: CGFloat?) -> (widths: [CGFloat], heights: [CGFloat]) {
        let cols = Swift.max(1, columns.count), lines = Swift.max(1, rows.count)
        let widths = tracks(columns, w) { c in slots.indices.filter { range(slots[$0].column, slots[$0].columnSpan, cols) == c..<(c + 1) }.map { ideal($0).width }.max() ?? 0 }
        let heights = tracks(rows, h) { r in
            slots.indices.filter { range(slots[$0].row, slots[$0].rowSpan, lines) == r..<(r + 1) }
                .map { need($0, widths[range(slots[$0].column, slots[$0].columnSpan, cols)].reduce(0, +)).height }.max() ?? 0
        }
        return (widths, heights)
    }
    func gridSize(_ w: CGFloat?, _ h: CGFloat?) -> CGSize {
        let t = table(w, h)
        return CGSize(width: w ?? t.widths.reduce(0, +), height: h ?? t.heights.reduce(0, +))
    }
    func grid(_ r: CGRect) -> [CGRect] {
        let t = table(r.width, r.height)
        return slots.indices.map { i in
            let c = range(slots[i].column, slots[i].columnSpan, t.widths.count), l = range(slots[i].row, slots[i].rowSpan, t.heights.count)
            return fit(i, CGRect(x: r.minX + t.widths[..<c.lowerBound].reduce(0, +), y: r.minY + t.heights[..<l.lowerBound].reduce(0, +), width: t.widths[c].reduce(0, +), height: t.heights[l].reduce(0, +)))
        }
    }

    // ---- StackPanel, vertical ----

    func column(_ r: CGRect, _ space: CGFloat) -> [CGRect] {
        var y = r.minY
        return slots.indices.map { i in
            let h = need(i, r.width).height
            defer { y += h + space }
            return fit(i, CGRect(x: r.minX, y: y, width: r.width, height: h))
        }
    }
    func columnSize(_ w: CGFloat?, _ space: CGFloat) -> CGSize {
        let width = widest(w)
        return CGSize(width: width, height: slots.indices.reduce(CGFloat(0)) { $0 + need($1, width).height } + space * CGFloat(Swift.max(0, slots.count - 1)))
    }

    // ---- StackPanel, horizontal, and WrapPanel ----

    /// Elements beside each other, in as many lines as it takes.
    private func lines(_ all: [Int], _ width: CGFloat, _ space: CGFloat) -> [[Int]] {
        var found = [[Int]](), line = [Int](), used: CGFloat = 0
        for i in all {
            let w = ideal(i).width
            if !line.isEmpty && used + space + w > width + 0.5 { found.append(line); line = []; used = 0 }
            used += w + (line.isEmpty ? 0 : space)
            line.append(i)
        }
        if !line.isEmpty { found.append(line) }
        return found
    }
    /// Places the lines from the top of r, and gives back how high they are together.
    private func flow(_ all: [[Int]], _ r: CGRect, _ space: CGFloat, right: Bool = false, _ put: (Int, CGRect) -> Void) -> CGFloat {
        var y = r.minY
        for line in all {
            let sizes = line.map { ideal($0) }, tall = sizes.map { $0.height }.max() ?? 0
            let wide = sizes.reduce(CGFloat(0)) { $0 + $1.width } + space * CGFloat(line.count - 1)
            var x = right ? Swift.max(r.minX, r.maxX - wide) : r.minX
            for (i, size) in zip(line, sizes) {
                put(i, fit(i, CGRect(x: x, y: y, width: Swift.min(size.width, r.width), height: tall)))
                x += size.width + space
            }
            y += tall + space
        }
        return all.isEmpty ? 0 : y - space - r.minY
    }
    func row(_ r: CGRect, _ space: CGFloat) -> [CGRect] {
        var all = [CGRect](repeating: r, count: slots.count)
        let found = lines(Array(slots.indices), r.width, space)
        // One line uses the whole height, so that an element can be in the middle or at the bottom of it.
        if found.count == 1 {
            var x = r.minX
            for i in slots.indices { let w = ideal(i).width; all[i] = fit(i, CGRect(x: x, y: r.minY, width: w, height: r.height)); x += w + space }
            return all
        }
        _ = flow(found, r, space) { all[$0] = $1 }
        return all
    }
    func rowSize(_ w: CGFloat?, _ space: CGFloat) -> CGSize {
        let width = w ?? slots.indices.reduce(CGFloat(0)) { $0 + ideal($1).width } + space * CGFloat(Swift.max(0, slots.count - 1))
        return CGSize(width: width, height: flow(lines(Array(slots.indices), width, space), CGRect(x: 0, y: 0, width: width, height: 0), space) { _, _ in })
    }

    // ---- DockPanel ----

    private func isLevel(_ i: Int) -> Bool { return slots[i].dock == "top" || slots[i].dock == "bottom" }
    /// Left and right do not fit beside each other: what is on the right goes on lines below.
    private func twoSides(_ width: CGFloat, _ fill: Bool) -> ([Int], [Int])? {
        if fill || slots.indices.contains(where: isLevel) { return nil }
        if slots.indices.reduce(CGFloat(0), { $0 + ideal($1).width }) <= width + 0.5 { return nil }
        return (slots.indices.filter { slots[$0].dock != "right" }, slots.indices.filter { slots[$0].dock == "right" }.reversed())
    }
    func dockSize(_ w: CGFloat?, _ fill: Bool) -> CGSize {
        if let w = w, let (a, b) = twoSides(w, fill) {
            let r = CGRect(x: 0, y: 0, width: w, height: 0)
            return CGSize(width: w, height: flow(lines(a, w, 0), r, 0) { _, _ in } + flow(lines(b, w, 0), r, 0) { _, _ in })
        }
        var usedW: CGFloat = 0, usedH: CGFloat = 0, wide: CGFloat = 0, tall: CGFloat = 0
        for i in slots.indices {
            var size = ideal(i)
            if let w = w {
                let left = Swift.max(0, w - usedW), all = isLevel(i) || (fill && i == slots.count - 1)
                size = need(i, all ? left : Swift.min(left, size.width))
            }
            if isLevel(i) { wide = Swift.max(wide, usedW + size.width); usedH += size.height }
            else { tall = Swift.max(tall, usedH + size.height); usedW += size.width }
        }
        return CGSize(width: w ?? Swift.max(wide, usedW), height: Swift.max(tall, usedH))
    }
    func dock(_ r: CGRect, _ fill: Bool) -> [CGRect] {
        var all = [CGRect](repeating: r, count: slots.count), rest = r
        if let (a, b) = twoSides(r.width, fill) {
            let h = flow(lines(a, r.width, 0), r, 0) { all[$0] = $1 }
            _ = flow(lines(b, r.width, 0), CGRect(x: r.minX, y: r.minY + h, width: r.width, height: 0), 0, right: true) { all[$0] = $1 }
            return all
        }
        for i in slots.indices {
            if fill && i == slots.count - 1 { all[i] = fit(i, rest); break }
            if isLevel(i) {
                let h = Swift.min(rest.height, need(i, rest.width).height), top = slots[i].dock == "top"
                all[i] = fit(i, CGRect(x: rest.minX, y: top ? rest.minY : rest.maxY - h, width: rest.width, height: h))
                rest = CGRect(x: rest.minX, y: top ? rest.minY + h : rest.minY, width: rest.width, height: rest.height - h)
            } else {
                let w = Swift.min(rest.width, ideal(i).width), left = slots[i].dock != "right"
                all[i] = fit(i, CGRect(x: left ? rest.minX : rest.maxX - w, y: rest.minY, width: w, height: rest.height))
                rest = CGRect(x: left ? rest.minX + w : rest.minX, y: rest.minY, width: rest.width - w, height: rest.height)
            }
        }
        return all
    }
}

//## CSXaml
/// Reads a window written in XAML.
enum CSXaml {
    /// From an XmlDocument, an element of one, or the text of the XAML.
    static func load(_ source: Any?) throws -> Any {
        var element: XmlElement?
        switch CS.plain(source) {
        case let d as XmlDocument: element = d.documentElement
        case let e as XmlElement: element = e
        case let s as String: let d = XmlDocument(); try d.loadXml(s); element = d.documentElement
        default: break
        }
        guard let top = element else { throw CSOtherException("This is not XAML that the app can read.") }
        return node(top, styles(top))
    }
    private static func value(_ e: XmlElement, _ n: String) -> String? { return (e.attributes ?? []).first { $0.name == n }?.value }
    /// <Style TargetType="Button"> without a key: its Setters are the values that every Button starts with.
    private static func styles(_ e: XmlElement) -> [String: [(String, String)]] {
        var all = [String: [(String, String)]]()
        func look(_ e: XmlElement) {
            for c in e.childNodes {
                guard let x = c as? XmlElement else { continue }
                if local(x.name) != "Style" { look(x); continue }
                guard let type = value(x, "TargetType"), value(x, "x:Key") == nil else { continue }
                let kind = local(type.replacingOccurrences(of: "{x:Type", with: "").replacingOccurrences(of: "}", with: "").trimmingCharacters(in: .whitespaces))
                for c in x.childNodes {
                    guard let set = c as? XmlElement, local(set.name) == "Setter", let p = value(set, "Property") else { continue }
                    // A Template draws the element in its own way: then it has no standard look.
                    if p == "Template" { all[kind, default: []].append(("templated", "True")) }
                    else if let v = value(set, "Value") { all[kind, default: []].append((p.lowercased(), v)) }
                }
            }
        }
        look(e)
        return all
    }
    private static func local(_ name: String) -> String { return name.split(separator: ":").last.map(String.init) ?? name }
    private static func node(_ e: XmlElement, _ styles: [String: [(String, String)]]) -> CSXamlNode {
        let n = CSXamlNode(local(e.name))
        for (key, v) in styles[n.kind] ?? [] { _ = try? n.csSet(key, v) }
        for a in e.attributes ?? [] {
            let key = a.name
            if key == "x:Name" || key == "Name" { n.name = a.value ?? ""; continue }
            if key.hasPrefix("xmlns") || key.contains(":") { continue }
            _ = try? n.csSet(key.lowercased(), a.value)
        }
        var words = ""
        for c in e.childNodes {
            if let child = c as? XmlElement {
                // <Grid.RowDefinitions> gives the rows; other property elements are left out.
                let name = local(child.name)
                let sizes = child.childNodes.compactMap { $0 as? XmlElement }
                if name == "Grid.RowDefinitions" { n.rows = sizes.map { value($0, "Height") ?? "*" } }
                if name == "Grid.ColumnDefinitions" { n.columns = sizes.map { value($0, "Width") ?? "*" } }
                if name.contains(".") { continue }
                n.add(node(child, styles))
            } else if c is XmlText || c is XmlCDataSection { words += c.value ?? "" }
        }
        let t = words.trimmingCharacters(in: .whitespacesAndNewlines)
        if t != "" { _ = try? n.csSet(n.kind == "TextBlock" || n.kind == "TextBox" ? "text" : "content", t) }
        return n
    }

    #if canImport(UIKit)
    private static var shown = [ObjectIdentifier: UIViewController]()
    static func present(_ window: CSXamlNode) {
        DispatchQueue.main.async {
            guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
                  var top = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController ?? scene.windows.first?.rootViewController else { return }
            while let p = top.presentedViewController { top = p }
            let screen = UIHostingController(rootView: CSXamlScreen(window: window))
            // The whole screen: a swipe down would close the window while a finger moves over its own controls.
            screen.modalPresentationStyle = .fullScreen
            shown[ObjectIdentifier(window)] = screen
            top.present(screen, animated: true)
        }
    }
    static func dismiss(_ window: CSXamlNode) {
        DispatchQueue.main.async { shown.removeValue(forKey: ObjectIdentifier(window))?.dismiss(animated: true) }
    }
    private static let lock = NSLock()
    private static var waiting = [ObjectIdentifier: DispatchSemaphore]()
    /// The program runs off the main thread, so it can wait here until the window is gone (Close, or Close() in the code).
    static func showDialog(_ window: CSXamlNode) {
        if Thread.isMainThread { present(window); return }
        let done = DispatchSemaphore(value: 0)
        lock.lock(); waiting[ObjectIdentifier(window)] = done; lock.unlock()
        present(window)
        done.wait()
    }
    static func closed(_ window: CSXamlNode) {
        DispatchQueue.main.async { shown.removeValue(forKey: ObjectIdentifier(window)) }
        lock.lock(); let done = waiting.removeValue(forKey: ObjectIdentifier(window)); lock.unlock()
        done?.signal()
    }
    #else
    static func showDialog(_ window: CSXamlNode) { }
    /// Only an iPhone shows the window; elsewhere the program goes on without it.
    static func present(_ window: CSXamlNode) { }
    static func dismiss(_ window: CSXamlNode) { }
    #endif

    private static let icons: [UInt32: String] = [
        0xE768: "play.fill", 0xF5B0: "play.fill", 0xE769: "pause.fill", 0xF8AE: "pause.fill", 0xE71A: "stop.fill", 0xE892: "backward.end.fill", 0xE893: "forward.end.fill", 0xEB9E: "backward.fill",
        0xEB9D: "forward.fill", 0xE767: "speaker.wave.2.fill", 0xE995: "speaker.wave.3.fill", 0xE994: "speaker.wave.2.fill", 0xE993: "speaker.wave.1.fill", 0xE992: "speaker.fill", 0xE74F: "speaker.slash.fill", 0xE198: "speaker.slash.fill",
        0xE740: "arrow.up.left.and.arrow.down.right", 0xE73F: "arrow.down.right.and.arrow.up.left", 0xE718: "pin", 0xE840: "pin.fill", 0xE77A: "pin.slash", 0xE722: "camera", 0xE8EE: "repeat", 0xE8ED: "repeat.1",
        0xE8B1: "shuffle", 0xE711: "xmark", 0xE8BB: "xmark", 0xE713: "gearshape", 0xE721: "magnifyingglass", 0xE74D: "trash", 0xE74E: "square.and.arrow.down", 0xE710: "plus",
        0xE738: "minus", 0xE72C: "arrow.clockwise", 0xE7A7: "arrow.uturn.backward", 0xE7A6: "arrow.uturn.forward", 0xE72B: "chevron.left", 0xE76B: "chevron.left", 0xE72A: "chevron.right", 0xE76C: "chevron.right",
        0xE70D: "chevron.down", 0xE70E: "chevron.up", 0xE74A: "arrow.up", 0xE74B: "arrow.down", 0xE8B7: "folder", 0xE838: "folder", 0xE8A5: "doc", 0xE896: "arrow.down.to.line",
        0xE898: "arrow.up.to.line", 0xE70F: "pencil", 0xE73E: "checkmark", 0xE80F: "house", 0xE946: "info.circle", 0xE897: "questionmark.circle", 0xE7BA: "exclamationmark.triangle", 0xE700: "line.3.horizontal",
        0xE712: "ellipsis", 0xE734: "star", 0xE735: "star.fill", 0xEB51: "heart", 0xEB52: "heart.fill", 0xE8C8: "doc.on.doc", 0xE720: "mic", 0xE77B: "person",
        0xE72E: "lock", 0xE785: "lock.open", 0xE715: "envelope", 0xE787: "calendar", 0xE823: "clock", 0xE714: "video", 0xE8B9: "photo", 0xEC4F: "music.note"
    ]
    /// The icons of Windows (Segoe MDL2 Assets) as the ones of the iPhone: nil when the text is no icon.
    static func symbol(_ text: String) -> String? {
        guard text.unicodeScalars.count == 1, let c = text.unicodeScalars.first, (0xE000...0xF8FF).contains(c.value) else { return nil }
        return icons[c.value] ?? "square.dashed"
    }

    /// A color written in XAML: #RGB, #RRGGBB, #AARRGGBB, or a name such as White.
    static func color(_ text: String) -> (r: Double, g: Double, b: Double, a: Double)? {
        let names: [String: String] = ["black": "000000", "white": "FFFFFF", "red": "FF0000", "green": "008000", "blue": "0000FF", "yellow": "FFFF00", "orange": "FFA500", "gray": "808080", "grey": "808080", "darkgray": "A9A9A9", "lightgray": "D3D3D3", "silver": "C0C0C0", "purple": "800080", "navy": "000080", "teal": "008080", "lime": "00FF00", "cyan": "00FFFF", "magenta": "FF00FF", "pink": "FFC0CB", "brown": "A52A2A", "gold": "FFD700", "transparent": "00000000"]
        var hex = text.trimmingCharacters(in: .whitespaces)
        if let named = names[hex.lowercased()] { hex = named } else if hex.hasPrefix("#") { hex.removeFirst() } else { return nil }
        if hex.count == 3 || hex.count == 4 { hex = hex.map { "\($0)\($0)" }.joined() }
        if hex.count == 6 { hex = "FF" + hex }
        guard hex.count == 8, let v = UInt32(hex, radix: 16) else { return nil }
        return (Double(v >> 16 & 255) / 255, Double(v >> 8 & 255) / 255, Double(v & 255) / 255, Double(v >> 24 & 255) / 255)
    }
}

//## CSXamlScreen
#if canImport(UIKit)
import SwiftUI
import AVKit
/// A XAML window on an iPhone.
struct CSXamlScreen: View {
    @ObservedObject var window: CSXamlNode
    @Environment(\.dismiss) private var close
    private var back: Color { return CSXamlView.color(window.text("background")) ?? Color(.systemBackground) }
    /// A window without a border that is maximized fills the screen, so the bar with Close goes away too.
    private var full: Bool { return window.text("windowstyle").lowercased() == "none" && window.text("windowstate").lowercased() == "maximized" }
    private var isDark: Bool {
        guard let c = CSXaml.color(window.text("background")) else { return false }
        return c.a > 0.5 && c.r * 0.3 + c.g * 0.6 + c.b * 0.1 < 0.5
    }
    var body: some View {
        NavigationStack {
            CSXamlView(node: window)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(back.ignoresSafeArea())
                .navigationTitle(window.text("title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { close() } } }
                .toolbar(full ? .hidden : .visible, for: .navigationBar)
        }
        .statusBarHidden(full)
        .preferredColorScheme(isDark ? .dark : nil)
        .onAppear { window.raise("loaded") }
        .onDisappear { window.raise("closing"); window.raise("closed"); CSXaml.closed(window) }
    }
}

struct CSXamlSlotKey: LayoutValueKey { static let defaultValue = CSXamlSlot() }

/// A panel of WPF: CSXamlPlaces says where everything goes.
struct CSXamlPanel: Layout {
    enum Kind { case grid, column, row, dock }
    let kind: Kind, space: CGFloat, fill: Bool, rows: [String], columns: [String]
    private func places(_ views: Subviews) -> CSXamlPlaces {
        return CSXamlPlaces(slots: views.map { $0[CSXamlSlotKey.self] }, rows: rows, columns: columns) { views[$0].sizeThatFits(ProposedViewSize(width: $1, height: $2)) }
    }
    private func real(_ v: CGFloat?) -> CGFloat? { return v.flatMap { $0.isFinite ? $0 : nil } }
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let p = places(subviews), w = real(proposal.width), h = real(proposal.height)
        var size: CGSize
        switch kind {
        case .grid: size = p.gridSize(w, h)
        case .column: size = p.columnSize(w, space)
        case .row: size = p.rowSize(w, space)
        case .dock: size = p.dockSize(w, fill)
        }
        if let h = h { size.height = h }
        return size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let p = places(subviews), all: [CGRect]
        switch kind {
        case .grid: all = p.grid(bounds)
        case .column: all = p.column(bounds, space)
        case .row: all = p.row(bounds, space)
        case .dock: all = p.dock(bounds, fill)
        }
        for (v, r) in zip(subviews, all) { v.place(at: r.origin, proposal: ProposedViewSize(r.size)) }
    }
}

/// The picture of an AVPlayer, without the controls of iOS: for a window that has its own.
struct CSPlayerView: UIViewRepresentable {
    let player: AVPlayer, stretch: String
    final class Screen: UIView {
        override class var layerClass: AnyClass { return AVPlayerLayer.self }
    }
    func makeUIView(context: Context) -> Screen {
        let v = Screen()
        v.isUserInteractionEnabled = false
        (v.layer as? AVPlayerLayer)?.player = player
        return v
    }
    func updateUIView(_ v: Screen, context: Context) {
        (v.layer as? AVPlayerLayer)?.videoGravity = stretch == "fill" ? .resize : stretch == "uniformtofill" ? .resizeAspectFill : .resizeAspect
    }
}

/// Draws one element and those inside it. Only the element that changes is drawn again.
struct CSXamlView: View {
    @ObservedObject var node: CSXamlNode
    static func color(_ text: String) -> Color? {
        guard let c = CSXaml.color(text) else { return nil }
        return Color(red: c.r, green: c.g, blue: c.b, opacity: c.a)
    }
    private func number(_ key: String) -> Binding<Double> {
        return Binding(get: { node.number(key) }, set: { _ = try? node.csSet(key, $0) })
    }
    private func insets(_ key: String) -> EdgeInsets {
        let e = node.edges(key)
        return EdgeInsets(top: e.top, leading: e.left, bottom: e.bottom, trailing: e.right)
    }
    /// A size that is set, 0 included. The size of the window is that of the phone.
    private func fixed(_ key: String) -> CGFloat? {
        if node.kind == "Window" || node.kind == "Page" { return nil }
        guard let d = node.props[key] as? Double, d.isFinite else { return nil }
        return CGFloat(Swift.max(0, d))
    }
    private var isButton: Bool { return ["Button", "ToggleButton", "RepeatButton", "Hyperlink"].contains(node.kind) }
    private var isPlain: Bool { return node.props["templated"] != nil || node.text("background").lowercased() == "transparent" || node.kind == "Hyperlink" }
    private func inherited(_ key: String) -> String { return node.inherited(key).map { CS.str($0) } ?? "" }
    private var font: Font {
        let size = (node.inherited("fontsize") as? Double).map { CGFloat($0) } ?? 17
        let weight = inherited("fontweight").lowercased(), family = inherited("fontfamily").lowercased()
        return .system(size: Swift.max(1, size), weight: weight == "bold" ? .bold : weight == "semibold" ? .semibold : .regular,
                       design: family.contains("consolas") || family.contains("courier") ? .monospaced : .default)
    }
    private var back: Color { return isButton && !isPlain ? Color.clear : CSXamlView.color(node.text("background")) ?? Color.clear }

    var body: some View {
        if node.isVisible {
            touchable
                .background(GeometryReader { g in
                    Color.clear
                        .onAppear { node.frame = g.frame(in: .global) }
                        .onChange(of: g.frame(in: .global)) { node.frame = $0 }
                })
                .opacity(node.props["opacity"] as? Double ?? 1)
                .disabled(!node.isEnabled)
                .allowsHitTesting(node.props["ishittestvisible"] as? Bool ?? true)
                .padding(insets("margin"))
                .layoutValue(key: CSXamlSlotKey.self, value: node.slot)
        }
    }
    @ViewBuilder private var touchable: some View {
        if node.wantsTouch {
            // A thin bar is easier to hit with a finger when the space around it counts too.
            box.contentShape(Rectangle().inset(by: (fixed("height") ?? 44) < 30 ? -10 : 0))
                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { node.touch($0.location, from: $0.startLocation) }
                    .onEnded { node.touchEnded($0.location) })
        } else { box }
    }
    private var box: some View {
        shape
            .font(font)
            .foregroundColor(CSXamlView.color(inherited("foreground")) ?? Color.primary)
            .padding(isButton ? EdgeInsets() : insets("padding"))
            .frame(width: fixed("width"), height: fixed("height"))
            .background(back)
            .clipShape(RoundedRectangle(cornerRadius: CGFloat(node.edges("cornerradius").left)))
    }
    @ViewBuilder private var inside: some View {
        ForEach(Array(node.children.enumerated()), id: \.offset) { CSXamlView(node: $0.element) }
    }
    private func panel(_ kind: CSXamlPanel.Kind) -> some View {
        // Elements with a margin of their own say how far apart they are.
        let space: CGFloat = node.children.contains { $0.props["margin"] != nil } ? 0 : 8
        return CSXamlPanel(kind: kind, space: space, fill: node.props["lastchildfill"] as? Bool ?? true, rows: node.rows, columns: node.columns) { inside }
    }
    /// Text, or an icon when it is one of the icon fonts of Windows.
    @ViewBuilder private func words(_ t: String) -> some View {
        if let icon = CSXaml.symbol(t) { Image(systemName: icon).accessibilityLabel(Text(node.text("tooltip"))) } else { Text(t) }
    }
    @ViewBuilder private var label: some View {
        if node.text("content") == "" && !node.children.isEmpty { inside } else { words(node.text("content")) }
    }
    @ViewBuilder private var shape: some View {
        switch node.kind {
        case "Button", "ToggleButton", "RepeatButton", "Hyperlink": button
        case "StackPanel": panel(node.text("orientation").lowercased() == "horizontal" ? .row : .column)
        case "WrapPanel": panel(.row)
        case "DockPanel": panel(.dock)
        case "ScrollViewer": ScrollView { panel(.column) }
        case "Grid", "Canvas", "Window", "Border", "Viewbox", "UserControl", "Page": panel(.grid)
        case "MediaElement": video
        default: control
        }
    }
    @ViewBuilder private var button: some View {
        if isPlain {
            Button { node.click() } label: { label.frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle()) }.buttonStyle(.plain)
        } else {
            Button { node.click() } label: { label.frame(maxWidth: fixed("width") == nil ? nil : .infinity) }
                .buttonStyle(.borderedProminent)
                .tint(CSXamlView.color(node.text("background")))
        }
    }
    @ViewBuilder private var video: some View {
        if node.root.hasControls { CSPlayerView(player: node.player, stretch: node.text("stretch").lowercased()) }
        else { VideoPlayer(player: node.player).frame(minHeight: 200) }
    }
    @ViewBuilder private var control: some View {
        switch node.kind {
        case "TextBlock", "Label": words(node.kind == "Label" ? node.text("content") : node.text("text"))
        case "TextBox", "PasswordBox":
            TextField("", text: Binding(get: { node.text("text") }, set: { _ = try? node.csSet("text", $0) })).textFieldStyle(.roundedBorder)
        case "CheckBox":
            Toggle(node.text("content"), isOn: Binding(get: { node.props["ischecked"] as? Bool ?? false }, set: { _ = try? node.csSet("ischecked", $0) }))
        case "Slider":
            Slider(value: number("value"), in: node.number("minimum")...Swift.max(node.number("minimum") + 0.0001, node.number("maximum")))
        case "ProgressBar":
            ProgressView(value: node.number("value") - node.number("minimum"), total: Swift.max(1, node.number("maximum") - node.number("minimum")))
        case "Image":
            if let url = URL(string: node.text("source")), url.scheme?.hasPrefix("http") == true { AsyncImage(url: url) { $0.resizable().scaledToFit() } placeholder: { ProgressView() } }
            else if let picture = UIImage(contentsOfFile: node.text("source")) { Image(uiImage: picture).resizable().scaledToFit() }
        default: panel(.column)
        }
    }
}
#endif

//## CSBrush
/// A WPF color or brush.
struct CSBrush: CustomStringConvertible, Hashable {
    var r: Double, g: Double, b: Double, a: Double
    var description: String { return String(format: "#%02X%02X%02X%02X", Int(a * 255), Int(r * 255), Int(g * 255), Int(b * 255)) }
    var color: CSBrush { return self }
    static func parse(_ text: Any?) throws -> CSBrush {
        guard let c = CSXaml.color(CS.str(text)) else { throw FormatException("Token is not valid: " + CS.str(text)) }
        return CSBrush(r: c.r, g: c.g, b: c.b, a: c.a)
    }
}

//## CSBrushConverter
/// new BrushConverter().ConvertFrom("#3B9EFF")
final class CSBrushConverter {
    func convertFrom(_ v: Any?) throws -> Any { return try CSBrush.parse(v) }
    func convertFromString(_ v: String?) throws -> Any { return try CSBrush.parse(v) }
}

//## CSVisualBrush
/// new VisualBrush(element): paints with what an element shows.
final class CSVisualBrush {
    let visual: Any?
    init(_ visual: Any?) { self.visual = visual }
}

//## CSDrawingVisual
/// A DrawingVisual. It keeps what was drawn on it, to make a bitmap of it.
final class CSDrawingVisual {
    var source: Any?
    var rect = CGRect.zero
    func renderOpen() -> CSDrawingContext { return CSDrawingContext(self) }
}

//## CSDrawingContext
final class CSDrawingContext {
    let visual: CSDrawingVisual
    init(_ visual: CSDrawingVisual) { self.visual = visual }
    func drawRectangle(_ brush: Any?, _ rect: CGRect) {
        visual.source = (brush as? CSVisualBrush)?.visual ?? brush
        visual.rect = rect
    }
    func close() { }
}

//## CSBitmap
#if canImport(ImageIO)
import ImageIO
#endif
/// RenderTargetBitmap: a picture of a visual. A MediaElement gives the frame of the video that is shown now.
final class CSBitmap {
    let width: Int, height: Int
    private(set) var image: CGImage?
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
    func render(_ visual: Any?) throws {
        var source = visual
        if let v = visual as? CSDrawingVisual { source = v.source }
        #if canImport(AVFoundation)
        if let node = source as? CSXamlNode, let item = node.player.currentItem {
            let maker = AVAssetImageGenerator(asset: item.asset)
            maker.appliesPreferredTrackTransform = true
            maker.requestedTimeToleranceBefore = .zero
            maker.requestedTimeToleranceAfter = .zero
            image = try maker.copyCGImage(at: node.player.currentTime(), actualTime: nil)
            return
        }
        #endif
        throw NotSupportedException("Only the picture of a video (a MediaElement) can be made in Swift.")
    }
    /// The picture as a PNG file.
    func png() throws -> [UInt8] {
        #if canImport(ImageIO)
        guard let picture = image else { throw InvalidOperationException("Nothing was rendered.") }
        let data = NSMutableData()
        guard let out = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil) else { throw IOException("The PNG could not be made.") }
        CGImageDestinationAddImage(out, picture, nil)
        if !CGImageDestinationFinalize(out) { throw IOException("The PNG could not be made.") }
        return [UInt8](data as Data)
        #else
        throw NotSupportedException("PNG files cannot be made here.")
        #endif
    }
}

//## CSFrames
/// The Frames of a BitmapEncoder.
final class CSFrames: CSDynamic {
    private(set) var all = [CSBitmap]()
    func add(_ frame: Any?) { if let b = CS.plain(frame) as? CSBitmap { all.append(b) } }
    var count: Int { return all.count }
    func csGet(_ n: String) -> Any?? { return n == "count" ? .some(all.count) : nil }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        if n == "add" { add(a.first ?? nil); return .some(nil) }
        if n == "clear" { all = []; return .some(nil) }
        return nil
    }
}

//## CSPngEncoder
/// PngBitmapEncoder: writes the first frame as a PNG file.
final class CSPngEncoder {
    let frames = CSFrames()
    func save(_ stream: CSStream) throws {
        guard let first = frames.all.first else { throw InvalidOperationException("Cannot save an encoder without frames.") }
        let bytes = try first.png()
        try stream.write(bytes, 0, bytes.count)
    }
}
