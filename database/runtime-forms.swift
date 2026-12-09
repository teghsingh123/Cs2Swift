// Windows Forms on SwiftUI. See runtime-core.swift for how this file works.
// The classes keep what the program sets; CSFormView draws it and draws again after every change.

//## CSControl imports=SwiftUI
class CSControl: NSObject, ObservableObject, Identifiable {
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
    var textChanged = [EventHandler]()
    var changed = [EventHandler]()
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
    func fire(_ handlers: [EventHandler]) {
        do { for h in handlers { try h(self, EventArgs()) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
    }
    /// From top to bottom, and from left to right when two controls are at the same height.
    var shown: [CSControl] {
        return controls.all.enumerated().filter { $0.element.visible }
            .sorted { ($0.element.top, $0.element.left, $0.offset) < ($1.element.top, $1.element.left, $1.offset) }.map { $0.element }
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
    var dialogResult = DialogResult.none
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
class CSButton: CSControl { }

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

//## CSItems
class CSItems {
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
    lazy var items = CSItems(self)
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
    var value = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
    func performStep() { value = Swift.min(maximum, value + step) }
}

//## CSSlider
class CSSlider: CSProgress {
    override init() { super.init(); maximum = 10 }
}

//## CSDatePicker
class CSDatePicker: CSControl {
    var value = Date() { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

//## CSTimer
class CSTimer {
    var tick = [EventHandler]()
    var interval = 100 { didSet { if enabled { stop(); start() } } }
    private var timer: Timer?
    var enabled: Bool { get { return timer != nil } set { if newValue { start() } else { stop() } } }
    func start() {
        if timer != nil { return }
        timer = Timer.scheduledTimer(withTimeInterval: Double(interval) / 1000, repeats: true) { _ in
            do { for h in self.tick { try h(self, EventArgs()) } } catch { CSScreen.message(CS.exception(error).message, "Error") }
        }
    }
    func stop() { timer?.invalidate(); timer = nil }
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

//## CSSize
struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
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
    static func close(_ form: CSForm) { onMain { if shared.forms.count > 1 { shared.forms.removeAll { $0 === form } } } }
    @discardableResult static func message(_ text: String, _ title: String = "") -> DialogResult {
        onMain { shared.messages.append(CSMessage(text: text, title: title)) }
        return .ok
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
        Group {
            if let form = screen.forms.last { CSFormView(form: form, canClose: screen.forms.count > 1).id(ObjectIdentifier(form)) }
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
            .toolbar { ToolbarItem(placement: .cancellationAction) { if canClose { Button("Close") { CSScreen.close(form) } } } }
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
            Button { c.fire(c.click) } label: { Text(c.text).frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent)
                .tint(c.backColor?.color)
        case let c as CSCheckBox: Toggle(c.text, isOn: bind(c, \.checked))
        case let c as CSRadioButton:
            Button { c.checked = true } label: { Label(c.text, systemImage: c.checked ? "largecircle.fill.circle" : "circle") }
        case let c as CSComboBox:
            Picker(c.name, selection: bind(c, \.selectedIndex)) {
                Text("").tag(-1)
                ForEach(0..<c.items.count, id: \.self) { i in Text(CS.str(c.items[i])).tag(i) }
            }
            .pickerStyle(.menu)
        case let c as CSListBox:
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<c.items.count, id: \.self) { i in
                    Button { c.selectedIndex = i } label: { Text(CS.str(c.items[i])).frame(maxWidth: .infinity, alignment: .leading).padding(8) }
                        .background(c.selectedIndex == i ? Color.accentColor.opacity(0.2) : Color.clear)
                }
            }
            .frame(minHeight: 40)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)))
        case let c as CSNumeric:
            Stepper(CS.str(c.value), onIncrement: { c.value = Swift.min(c.maximum, c.value + c.increment) }, onDecrement: { c.value = Swift.max(c.minimum, c.value - c.increment) })
        case let c as CSSlider:
            Slider(value: Binding(get: { Double(c.value) }, set: { c.value = Int($0.rounded()) }), in: Double(c.minimum)...Double(Swift.max(c.minimum + 1, c.maximum)))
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
            Text(control.text).background(control.backColor?.color ?? Color.clear).onTapGesture { control.fire(control.click) }
        }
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
            SecureField(box.placeholder, text: text).textFieldStyle(.roundedBorder)
        } else {
            TextField(box.placeholder, text: text).textFieldStyle(.roundedBorder).autocorrectionDisabled()
        }
    }
}
