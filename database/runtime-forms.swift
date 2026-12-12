// Windows Forms on SwiftUI. See runtime-core.swift for how this file works.
// The classes keep what the program sets; CSFormView draws it and draws again after every change.

//## CSControl imports=Combine,SwiftUI
class CSControl: NSObject, ObservableObject, Identifiable {
    /// Written out, as no property here is @Published: the views of this control listen to exactly this one.
    let objectWillChange = ObservableObjectPublisher()
    var text = "" { didSet { if text != oldValue { redraw(); fire(textChanged) } } }
    var name = ""
    var visible = true { didSet { redraw() } }
    var enabled = true { didSet { redraw() } }
    var tag: Any?
    var top = 0 { didSet { redraw() } }
    var left = 0 { didSet { redraw() } }
    var width = 0
    var height = 0
    var backColor: CSColor? { didSet { redraw() } }
    var foreColor: CSColor? { didSet { redraw() } }
    var font: CSFont? { didSet { redraw() } }
    var click = [EventHandler]()
    var doubleClick = [EventHandler]()
    private var lastTap = Date.distantPast, lastPlace = -1
    /// A tap is a click, and a second one soon after it on the same place is a double click, as with a mouse.
    func tapped(_ place: Int = 0) {
        let now = Date(), again = place == lastPlace && now.timeIntervalSince(lastTap) < 0.5
        lastTap = again ? .distantPast : now
        lastPlace = place
        fire(click)
        if again { fire(doubleClick) }
    }
    var textChanged = [EventHandler]()
    var changed = [EventHandler]()
    /// Only the Enter key: the return key of the keyboard of the phone.
    var keyDown = [EventHandler]()
    lazy var controls = CSControls(self)
    weak var parent: CSControl?

    var location: CSPoint { get { return CSPoint(left, top) } set { left = newValue.x; top = newValue.y } }
    var size: CSSize { get { return CSSize(width, height) } set { width = newValue.width; height = newValue.height } }
    func setBounds(_ x: Int, _ y: Int, _ w: Int, _ h: Int) { location = CSPoint(x, y); size = CSSize(w, h) }
    func show() { visible = true }
    func hide() { visible = false }
    @discardableResult func focus() -> Bool { return enabled }

    /// The whole form is drawn again, as a control can show or hide others.
    func redraw() {
        if Thread.isMainThread { objectWillChange.send(); parent?.redraw() }
        else { DispatchQueue.main.async { self.redraw() } }
    }
    func fire(_ handlers: [EventHandler], _ e: EventArgs = EventArgs()) {
        do { for h in handlers { try h(self, e) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
    }
    /// The return key of the keyboard was pressed.
    func pressEnter() { fire(keyDown, KeyEventArgs(.enter)) }
    /// The form this control is on.
    var form: CSForm? { return self as? CSForm ?? parent?.form }
    /// From top to bottom, and from left to right when two controls are at the same height.
    var shown: [CSControl] {
        return controls.all.enumerated().filter { $0.element.visible }
            .sorted { ($0.element.top, $0.element.left, $0.offset) < ($1.element.top, $1.element.left, $1.offset) }.map { $0.element }
    }
}

/// PowerShell code reads and changes controls by name: $button.Text = "Go"; $button.Add_Click({ ... })
extension CSControl: CSDynamic {
    private static let looks: Set<String> = ["font", "backcolor", "forecolor", "cursor", "usewaitcursor", "anchor", "dock", "integralheight", "startposition", "topmost", "formborderstyle", "maximizebox", "minimizebox", "autosize", "borderstyle", "flatstyle", "textalign", "padding", "margin", "tabindex", "tabstop", "showintaskbar", "keypreview", "acceptbutton", "cancelbutton", "icon", "marqueeanimationspeed", "scrollbars", "wordwrap", "multicolumn"]
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "text": return .some(text)
        case "name": return .some(name)
        case "visible": return .some(visible)
        case "enabled": return .some(enabled)
        case "tag": return .some(tag)
        case "top": return .some(top)
        case "left": return .some(left)
        case "width": return .some(width)
        case "height": return .some(height)
        case "location": return .some(location)
        case "size": return .some(size)
        case "controls": return .some(controls.all.map { $0 as Any })
        case "parent": return .some(parent)
        case "focused", "ismouseover", "usewaitcursor": return .some(false)
        default: break
        }
        switch self {
        case let c as CSCheckBox where n == "checked": return .some(c.checked)
        case let c as CSRadioButton where n == "checked": return .some(c.checked)
        case let c as CSListBox:
            switch n {
            case "selectedindex": return .some(c.selectedIndex)
            case "selecteditem": return .some(c.selectedItem)
            case "items": return .some(c.items.all)
            case "displaymember": return .some(c.displayMember)
            default: break
            }
        case let c as CSNumeric where n == "value": return .some(c.value)
        case let c as CSProgress where n == "value" || n == "maximum" || n == "minimum": return .some(n == "value" ? c.value : n == "maximum" ? c.maximum : c.minimum)
        case let c as CSDatePicker where n == "value": return .some(c.value)
        case let c as CSTextBox where n == "readonly": return .some(c.readOnly)
        case let c as CSForm where n == "dialogresult": return .some(c.dialogResult)
        case let c as CSButton where n == "dialogresult": return .some(c.dialogResult)
        default: break
        }
        return CSControl.looks.contains(n) ? .some(nil) : nil
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        let v = CS.plain(v)
        func number() -> Int { return (v as? Int) ?? (v as? Double).map { Int($0) } ?? Int(CS.str(v)) ?? 0 }
        func flag() -> Bool { return (v as? Bool) ?? (CS.str(v).lowercased() == "true") }
        switch n {
        case "text": text = CS.str(v); return true
        case "name": name = CS.str(v); return true
        case "visible": visible = flag(); return true
        case "enabled": enabled = flag(); return true
        case "tag": tag = v; return true
        case "top": top = number(); return true
        case "left": left = number(); return true
        case "width": width = number(); return true
        case "height": height = number(); return true
        case "location": if let p = v as? CSPoint { location = p }; return true
        case "size": if let s = v as? CSSize { size = s }; return true
        default: break
        }
        switch self {
        case let c as CSCheckBox where n == "checked": c.checked = flag(); return true
        case let c as CSRadioButton where n == "checked": c.checked = flag(); return true
        case let c as CSListBox where n == "selectedindex": c.selectedIndex = number(); return true
        case let c as CSListBox where n == "selecteditem": c.selectedItem = v; return true
        case let c as CSListBox where n == "displaymember": c.displayMember = CS.str(v); return true
        case let c as CSProgress where n == "value": c.value = number(); return true
        case let c as CSProgress where n == "maximum": c.maximum = number(); return true
        case let c as CSProgress where n == "minimum": c.minimum = number(); return true
        case let c as CSNumeric where n == "value": c.value = Decimal(number()); return true
        case let c as CSDatePicker where n == "value": if let d = v as? Date { c.value = d }; return true
        case let c as CSTextBox where n == "readonly": c.readOnly = flag(); return true
        case let c as CSButton where n == "dialogresult": if let d = v as? DialogResult { c.dialogResult = d }; return true
        case let c as CSForm where n == "dialogresult": if let d = v as? DialogResult { c.dialogResult = d }; return true
        default: break
        }
        return CSControl.looks.contains(n)
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        if n.hasPrefix("add_") {
            guard let h = (a.first ?? nil) as? EventHandler else { throw InvalidCastException("The handler of " + n.dropFirst(4) + " must be a script block or a function.") }
            switch n.dropFirst(4) {
            case "click", "mouseclick": click.append(h)
            case "doubleclick", "mousedoubleclick": doubleClick.append(h)
            case "textchanged": textChanged.append(h)
            case "keydown", "keyup", "keypress": keyDown.append(h)
            case "selectedindexchanged", "valuechanged", "checkedchanged", "scroll": changed.append(h)
            case "load", "shown": (self as? CSForm)?.load.append(h)
            default: break
            }
            return .some(nil)
        }
        switch n {
        case "show": if let f = self as? CSForm { CSScreen.open(f) } else { show() }; return .some(nil)
        case "showdialog": if let f = self as? CSForm { return .some(CSScreen.dialog(f)) }; return nil
        case "close": if let f = self as? CSForm { CSScreen.close(f) }; return .some(nil)
        case "hide": hide(); return .some(nil)
        case "focus", "select", "activate", "bringtofront": return .some(focus())
        case "performclick": fire(click); return .some(nil)
        case "refresh", "invalidate", "update", "suspendlayout", "resumelayout", "dispose": redraw(); return .some(nil)
        case "clear": (self as? CSTextBox)?.clear(); return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Name", "Text", "Visible", "Enabled"] }
}

//## KeyEventArgs
/// The key of a KeyDown event. A phone reports only the return key, as Keys.Enter.
class KeyEventArgs: EventArgs, CSDynamic {
    let keyCode: Keys
    var handled = false
    var suppressKeyPress = false
    init(_ keyCode: Keys) { self.keyCode = keyCode }
    var keyData: Keys { return keyCode }
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "keycode", "keydata", "keyvalue": return .some(n == "keyvalue" ? keyCode.rawValue : keyCode as Any)
        case "handled": return .some(handled)
        case "suppresskeypress": return .some(suppressKeyPress)
        case "control", "shift", "alt": return .some(false)
        default: return nil
        }
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        let on = (CS.plain(v) as? Bool) ?? false
        if n == "handled" { handled = on; return true }
        if n == "suppresskeypress" { suppressKeyPress = on; return true }
        return false
    }
}

//## Keys
enum Keys: Int, CSEnum {
    case none = 0, back = 8, tab = 9, enter = 13, escape = 27, space = 32, left = 37, up = 38, right = 39, down = 40, delete = 46
    var description: String {
        switch self { case .none: return "None"; case .back: return "Back"; case .tab: return "Tab"; case .enter: return "Enter"; case .escape: return "Escape"; case .space: return "Space"; case .left: return "Left"; case .up: return "Up"; case .right: return "Right"; case .down: return "Down"; case .delete: return "Delete" }
    }
}

//## CSControls
class CSControls {
    private(set) var all = [CSControl]()
    private unowned let owner: CSControl
    init(_ owner: CSControl) { self.owner = owner }
    func add(_ c: CSControl) { c.parent = owner; all.append(c); owner.redraw() }
    func addRange(_ list: [CSControl]) { for c in list { add(c) } }
    func remove(_ c: CSControl) { all.removeAll { $0 === c }; owner.redraw() }
    func clear() { all = []; owner.redraw() }
    var count: Int { return all.count }
    subscript(_ i: Int) -> CSControl { return all[i] }
}

//## CSForm
class CSForm: CSControl {
    var load = [EventHandler]()
    /// As in C#: giving a dialog a result closes it.
    var dialogResult = DialogResult.none { didSet { if dialogResult != .none && CSScreen.isWaiting(self) { CSScreen.close(self) } } }
    private var loaded = false
    func onLoad(_ e: EventArgs) throws { for h in load { try h(self, e) } }
    func appear() {
        if loaded { return }
        loaded = true
        do { try onLoad(EventArgs()) } catch { CSScreen.message(CS.exception(error).message, "Error") }
    }
}

//## CSLabel
class CSLabel: CSControl { }

//## CSButton
class CSButton: CSControl {
    /// When it is not None, a click closes the form with this result.
    var dialogResult = DialogResult.none
    func pressed() {
        tapped()
        if dialogResult != .none, let f = form { f.dialogResult = dialogResult; CSScreen.close(f) }
    }
}

//## CSPanel
class CSPanel: CSControl { }

//## CSTextBox
class CSTextBox: CSControl {
    var multiline = false { didSet { redraw() } }
    var readOnly = false { didSet { redraw() } }
    var password = false { didSet { redraw() } }
    var placeholder = "" { didSet { redraw() } }
    var maxLength = 32767
    var passwordChar: Unicode.Scalar = "\0" { didSet { password = passwordChar != "\0" } }
    func clear() { text = "" }
    func appendText(_ s: String) { text += s }
}

//## CSCheckBox
class CSCheckBox: CSControl {
    var checked = false { didSet { if checked != oldValue { redraw(); fire(changed) } } }
}

//## CSRadioButton
class CSRadioButton: CSControl {
    var checked = false {
        didSet {
            if checked == oldValue { return }
            if checked { for c in parent?.controls.all ?? [] where c !== self { (c as? CSRadioButton)?.checked = false } }
            redraw()
            fire(changed)
        }
    }
}

//## CSListItems
class CSListItems {
    private(set) var all = [Any]()
    private unowned let owner: CSListBox
    init(_ owner: CSListBox) { self.owner = owner }
    @discardableResult func add(_ item: Any?) -> Int { all.append(item ?? ""); owner.redraw(); return all.count - 1 }
    func addRange(_ items: [Any?]) { for i in items { add(i) } }
    func clear() { all = []; owner.selectedIndex = -1; owner.redraw() }
    func removeAt(_ i: Int) {
        all.remove(at: i)
        if owner.selectedIndex == i { owner.selectedIndex = -1 } else if owner.selectedIndex > i { owner.selectedIndex -= 1 }
        owner.redraw()
    }
    func remove(_ item: Any?) { if let i = all.firstIndex(where: { CS.same($0, item) }) { removeAt(i) } }
    func contains(_ item: Any?) -> Bool { return all.contains { CS.same($0, item) } }
    var count: Int { return all.count }
    subscript(_ i: Int) -> Any { return all[i] }
}

//## CSListBox
class CSListBox: CSControl {
    /// A row was tapped: it is selected first, so that a Click or DoubleClick finds it as SelectedItem.
    func tappedRow(_ i: Int) {
        guard enabled, items.all.indices.contains(i) else { return }
        selectedIndex = i
        tapped(i)
    }
    lazy var items = CSListItems(self)
    /// The property of the items that is shown, as DisplayMember.
    var displayMember = "" { didSet { redraw() } }
    func label(_ i: Int) -> String {
        guard items.all.indices.contains(i) else { return "" }
        let item = items.all[i]
        if displayMember == "" { return CS.str(item) }
        let n = displayMember.lowercased()
        if let d = item as? CSDynamic, let v = d.csGet(n) { return CS.str(v) }
        var mirror: Mirror? = Mirror(reflecting: item)
        while let m = mirror {
            for c in m.children where c.label?.lowercased() == n { return CS.str(c.value) }
            mirror = m.superclassMirror
        }
        return CS.str(item)
    }
    var selectedIndex = -1 {
        didSet {
            if selectedIndex == oldValue { return }
            if self is CSComboBox { text = selectedItem.map { CS.str($0) } ?? "" }
            redraw()
            fire(changed)
        }
    }
    var selectedItem: Any? {
        get { return items.all.indices.contains(selectedIndex) ? items.all[selectedIndex] : nil }
        set { selectedIndex = items.all.firstIndex(where: { CS.same($0, newValue) }) ?? -1 }
    }
}

//## CSComboBox
class CSComboBox: CSListBox { }

//## CSNumeric
class CSNumeric: CSControl {
    var minimum: Decimal = 0 { didSet { redraw() } }
    var maximum: Decimal = 100 { didSet { redraw() } }
    var increment: Decimal = 1
    var value: Decimal = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

//## CSProgress
class CSProgress: CSControl {
    var minimum = 0 { didSet { redraw() } }
    var maximum = 100 { didSet { redraw() } }
    var step = 10
    var style = ProgressBarStyle.blocks { didSet { redraw() } }
    var value = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
    func performStep() { value = Swift.min(maximum, value + step) }
}

//## ProgressBarStyle
enum ProgressBarStyle { case blocks, continuous, marquee }

//## CSSlider
class CSSlider: CSProgress {
    override init() { super.init(); maximum = 10 }
}

//## CSDatePicker
class CSDatePicker: CSControl {
    var value = Date() { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

//## CSTimer
class CSTimer: CSDynamic {
    var tick = [EventHandler]()
    var interval = 100 { didSet { if enabled { stop(); start() } } }
    private var timer: Timer?
    private var running = false
    var enabled: Bool { get { return running } set { if newValue { start() } else { stop() } } }
    /// It ticks on the main thread, as a window timer does in C#, also when the program that starts it runs on another.
    private func onMain(_ work: @escaping () -> Void) { if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) } }
    func start() {
        if running { return }
        running = true
        let every = Double(interval) / 1000
        onMain {
            guard self.running, self.timer == nil else { return }
            let t = Timer(timeInterval: every, repeats: true) { _ in
                do { for h in self.tick { try h(self, EventArgs()) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
            }
            RunLoop.main.add(t, forMode: .common)
            self.timer = t
        }
    }
    func stop() {
        running = false
        onMain { self.timer?.invalidate(); self.timer = nil }
    }

    // By name, for PowerShell: $timer.Add_Tick({ ... }), $timer.Interval, $timer.Start().
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "interval": return .some(interval)
        case "enabled", "isenabled": return .some(enabled)
        default: return nil
        }
    }
    func csSet(_ n: String, _ v: Any?) throws -> Bool {
        switch n {
        // A WinForms timer has milliseconds, a WPF DispatcherTimer a TimeSpan.
        case "interval": if let t = v as? TimeSpan { interval = Int(t.totalMilliseconds) } else { interval = try CSReflect.int(v) }; return true
        case "enabled", "isenabled": enabled = (CS.plain(v) as? Bool) ?? false; return true
        default: return false
        }
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        switch n {
        case "add_tick":
            guard let h = (a.first ?? nil) as? EventHandler else { throw InvalidCastException("The handler of Tick must be a script block or a function.") }
            tick.append(h)
            return .some(nil)
        case "remove_tick": tick = []; return .some(nil)
        case "start": start(); return .some(nil)
        case "stop": stop(); return .some(nil)
        case "dispose": stop(); tick = []; return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Interval", "Enabled"] }
}

//## DialogResult
enum DialogResult { case none, ok, cancel, abort, retry, ignore, yes, no, tryAgain, `continue` }

//## MessageBoxButtons
enum MessageBoxButtons { case ok, okCancel, abortRetryIgnore, yesNoCancel, yesNo, retryCancel, cancelTryContinue }

//## MessageBoxIcon
enum MessageBoxIcon { case none, hand, stop, error, question, exclamation, warning, asterisk, information }

//## CSPoint
struct CSPoint: Hashable {
    var x: Int, y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}
extension CSPoint: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSPoint(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
}

//## CSSize
struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
}
extension CSSize: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSSize(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
}

//## CSColor imports=SwiftUI
struct CSColor: Hashable {
    let r: Int, g: Int, b: Int, a: Int
    init(_ r: Int, _ g: Int, _ b: Int, _ a: Int = 255) { (self.r, self.g, self.b, self.a) = (r, g, b, a) }
    var color: Color { return Color(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255) }
}

//## FontStyle
struct FontStyle: OptionSet {
    let rawValue: Int
    static let regular: FontStyle = []
    static let bold = FontStyle(rawValue: 1)
    static let italic = FontStyle(rawValue: 2)
    static let underline = FontStyle(rawValue: 4)
    static let strikeout = FontStyle(rawValue: 8)
}

//## CSFont imports=SwiftUI
class CSFont {
    let name: String, size: Float, style: FontStyle
    init(_ name: String, _ size: Float, _ style: FontStyle = []) { (self.name, self.size, self.style) = (name, size, style) }
    /// Windows counts in points of 1/72 inch on a screen of 96 dots; 9 there looks like 17 on a phone.
    var font: Font {
        let f = Font.system(size: CGFloat(size) * 17 / 9, weight: style.contains(.bold) ? .bold : .regular)
        return style.contains(.italic) ? f.italic() : f
    }
}
/// New-Object System.Drawing.Font "Segoe UI", 9.5 [, style]
extension CSFont: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? {
        guard a.count >= 2 else { return nil }
        let style = a.count > 2 ? ((CS.plain(a[2]) as? FontStyle) ?? []) : []
        return CSFont(CS.str(a[0]), Float(try CSReflect.double(a[1])), style)
    }
}

//## CSScreen imports=SwiftUI
/// The forms that are open, the last one on top, and the message that is shown.
class CSScreen: ObservableObject {
    static let shared = CSScreen()
    @Published var forms = [CSForm]()
    @Published var messages = [CSMessage]()
    private static func onMain(_ work: @escaping () -> Void) { if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) } }
    static func show(_ form: CSForm) { onMain { shared.forms = [form] } }
    @discardableResult static func open(_ form: CSForm) -> DialogResult {
        onMain { if !shared.forms.contains(where: { $0 === form }) { shared.forms.append(form) } }
        return .none
    }

    // The program runs off the main thread, so ShowDialog and Application.Run can wait for the form to close, as in C#.
    private static let lock = NSLock()
    private static var waiting = [ObjectIdentifier: DispatchSemaphore]()
    static func isWaiting(_ form: CSForm) -> Bool { lock.lock(); defer { lock.unlock() }; return waiting[ObjectIdentifier(form)] != nil }
    private static func wait(_ form: CSForm, _ put: (CSForm) -> Void) {
        let done = DispatchSemaphore(value: 0)
        lock.lock(); waiting[ObjectIdentifier(form)] = done; lock.unlock()
        put(form)
        done.wait()
    }
    /// Form.ShowDialog: on top of the others, and back with its result once it is closed.
    @discardableResult static func dialog(_ form: CSForm) -> DialogResult {
        if Thread.isMainThread { return open(form) }
        form.dialogResult = .none
        wait(form) { _ = open($0) }
        return form.dialogResult == .none ? .cancel : form.dialogResult
    }
    /// Application.Run: the form, and back once it is closed.
    static func run(_ form: CSForm) {
        if Thread.isMainThread { show(form); return }
        wait(form) { show($0) }
    }
    /// The last form can close too: what the program prints is shown again.
    static func close(_ form: CSForm) {
        onMain { shared.forms.removeAll { $0 === form } }
        lock.lock(); let done = waiting.removeValue(forKey: ObjectIdentifier(form)); lock.unlock()
        done?.signal()
    }
    @discardableResult static func message(_ text: String, _ title: String = "") -> DialogResult {
        // Also in the printed text, so it is still there after OK.
        print(title.isEmpty ? text : title + ": " + text)
        onMain { put(CSMessage(text: text, title: title)) }
        return .ok
    }
    private static func put(_ m: CSMessage) {
        #if canImport(UIKit)
        // While a XAML window covers the screen, the message goes on top of it. It waits a moment first, as code
        // often closes the window right after the message; then it shows in the normal way.
        func top() -> UIViewController? {
            guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return nil }
            var t = (scene.windows.first { $0.isKeyWindow } ?? scene.windows.first)?.rootViewController
            while let p = t?.presentedViewController, !p.isBeingDismissed { t = p }
            return t
        }
        if let t = top(), t.presentingViewController != nil, !(t is UIAlertController) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                guard let t = top(), t.presentingViewController != nil, !(t is UIAlertController) else { shared.messages.append(m); return }
                let box = UIAlertController(title: m.title, message: m.text, preferredStyle: .alert)
                box.addAction(UIAlertAction(title: "OK", style: .default))
                t.present(box, animated: true)
            }
            return
        }
        #endif
        shared.messages.append(m)
    }
    @discardableResult static func message(_ text: String, _ title: String, _ buttons: MessageBoxButtons) throws -> DialogResult {
        if buttons != .ok { throw NotSupportedException("A question with several buttons cannot wait for the answer: " + text) }
        return message(text, title)
    }
}

//## CSMessage
struct CSMessage {
    let text: String, title: String
}

//## CSScreenView imports=SwiftUI
/// Put this in the app to show the forms of the program.
struct CSScreenView: View {
    @ObservedObject private var screen = CSScreen.shared
    var body: some View {
        // A ZStack that fills the screen, so that a message box can show when no window is open.
        ZStack {
            Color.clear.allowsHitTesting(false)
            // Opaque: what the program prints is underneath.
            if let form = screen.forms.last { CSFormView(form: form, canClose: screen.forms.count > 1).id(ObjectIdentifier(form)).background(Rectangle().fill(.background).ignoresSafeArea()) }
        }
        .alert(screen.messages.first?.title ?? "", isPresented: Binding(get: { !screen.messages.isEmpty }, set: { if !$0 && !screen.messages.isEmpty { screen.messages.removeFirst() } })) {
            Button("OK") { }
        } message: { Text(screen.messages.first?.text ?? "") }
    }
}

//## CSFormView imports=SwiftUI
struct CSFormView: View {
    @ObservedObject var form: CSForm
    let canClose: Bool
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) { ForEach(form.shown) { CSControlView(control: $0) } }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(form.backColor?.color ?? Color(.systemBackground))
            .navigationTitle(form.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { if canClose || CSScreen.isWaiting(form) { Button("Close") { CSScreen.close(form) } } } }
        }
        .onAppear { form.appear() }
    }
}

//## CSControlView imports=SwiftUI
struct CSControlView: View {
    @ObservedObject var control: CSControl
    var body: some View {
        content
            .font(control.font?.font)
            .foregroundColor(control.foreColor?.color)
            .disabled(!control.enabled)
    }
    private func bind<C: CSControl, V>(_ c: C, _ path: ReferenceWritableKeyPath<C, V>) -> Binding<V> { return Binding(get: { c[keyPath: path] }, set: { c[keyPath: path] = $0 }) }

    @ViewBuilder private var content: some View {
        switch control {
        case let c as CSTextBox: CSTextBoxView(box: c)
        case let c as CSButton:
            Button { c.pressed() } label: { Text(c.text).frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent)
                .tint(c.backColor?.color)
        case let c as CSCheckBox: Toggle(c.text, isOn: bind(c, \.checked))
        case let c as CSRadioButton:
            Button { c.checked = true } label: { Label(c.text, systemImage: c.checked ? "largecircle.fill.circle" : "circle") }
        case let c as CSComboBox:
            Picker(c.name, selection: bind(c, \.selectedIndex)) {
                Text("").tag(-1)
                ForEach(0..<c.items.count, id: \.self) { i in Text(c.label(i)).tag(i) }
            }
            .pickerStyle(.menu)
        case let c as CSListBox: CSListBoxView(box: c)
        case let c as CSNumeric:
            Stepper(CS.str(c.value), onIncrement: { c.value = Swift.min(c.maximum, c.value + c.increment) }, onDecrement: { c.value = Swift.max(c.minimum, c.value - c.increment) })
        case let c as CSSlider:
            Slider(value: Binding(get: { Double(c.value) }, set: { c.value = Int($0.rounded()) }), in: Double(c.minimum)...Double(Swift.max(c.minimum + 1, c.maximum)))
        case let c as CSProgress where c.style == .marquee: ProgressView()
        case let c as CSProgress: ProgressView(value: Double(c.value - c.minimum), total: Double(Swift.max(1, c.maximum - c.minimum)))
        case let c as CSDatePicker: DatePicker(c.name, selection: bind(c, \.value), displayedComponents: .date).labelsHidden()
        case let c as CSPanel:
            VStack(alignment: .leading, spacing: 12) {
                if c.text != "" { Text(c.text).font(.headline) }
                ForEach(c.shown) { AnyView(CSControlView(control: $0)) }
            }
            .padding(c.backColor == nil ? 0 : 8)
            .background(c.backColor?.color ?? Color.clear)
        default:
            Text(control.text).background(control.backColor?.color ?? Color.clear).onTapGesture { control.tapped() }
        }
    }
}

//## CSListBoxView imports=SwiftUI
struct CSListBoxView: View {
    @ObservedObject var box: CSListBox
    /// The row tapped last. Changing it draws the list again, so the highlight always follows the finger.
    @State private var touched = (row: -1, count: 0)
    var body: some View {
        let selected = touched.count >= 0 ? box.selectedIndex : -1
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<box.items.count, id: \.self) { i in
                Text(box.label(i))
                    .foregroundColor(selected == i ? Color.white : box.foreColor?.color ?? Color.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(selected == i ? Color.accentColor : Color.clear)
                    // The whole row, not only its letters.
                    .contentShape(Rectangle())
                    .onTapGesture { box.tappedRow(i); touched = (row: i, count: touched.count + 1) }
                    .accessibilityAddTraits(selected == i ? [.isButton, .isSelected] : .isButton)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)).allowsHitTesting(false))
    }
}

//## CSTextBoxView imports=SwiftUI
struct CSTextBoxView: View {
    @ObservedObject var box: CSTextBox
    private var text: Binding<String> { return Binding(get: { box.text }, set: { if !box.readOnly { box.text = String($0.prefix(box.maxLength)) } }) }
    var body: some View {
        if box.multiline {
            TextEditor(text: text).frame(minHeight: 120).overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)))
        } else if box.password {
            SecureField(box.placeholder, text: text).textFieldStyle(.roundedBorder).onSubmit { box.pressEnter() }
        } else {
            TextField(box.placeholder, text: text).textFieldStyle(.roundedBorder).autocorrectionDisabled().onSubmit { box.pressEnter() }
        }
    }
}
