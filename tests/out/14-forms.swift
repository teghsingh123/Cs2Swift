// Converted from 14-forms.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: Program.main()

import Foundation
import SwiftUI

class MainForm: CSForm {
    private let _name: CSTextBox = CSTextBox()
    private var result: CSLabel? = nil
    private let go: CSButton = CSButton()
    private let list: CSListBox = CS.with(CSListBox(), { $0.top = 120; $0.width = 200 })
    private let loud: CSCheckBox = CS.with(CSCheckBox(), { $0.text = "Loud"; $0.top = 60 })
    private let kind: CSComboBox = CS.with(CSComboBox(), { $0.top = 80 })
    private let timer: CSTimer = CSTimer()
    private var clicks: Int = 0

    override init() {
        super.init()
        //= self.text = "Greeter"
        self.text = "Greeter"
        self.size = CSSize(300, 400)
        //! SwiftUI decides this itself
        // Left out, it has no meaning on an iPhone: StartPosition = FormStartPosition.CenterScreen
        self._name.setBounds(10, 10, 200, 24)
        self.result = CS.with(CSLabel(), { $0.location = CSPoint(10, 100); $0.foreColor = CSColor(0, 0, 255) })
        self.go.text = "Go"
        self.go.top = 40
        self.go.backColor = CSColor(0, 120, 215)
        self.go.font = CSFont("Segoe UI", 10.0, FontStyle.bold)
        //= self.go.click.append(
        self.go.click.append(self.go_Click)
        // Left out, it has no meaning on an iPhone: go.Anchor = AnchorStyles.Top | AnchorStyles.Left
        self.loud.changed.append({ s, e in self.greet() })
        self.kind.items.addRange((["Hello", "Bye"] as [Any]))
        self.kind.selectedIndex = 0
        //! count in seconds
        self.timer.interval = 1000
        self.timer.tick.append({ _, _ in self.text = CS.format(Date(), "HH:mm:ss") })
        self.timer.start()
        self.controls.add(self._name)
        self.controls.addRange(([self.go, self.result!, self.list, self.loud, self.kind] as [CSControl]))
        self.load.append({ s, e in self._name.focus() })
    }

    private func go_Click(_ sender: Any?, _ e: EventArgs) {
        self.clicks += 1
        //! The code goes on at once
        if self._name.text.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            CSScreen.message("Type a name first.", "Greeter")
            return
        }
        self.greet()
        self.list.items.add("\(self._name.text) \(self.clicks)")
        (sender! as! CSButton).enabled = self.clicks < 5
        self._name.clear()
    }

    private func greet() {
        let text: String = "\(CS.str(self.kind.selectedItem)) \(self._name.text)"
        self.result!.text = self.loud.checked ? "\(text.uppercased())!" : text
        self.result!.visible = self._name.text != ""
    }
}

enum Program {

    static func main() {
        CS.unused(nil)
        //= CSScreen.run(
        CSScreen.run(MainForm())
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    /// For "new Person { Name = ... }".
    static func with<T>(_ value: T, _ change: (inout T) throws -> Void) rethrows -> T {
        var copy = value
        try change(&copy)
        return copy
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

    static func unused(_ value: Any?) { }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
    }

    /// object.Equals: equal values, or the same object.
    static func same(_ a: Any?, _ b: Any?) -> Bool {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil }
        guard let y = CS.plain(b), type(of: x) == type(of: y) else { return false }
        if let h = x as? AnyHashable, let k = y as? AnyHashable { return h == k }
        return type(of: x) is AnyClass && (x as AnyObject) === (y as AnyObject)
    }

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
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

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
    }
}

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

class CSLabel: CSControl { }

class CSButton: CSControl {
    /// When it is not None, a click closes the form with this result.
    var dialogResult = DialogResult.none
    func pressed() {
        fire(click)
        if dialogResult != .none, let f = form { f.dialogResult = dialogResult; CSScreen.close(f) }
    }
}

class CSListBox: CSControl {
    lazy var items = CSListItems(self)
    /// The property of the items that is shown, as DisplayMember.
    var displayMember = "" { didSet { redraw() } }
    func label(_ i: Int) -> String {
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

class CSCheckBox: CSControl {
    var checked = false { didSet { if checked != oldValue { redraw(); fire(changed) } } }
}

class CSComboBox: CSListBox { }

class CSTimer {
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
}

struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
}

struct CSPoint: Hashable {
    var x: Int, y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}

struct CSColor: Hashable {
    let r: Int, g: Int, b: Int, a: Int
    init(_ r: Int, _ g: Int, _ b: Int, _ a: Int = 255) { (self.r, self.g, self.b, self.a) = (r, g, b, a) }
    var color: Color { return Color(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255) }
}

class CSFont {
    let name: String, size: Float, style: FontStyle
    init(_ name: String, _ size: Float, _ style: FontStyle = []) { (self.name, self.size, self.style) = (name, size, style) }
    /// Windows counts in points of 1/72 inch on a screen of 96 dots; 9 there looks like 17 on a phone.
    var font: Font {
        let f = Font.system(size: CGFloat(size) * 17 / 9, weight: style.contains(.bold) ? .bold : .regular)
        return style.contains(.italic) ? f.italic() : f
    }
}

struct FontStyle: OptionSet {
    let rawValue: Int
    static let regular: FontStyle = []
    static let bold = FontStyle(rawValue: 1)
    static let italic = FontStyle(rawValue: 2)
    static let underline = FontStyle(rawValue: 4)
    static let strikeout = FontStyle(rawValue: 8)
}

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
            case "click", "doubleclick", "mouseclick": click.append(h)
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

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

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
        onMain { shared.messages.append(CSMessage(text: text, title: title)) }
        return .ok
    }
    @discardableResult static func message(_ text: String, _ title: String, _ buttons: MessageBoxButtons) throws -> DialogResult {
        if buttons != .ok { throw NotSupportedException("A question with several buttons cannot wait for the answer: " + text) }
        return message(text, title)
    }
}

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

typealias EventHandler = (Any?, EventArgs) throws -> Void

enum DialogResult { case none, ok, cancel, abort, retry, ignore, yes, no, tryAgain, `continue` }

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

/// An object whose properties and methods can be found by name while the app runs, as PowerShell does with .NET objects.
/// Names arrive in lower case.
protocol CSDynamic: AnyObject {
    /// nil: there is no such property. .some(nil): the property is null.
    func csGet(_ name: String) -> Any??
    /// false: there is no such property, or it cannot be changed.
    func csSet(_ name: String, _ value: Any?) throws -> Bool
    /// nil: there is no such method.
    func csCall(_ name: String, _ args: [Any?]) throws -> Any??
    /// The names of the properties worth showing.
    var csNames: [String] { get }
}
extension CSDynamic {
    func csSet(_ name: String, _ value: Any?) throws -> Bool { return false }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? { return nil }
    var csNames: [String] { return [] }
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

class CSNumeric: CSControl {
    var minimum: Decimal = 0 { didSet { redraw() } }
    var maximum: Decimal = 100 { didSet { redraw() } }
    var increment: Decimal = 1
    var value: Decimal = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

class CSProgress: CSControl {
    var minimum = 0 { didSet { redraw() } }
    var maximum = 100 { didSet { redraw() } }
    var step = 10
    var style = ProgressBarStyle.blocks { didSet { redraw() } }
    var value = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
    func performStep() { value = Swift.min(maximum, value + step) }
}

class CSDatePicker: CSControl {
    var value = Date() { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

class InvalidCastException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified cast is not valid." }
}

struct CSMessage {
    let text: String, title: String
}

enum MessageBoxButtons { case ok, okCancel, abortRetryIgnore, yesNoCancel, yesNo, retryCancel, cancelTryContinue }

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

enum Keys: Int, CSEnum {
    case none = 0, back = 8, tab = 9, enter = 13, escape = 27, space = 32, left = 37, up = 38, right = 39, down = 40, delete = 46
    var description: String {
        switch self { case .none: return "None"; case .back: return "Back"; case .tab: return "Tab"; case .enter: return "Enter"; case .escape: return "Escape"; case .space: return "Space"; case .left: return "Left"; case .up: return "Up"; case .right: return "Right"; case .down: return "Down"; case .delete: return "Delete" }
    }
}

enum ProgressBarStyle { case blocks, continuous, marquee }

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
        case let c as CSListBox:
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<c.items.count, id: \.self) { i in
                    Button { c.selectedIndex = i } label: { Text(c.label(i)).frame(maxWidth: .infinity, alignment: .leading).padding(8) }
                        .background(c.selectedIndex == i ? Color.accentColor.opacity(0.2) : Color.clear)
                }
            }
            .frame(minHeight: 40)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5)))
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
            Text(control.text).background(control.backColor?.color ?? Color.clear).onTapGesture { control.fire(control.click) }
        }
    }
}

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

class CSSlider: CSProgress {
    override init() { super.init(); maximum = 10 }
}

class CSPanel: CSControl { }
