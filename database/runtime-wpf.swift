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
    /// Called after every change, so that the screen draws again.
    var changed: (() -> Void)?
    #if canImport(AVFoundation)
    lazy var player = AVPlayer()
    private var watching: NSKeyValueObservation?
    private var ended: NSObjectProtocol?
    /// MediaOpened, MediaFailed and MediaEnded, on the main thread as WPF does.
    private func watch(_ item: AVPlayerItem) {
        watching = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            let status = item.status
            DispatchQueue.main.async {
                if status == .readyToPlay { self?.raise("mediaopened") }
                if status == .failed { self?.raise("mediafailed") }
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
    static let flags: Set<String> = ["isenabled", "ischecked", "ismuted", "isreadonly", "topmost", "isvisible", "showintaskbar", "focusable", "ishittestvisible"]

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
    func raise(_ event: String) {
        do { for h in handlers[event] ?? [] { try h(self, EventArgs()) } } catch { print(CS.exception(error).message) }
    }
    private func redraw() { root.changed?() }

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
        case "actualwidth": return .some(number("width"))
        case "actualheight": return .some(number("height"))
        case "position":
            #if canImport(AVFoundation)
            return .some(TimeSpan(player.currentTime().seconds.isFinite ? player.currentTime().seconds : 0))
            #else
            return .some(TimeSpan(0))
            #endif
        case "naturalduration":
            #if canImport(AVFoundation)
            let d = player.currentItem?.duration.seconds ?? 0
            return .some(TimeSpan(d.isFinite ? d : 0))
            #else
            return .some(TimeSpan(0))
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
        let before = props[n]
        props[n] = v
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
        case "position": if let t = v as? TimeSpan { player.seek(to: CMTime(seconds: t.totalSeconds, preferredTimescale: 600)) }
        case "source":
            let s = CS.str(v)
            if let url = s.contains("://") ? URL(string: s) : URL(fileURLWithPath: s) {
                let item = AVPlayerItem(url: url)
                watch(item)
                player.replaceCurrentItem(with: item)
                player.volume = Float(number("volume"))
            }
        #endif
        default: break
        }
        redraw()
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
        case "updatelayout", "invalidatevisual", "measure", "arrange", "dispatcher": return .some(nil)
        #if canImport(AVFoundation)
        case "play": player.play(); props["isplaying"] = true; return .some(nil)
        case "pause": player.pause(); props["isplaying"] = false; return .some(nil)
        case "stop": player.pause(); player.seek(to: .zero); props["isplaying"] = false; return .some(nil)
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
        return node(top)
    }
    private static func local(_ name: String) -> String { return name.split(separator: ":").last.map(String.init) ?? name }
    private static func node(_ e: XmlElement) -> CSXamlNode {
        let n = CSXamlNode(local(e.name))
        for a in e.attributes ?? [] {
            let key = a.name
            if key == "x:Name" || key == "Name" { n.name = a.value ?? ""; continue }
            if key.hasPrefix("xmlns") || key.contains(":") { continue }
            _ = try? n.csSet(key.lowercased(), a.value)
        }
        var words = ""
        for c in e.childNodes {
            if let child = c as? XmlElement {
                // <Grid.RowDefinitions> and other property elements are left out.
                if local(child.name).contains(".") { continue }
                n.add(node(child))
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
            shown[ObjectIdentifier(window)] = screen
            top.present(screen, animated: true)
        }
    }
    static func dismiss(_ window: CSXamlNode) {
        DispatchQueue.main.async { shown.removeValue(forKey: ObjectIdentifier(window))?.dismiss(animated: true) }
    }
    private static let lock = NSLock()
    private static var waiting = [ObjectIdentifier: DispatchSemaphore]()
    /// The program runs off the main thread, so it can wait here until the window is gone (Close, a swipe down, or Close() in the code).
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
    let window: CSXamlNode
    @Environment(\.dismiss) private var close
    var body: some View {
        NavigationStack {
            CSXamlView(node: window)
                .navigationTitle(window.text("title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { close() } } }
        }
        .onAppear { window.raise("loaded") }
        .onDisappear { window.raise("closing"); window.raise("closed"); CSXaml.closed(window) }
    }
}

/// Draws one element and those inside it; draws again after every change.
struct CSXamlView: View {
    let node: CSXamlNode
    @State private var tick = 0
    var body: some View {
        content
            .id(tick)
            .onAppear { node.root.changed = { DispatchQueue.main.async { tick += 1 } } }
    }
    private func paint(_ key: String) -> Color? {
        guard let c = CSXaml.color(node.text(key)) else { return nil }
        return Color(red: c.r, green: c.g, blue: c.b, opacity: c.a)
    }
    private func number(_ key: String) -> Binding<Double> {
        return Binding(get: { node.number(key) }, set: { _ = try? node.csSet(key, $0) })
    }
    @ViewBuilder private var inside: some View {
        ForEach(Array(node.children.enumerated()), id: \.offset) { CSXamlView(node: $0.element) }
    }
    @ViewBuilder private var content: some View {
        if !node.isVisible { EmptyView() } else {
            shape
                .foregroundColor(paint("foreground"))
                .background(paint("background") ?? Color.clear)
                .disabled(!node.isEnabled)
                .font(node.number("fontsize") > 0 ? .system(size: node.number("fontsize")) : nil)
                .frame(width: node.number("width") > 0 ? node.number("width") : nil, height: node.number("height") > 0 ? node.number("height") : nil)
        }
    }
    @ViewBuilder private var shape: some View {
        switch node.kind {
        case "StackPanel", "WrapPanel":
            if node.text("orientation").lowercased() == "horizontal" { HStack(spacing: 8) { inside } } else { VStack(alignment: .leading, spacing: 8) { inside } }
        case "Grid", "Canvas", "DockPanel", "Window", "Border", "ScrollViewer", "Viewbox", "UserControl", "Page":
            if node.children.contains(where: { $0.props["grid.row"] != nil }) { VStack(spacing: 8) { inside } }
            else {
                ZStack {
                    ForEach(Array(node.children.enumerated()), id: \.offset) { item in
                        CSXamlView(node: item.element).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: CSXamlView.place(item.element))
                    }
                }
            }
        case "Button", "ToggleButton", "RepeatButton", "Hyperlink":
            Button { node.raise("click") } label: { Text(node.text("content")) }.buttonStyle(.borderedProminent)
        case "TextBlock", "Label": Text(node.kind == "Label" ? node.text("content") : node.text("text"))
        case "TextBox", "PasswordBox":
            TextField("", text: Binding(get: { node.text("text") }, set: { _ = try? node.csSet("text", $0) })).textFieldStyle(.roundedBorder)
        case "CheckBox":
            Toggle(node.text("content"), isOn: Binding(get: { node.props["ischecked"] as? Bool ?? false }, set: { _ = try? node.csSet("ischecked", $0) }))
        case "Slider":
            Slider(value: number("value"), in: node.number("minimum")...Swift.max(node.number("minimum") + 0.0001, node.number("maximum")))
        case "ProgressBar":
            ProgressView(value: node.number("value") - node.number("minimum"), total: Swift.max(1, node.number("maximum") - node.number("minimum")))
        case "MediaElement": VideoPlayer(player: node.player).frame(minHeight: 200)
        case "Image":
            if let url = URL(string: node.text("source")), url.scheme?.hasPrefix("http") == true { AsyncImage(url: url) { $0.resizable().scaledToFit() } placeholder: { ProgressView() } }
            else if let picture = UIImage(contentsOfFile: node.text("source")) { Image(uiImage: picture).resizable().scaledToFit() }
        default: VStack(alignment: .leading, spacing: 8) { inside }
        }
    }
    static func place(_ n: CSXamlNode) -> Alignment {
        let v = n.text("verticalalignment").lowercased(), h = n.text("horizontalalignment").lowercased()
        let x: HorizontalAlignment = h == "left" ? .leading : h == "right" ? .trailing : .center
        let y: VerticalAlignment = v == "top" ? .top : v == "bottom" ? .bottom : .center
        return Alignment(horizontal: x, vertical: y)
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
