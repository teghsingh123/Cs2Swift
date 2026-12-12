// Converted from 19-ps2cs.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main([])

import AVFoundation
import Foundation

enum Program {
    static var state: Hashtable!

    static func main(_ args: [String]) throws {
        let given: Hashtable = try PS.readArgs(args, ["Verbose?"])
        let verbose: Bool = try PS.`true`(given["Verbose"])
        let movie: Any = PSObj(["Title", "Night Train", "Year", 1999, "Tags", ["drama", "rail"]])
        try PS.set(movie, "Year", 2001)
        // A regex group by name, read by name, as $m.Groups["full"].Value does.
        let m1: CSMatch = try CSRegex("^https://(?:a\\.cc/(?<full>api/(?<rest>\\w+))|b\\.cc/(?<full>api/(?<rest>\\w+)))$").match("https://b.cc/api/xyz")
        try print("\(PS.str(PS.get(PS.index(m1.groups, "full"), "Value"))) \(PS.str(PS.get(PS.index(m1.groups, "rest"), "Value"))) \(PS.str(PS.get(PS.index(m1.groups, 0), "Success")))")
        // Query text built item by item, as $q = [Web.HttpUtility]::ParseQueryString(''); $q["a"] = 1 does.
        var q1: NameValueCollection = CS.parseQuery("")
        try PS.setIndex(&q1, "a", 1)
        try PS.setIndex(&q1, "b", "x y")
        try print("\(PS.str(q1)) \(PS.str(PS.index(q1, "a")))")
        for item in PS.each(movie) {
            _ = try PS.addMember(item, "NoteProperty", "Rating", 7.5, false)
        }
        try print(PS.hostText("\(PS.str(PS.get(movie, "Title"))) (\(PS.str(PS.get(movie, "Year")))) \(PS.str(PS.get(movie, "Rating")))"))
        try print(PS.hostText("Tags: \(PS.str(PS.get(PS.get(movie, "Tags"), "Count"))) first=\(PS.str(PS.index(PS.get(movie, "Tags"), 0))) last=\(PS.str(PS.index(PS.get(movie, "Tags"), -1)))"))
        try print(PS.hostText("Upper: \(PS.str(PS.call(PS.get(movie, "Title"), "ToUpper", []))) \(PS.str(PS.call(PS.call(PS.get(movie, "Title"), "Substring", [0, 5]), "Trim", []))) \(PS.str(PS.call(PS.get(movie, "Title"), "StartsWith", ["Night"])))"))
        try PS.writeHost("Padded: [\(CS.padRight("ab", 4))]", ConsoleColor.yellow, nil, false == false, " ")
        let table: Hashtable = PS.hash(["b", 2, "a", 1])
        table["c"] = 3
        try PS.set(table, "d", 4)
        try print(PS.hostText("Table: \(table.count) \(PS.str(table["a"])) \(PS.str(PS.get(table, "c"))) \(PS.str(table.has("d")))"))
        let data: Any = try PS.fromJson("{\"results\":[{\"id\":7,\"title\":\"One\",\"release_date\":\"2020-05-01\"},{\"id\":9,\"title\":\"Two\"}]}", false)
        for r in try PS.each(PS.get(data, "results")) {
            try print(PS.hostText("Result \(PS.str(PS.get(r, "id"))): \(PS.str(PS.get(r, "title"))) \(PS.str(PS.get(r, "release_date")))"))
        }
        let ids: Any = try PS.collect(PS.forEach(PS.each(PS.get(data, "results")), { item in try PS.get(item, "id") }))
        print(PS.hostText("Ids: \(PS.strings(ids).joined(separator: ","))"))
        try print(PS.hostText(PS.toJson(PS.one(PS.index(PS.get(data, "results"), 0)), 2, true)))
        let n: Double = try 42.0 + (PS.to("0.5") as Double)
        let when: Date = try (PS.to("2024-03-05") as Date)
        print(PS.hostText("Number \(PS.str(n)), year \(Calendar.current.component(.year, from: when)), \(Swift.max(3, 9)) \(Swift.min(3, 9))"))
        let span: TimeSpan = TimeSpan(Double(90))
        print(PS.hostText("Span \(PS.str(span.totalSeconds / 60))"))
        let folder: String = PS.joinPath(NSTemporaryDirectory(), ["ps2cs-test"])
        _ = try PS.newItem(folder, nil, "Directory", nil, true)
        try PS.setContent(PS.joinPath(folder, ["a.txt"]), "hello")
        for f in try PS.getChildItem(folder) {
            try print(PS.hostText("File \(PS.str(PS.get(f, "Name"))) \(PS.str(PS.get(f, "Length"))) \(PS.str(PS.get(f, "BaseName")))"))
        }
        if try PS.testPath(PS.joinPath(folder, ["a.txt"])) {
            try PS.removeItem(folder, true, true)
        }
        try print(PS.hostText("Gone: \(PS.str(!PS.testPath(folder)))"))
        PS.quiet({ try PS.setItemProperty("HKCU:\\Software\\Ps2CsTest", "Volume", 5, nil) })
        let volume: Any? = try PS.get(PS.collect(PS.quietStream({ try PS.getItemProperty("HKCU:\\Software\\Ps2CsTest", nil) })), "Volume")
        print(PS.hostText("Saved volume: \(PS.str(volume))"))
        let os: Any = try PS.collect(PS.cim("Win32_OperatingSystem"))
        try print(PS.hostText("System: \(PS.str(CS.plain(PS.get(os, "Caption")) != nil))"))
        let curl: Any = PS.collect(PS.quietStream({ try PS.getCommand("curl.exe") }))
        if try PS.`true`(curl) && verbose {
            try PS.exec("curl.exe", ["--version"])
        }
        let p: Any = try PS.collect(PS.getProcess(nil, CSProcess.current.id))
        try print(PS.hostText("Process name known: \(PS.str(PS.compare(PS.get(p, "ProcessName"), { x2 in try PS.ne(x2, "") })))"))
        let block: Any = Block({ (blockArgs: [Any], item: Any?, output: PSOutput) throws -> Void in
            let x: Any? = try PS.index(blockArgs, 0)
            try output.write(PS.mul(x, 2))
        })
        try print(PS.hostText("Block: \(PS.str(PS.invoke(block, [21])))"))
        Program.state = PS.hash(["Count", 0])
        let space: Any = PSRunspace()
        try PS.set(space, "ApartmentState", "STA")
        // $space.Open()   (not needed in C#)
        (space as! PSRunspace).setVariable("state", Program.state)
        let worker: Any = PSWorker()
        try PS.set(worker, "Runspace", space)
        PS.void((worker as! PSWorker).addScript(Block({ (blockArgs: [Any], item: Any?, output: PSOutput) throws -> Void in
            let state2: Any? = try PS.get(item, "state")
            try PS.set(state2, "Count", 5)
        })))
        let job: Any = (worker as! PSWorker).beginInvoke()
        while try !PS.`true`(PS.get(job, "IsCompleted")) {
            Thread.sleep(forTimeInterval: Double(20) / 1000)
        }
        print(PS.hostText("Worker count: \(Program.state.count)"))
        // Add-Type -AssemblyName PresentationFramework   (a reference when compiling, see the top of this file)
        let xaml: XmlDocument? = try (PS.to("<Window xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\" xmlns:x=\"http://schemas.microsoft.com/winfx/2006/xaml\" Title=\"Player\" Width=\"640\" Height=\"360\">\n  <Grid x:Name=\"Root\" Background=\"Black\">\n    <MediaElement x:Name=\"Media\" LoadedBehavior=\"Manual\" />\n    <StackPanel Orientation=\"Horizontal\" VerticalAlignment=\"Bottom\">\n      <Button x:Name=\"BtnPlay\" Content=\"Play\" Width=\"60\" />\n      <Slider x:Name=\"VolBar\" Minimum=\"0\" Maximum=\"1\" Value=\"0.5\" Width=\"100\" />\n      <TextBlock x:Name=\"Status\" Foreground=\"White\" Text=\"Ready\" />\n    </StackPanel>\n  </Grid>\n</Window>") as XmlDocument?)
        let win: Any = try CSXaml.load(xaml!)
        var ui: Hashtable = PS.hash([])
        for name in PS.each(["Root", "Media", "BtnPlay", "VolBar", "Status"]) {
            try PS.setIndex(&ui, name, PS.call(win, "FindName", [name]))
        }
        try PS.out(PS.call(PS.get(ui, "BtnPlay"), "Add_Click", [
            Block({ (blockArgs: [Any], item: Any?, output: PSOutput) throws -> Void in
            try PS.set(PS.get(ui, "Status"), "Text", "Playing")
            try output.write(PS.call(PS.get(ui, "Media"), "Play", []))
        })
        ]))
        try PS.set(PS.get(ui, "VolBar"), "Value", 0.8)
        try PS.set(PS.get(ui, "Media"), "Volume", PS.get(PS.get(ui, "VolBar"), "Value"))
        try print(PS.hostText("Window: \(PS.str(PS.get(win, "Title"))) \(PS.str(PS.get(PS.get(ui, "Status"), "Text"))) \(PS.str(PS.get(PS.get(ui, "Media"), "Volume")))"))
        let accent: Any = try CSBrushConverter().convertFrom("#3B9EFF")
        if verbose {
            _ = try PS.call(win, "ShowDialog", [])
        }
        print(PS.hostText("Done"))
    }
}

/// An object with named properties, like [pscustomobject]. The names do not care about capitals.
final class PSObj: CustomStringConvertible, CSDynamic, CSMakeable {
    static func csMake(_ args: [Any?]) throws -> Any? { return PSObj(args.map { $0 as Any }) }
    var names = [String]()
    private var values = [String: Any]()
    init(_ pairs: [Any] = []) {
        var i = 0
        while i + 1 < pairs.count { self[CS.str(pairs[i])] = pairs[i + 1]; i += 2 }
    }
    subscript(_ name: String?) -> Any? {
        get { return CS.plain(values[(name ?? "").lowercased()]) }
        set {
            let n = name ?? ""
            if values[n.lowercased()] == nil { names.append(n) }
            values[n.lowercased()] = newValue ?? (nil as Any?) as Any
        }
    }
    func has(_ name: String?) -> Bool { return values[(name ?? "").lowercased()] != nil }
    func remove(_ name: String) {
        if values.removeValue(forKey: name.lowercased()) != nil { names.removeAll { $0.lowercased() == name.lowercased() } }
    }
    var description: String { return "@{" + names.map { $0 + "=" + ((try? PS.str(self[$0])) ?? "") }.joined(separator: "; ") + "}" }
    func csGet(_ n: String) -> Any?? { return has(n) ? .some(self[n]) : nil }
    func csSet(_ n: String, _ value: Any?) throws -> Bool { if !has(n) { return false }; self[n] = value; return true }
    var csNames: [String] { return names }
}

/// A script block kept as a value.
class Block {
    private var body: ([Any], Any?, PSOutput) throws -> Void

    init(_ body: @escaping ([Any], Any?, PSOutput) throws -> Void) {
        self.body = body
    }

    func run(_ item: Any?, _ args: [Any] = []) throws -> Any {
        let o = PSOutput()
        try self.body(args, item, o)
        return o.result()
    }

    func invoke(_ args: [Any] = []) throws -> Any {
        return try self.run(nil, args)
    }

        /// Wraps the block so that it can handle an event or a callback.
        func toDelegate(_ type_: Any.Type) throws -> Any {
            let made: [Any] = [
                { (s: Any?, e: EventArgs) throws -> Void in _ = try self.callback([s as Any, e]) } as EventHandler,
                { () throws -> Void in _ = try self.callback([]) } as () throws -> Void,
                { (x: Any?) throws -> Void in _ = try self.callback([x as Any]) } as (Any?) throws -> Void,
                { (x: Any?) throws -> Any in try self.callback([x as Any]) as Any } as (Any?) throws -> Any,
                { (x: Any?) throws -> Any? in try self.callback([x as Any]) } as (Any?) throws -> Any?,
                { (x: Any?) throws -> Bool in let r = CS.plain(try self.callback([x as Any])); return r as? Bool ?? (r != nil) } as (Any?) throws -> Bool,
                { (a: Any?, b: Any?) throws -> Void in _ = try self.callback([a as Any, b as Any]) } as (Any?, Any?) throws -> Void,
                { () throws -> Any? in try self.callback([]) } as () throws -> Any?,
            ]
            if let d = made.first(where: { type(of: $0) == type_ }) { return d }
            throw InvalidCastException("A script block cannot be used as " + String(describing: type_) + " in Swift.")
        }

    func callback(_ args: [Any]) throws -> Any {
        let r: Any = try self.run(args.count > 1 ? args[1] : args.count > 0 ? args[0] : (nil as Any?) as Any, args)
        return r
    }
}

/// The settings and variables for a block that runs in the background; see PSWorker.
class PSRunspace {
    var apartmentState: Any? = nil
    let variables: PSObj = PSObj([])

    /// Give the block a variable. It gets the same object, not a copy.
    func setVariable(_ name: String, _ value: Any?) {
        do {
            objc_sync_enter(self.variables)
            defer { objc_sync_exit(self.variables) }
            self.variables[name] = value
        }
    }

    func close() {
    }

    func dispose() {
    }
}

/// Runs a block on a thread of its own. Close and Dispose do not stop it; the block ends by itself or with the program.
class PSWorker {
    private var script: Block? = nil
    var runspace: Any? = nil
    var error: Exception? = nil

    func addScript(_ b: Block) -> PSWorker {
        self.script = b
        return self
    }

        /// Runs the block on a thread of its own.
        func beginInvoke() -> Any {
            let space = runspace as? PSRunspace
            let done = CSAsyncResult()
            let t = Thread {
                do { _ = try self.script?.run(space?.variables, []) }
                catch {
                    self.error = CS.exception(error)
                    // PowerShell keeps a background script's error to itself; on a phone it is also written to programs.txt in Documents.
                    if let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                        let log = folder.appendingPathComponent("programs.txt")
                        if !FileManager.default.fileExists(atPath: log.path) { FileManager.default.createFile(atPath: log.path, contents: nil) }
                        if let h = try? FileHandle(forWritingTo: log) { h.seekToEndOfFile(); h.write(Data(("--- " + ISO8601DateFormatter().string(from: Date()) + "  background script\n" + CS.exception(error).message + "\n").utf8)); try? h.close() }
                    }
                }
                done.finish()
            }
            t.start()
            return done
        }

    func dispose() {
    }
}

/// Collects what a function or block outputs.
class PSOutput {
    private var list: [Any] = [Any]()

    func write(_ value: Any?) {
        if CS.plain(value) == nil {
            self.list.append((nil as Any?) as Any)
        } else {
            for o in PS.each(value) {
                self.list.append(o)
            }
        }
    }

    func result() -> Any {
        return self.list.count == 0 ? (nil as Any?) as Any : self.list.count == 1 ? self.list[0] : self.list as Any
    }

    var items: [Any] {
        return self.list
    }
}

/// A property to show, sort or select by; possibly computed.
class Prop {
    var name: String
    var format: String? = nil
    var value: (Any?) throws -> Any
    var descending: Bool? = nil
    var right: Bool? = nil
    var width: Int = 0

    init(_ name: String, _ value: ((Any?) throws -> Any)?, _ descending: Bool? = nil, _ format: String? = nil, _ width: Int = 0, _ right: Bool? = nil) {
        self.name = name
        self.value = value ?? { o in try PS.get(o, name) }
        self.descending = descending
        self.format = format
        self.width = width
        self.right = right
    }
}

enum PS {

    /// Read "-Name value" command-line arguments. Names ending in ? are switches.
    static func readArgs(_ args: [String], _ names: [String] = []) throws -> Hashtable {
        let r: Hashtable = PS.hash([])
        var free = [String]()
        let plain: [String] = CS.select(names, { n in CS.trim(n, ["?"], start: false) })
        do {
            var i = 0
            var first = true
            while true {
                if first { first = false } else {
                    i += 1
                }
                if !(i < args.count) { break }
                let m: CSMatch = try CSRegex("^-([A-Za-z_]\\w*)(?::(.*))?$").match(args[i])
                var hits: [String] = m.success ? CS.filter(plain, { n in CS.compare(n, m.groups[1].value, StringComparison.ordinalIgnoreCase) == 0 }) : [String]()
                if m.success && hits.count == 0 {
                    hits = CS.filter(plain, { n in CS.startsWith(n, m.groups[1].value, StringComparison.ordinalIgnoreCase) })
                }
                if hits.count != 1 {
                    if m.success {
                        throw ArgumentException("Unknown parameter \(args[i])")
                    }
                    free.append(args[i])
                    continue
                }
                let isSwitch: Bool = CS.endsWith(names[plain.firstIndex(of: hits[0]) ?? -1], "?")
                let given: String? = m.groups[2].success ? m.groups[2].value : nil
                if isSwitch {
                    try r[hits[0]] = (given == nil || !CSRegex("^(\\$?false|0)$", RegexOptions.ignoreCase).isMatch(given!))
                } else if given != nil {
                    r[hits[0]] = given
                } else if i + 1 < args.count {
                    r[hits[0]] = args[CS.preIncrement(&i)]
                } else {
                    throw ArgumentException("Parameter \(args[i]) needs a value.")
                }
            }
        }
        for n in (CS.filter(names, { n in !CS.endsWith(n, "?") && !r.has(n) })) {
            if free.count == 0 {
                break
            }
            r[n] = free[0]
            free.remove(at: 0)
        }
        return r
    }

    /// PowerShell's idea of true: not null, not zero, not empty.
    static func `true`(_ v: Any?) throws -> Bool {
        if CS.plain(v) == nil {
            return false
        }
        if v is Bool {
            return v! as! Bool
        }
        let s: String? = v as? String
        if s != nil {
            return CS.length(s!) > 0
        }
        if v is Unicode.Scalar {
            return Int((v! as! Unicode.Scalar).value) != 0
        }
        if CS.isPrimitive(CS.typeOf(v!)) || v is Decimal {
            return try CS.realNumber(v) != 0.0
        }
        if v is CSItems && !(v is CSMap) && !(v is XmlNode) {
            var n = 0
            var first: Any? = nil
            for item in (v as! CSItems?)!.csItems {
                let o: Any? = item
                if CS.postIncrement(&n) == 0 {
                    first = o
                } else {
                    return true
                }
            }
            return try n == 1 && (first is CSList ? (first! as! CSList).csCount > 0 : PS.`true`(first))
        }
        return true
    }

        static func set(_ o: Any?, _ name: String, _ value: Any?) throws {
            guard let o = CS.plain(o) else { throw InvalidOperationException("The property '" + name + "' cannot be set on null.") }
            let n = name.lowercased()
            if let ps = o as? PSObj {
                if !ps.has(name) { throw InvalidOperationException("The property '" + name + "' cannot be found on this object.") }
                ps[name] = value; return
            }
            if try CSReflect.set(o, n, value) { return }
            if let d = o as? CSMap { try d.put(name, value); return }
            if let x = o as? XmlElement {
                if x.hasAttribute(name) { x.setAttribute(name, try PS.str(value)); return }
                if let c = x.childNodes.first(where: { $0.name.lowercased() == n }) as? XmlElement { c.innerText = try PS.str(value); return }
            }
            if PS.isList(o) { for e in PS.each(o) { try PS.set(e, name, value) }; return }
            throw InvalidOperationException("The property '" + name + "' cannot be found on this object, or cannot be changed in Swift.")
        }

    /// Enumerate a value the way a pipeline does: lists item by item, anything else once, null not at all.
    static func each(_ value: Any?) -> [Any] {
        var items: [Any] = []
        if CS.plain(value) == nil {
            return items
        }
        // $hashtable.GetEnumerator()
        let run: CSIterator? = value as? CSIterator
        if run != nil && !(value is CSItems) {
            while run!.moveNext() {
                items.append(run!.current as Any)
            }
            return items
        }
        let e: CSItems? = value as? CSItems
        if e == nil || value is String || value is CSMap || value is XmlNode {
            items.append(value as Any)
            return items
        }
        for item in e!.csItems {
            let o: Any? = item
            items.append(o as Any)
        }
        return items
    }

    /// Add-Member.
    static func addMember(_ o: Any?, _ type_: String, _ name: String, _ value: Any?, _ force: Bool) throws -> Any? {
        var value = value
        let p: PSObj? = o as? PSObj
        if p == nil {
            throw InvalidOperationException("Add-Member works on custom objects only in the C# version, not on \(CS.plain(o) == nil ? "null" : String(describing: CS.typeOf(o!))).")
        }
        if p!.has(name) && !force {
            throw InvalidOperationException("Cannot add a member with the name \"\(name)\" because a member with that name already exists.")
        }
        if CS.compare(type_, "ScriptProperty", StringComparison.ordinalIgnoreCase) == 0 && value is Block {
            value = try (value! as! Block).run(o, [o as Any])
        }
        if CS.compare(type_, "AliasProperty", StringComparison.ordinalIgnoreCase) == 0 {
            value = p![PS.str(value)]
        }
        p![name] = value
        return o
    }

    /// Text as Write-Host shows it: hashtables as name=value pairs.
    static func hostText(_ v: Any?) -> String {
        if v is CSMap {
            return CS.join(" ", CS.select(CS.cast((v! as! CSMap).csKeys.csItems, to: Any.self), { k in "[\(PS.str(k)), \(PS.str((v as! CSMap?)!.lookUp(k)))]" }))
        }
        if v is Double || v is Float || v is Date {
            return CS.str(v)
        }
        if v is CSItems && !(v is String) && !(v is XmlNode) {
            return CS.join(" ", CS.select(PS.each(v), PS.hostText))
        }
        return PS.str(v)
    }

    /// Convert to text the way "$value" does.
    static func str(_ v: Any?) -> String {
        if CS.plain(v) == nil {
            return ""
        }
        let s: String? = v as? String
        if s != nil {
            return s!
        }
        if v is FileSystemInfo {
            return (v! as! FileSystemInfo).fullName
        }
        if v is Exception {
            return (v! as! Exception).message
        }
        if v is XmlElement || v is XmlDocument {
            return v is XmlElement && !(v! as! XmlElement).hasChildNodes ? "" : CS.str(v)
        }
        if v is CSItems && !(v is CSMap) {
            return CS.join(" ", CS.select(PS.each(v), PS.str))
        }
        if v is CSFormattable {
            return CS.formatted(v! as! CSFormattable, nil)
        }
        return CS.str(v)
    }

        /// Read a property by name: of an object, a hashtable, XML, or every element of a list.
        static func get(_ o: Any?, _ name: String?) throws -> Any? {
            let name = name ?? "", n = name.lowercased(), count = n == "count" || n == "length"
            guard let o = CS.plain(o) else { return count ? 0 : nil }
            if let ps = o as? PSObj, ps.has(name) { return ps[name] }
            if let d = o as? CSMap, d.has(name) { return d.lookUp(name) }
            if let x = o as? XmlNode {
                var found = [Any]()
                for a in x.attributes ?? [] where a.name.lowercased() == n { found.append(a.value as Any) }
                for c in x.childNodes where c.name.lowercased() == n {
                    if c is XmlText { found.append(c.value as Any) }
                    else if c is XmlElement && (c.attributes ?? []).isEmpty && c.childNodes.allSatisfy({ $0 is XmlText || $0 is XmlCDataSection }) { found.append(c.innerText) }
                    else { found.append(c) }
                }
                if !found.isEmpty { return PS.collect(found) }
            }
            if !(o is PSObj), let v = CSReflect.get(o, n) { return CS.plain(v) }
            if let extra = try PS.extraProperty(o, n) { return extra }
            if PS.isList(o) {
                var found = [Any]()
                for x in PS.each(o) {
                    if CS.plain(x) == nil { continue }
                    if try !PS.has(x, name) { continue }
                    let v = try PS.get(x, name)
                    if CS.plain(v) == nil { found.append((nil as Any?) as Any) } else { found += PS.each(v) }
                }
                return PS.collect(found)
            }
            return count ? 1 : nil
        }

        /// Read one element, a slice, or a hashtable key. Out of range gives null, and -1 is the last element.
        static func index(_ o: Any?, _ key: Any?) throws -> Any? {
            guard let o = CS.plain(o) else { throw NullReferenceException("Cannot index into a null array.") }
            let key = CS.plain(key)
            let map = o as? CSMap
            if PS.isList(key) && !(map?.has(key) ?? false) { return try PS.each(key).map { try PS.index(o, $0) as Any } }
            // $m.Groups["name"] or $m.Groups[1]: a group by its name or number.
            if let g = o as? CSGroups { if let k = key as? String, Int(k) == nil { return g[k] }; return g[try CSReflect.int(key)] }
            if let d = o as? OrderedDictionary, let at = key as? Int { return at >= 0 && at < d.count ? d.at(at) : nil }
            if let d = map { return key == nil ? nil : d.lookUp(key) }
            if let s = o as? String {
                let chars = Array(s.unicodeScalars)
                var i = try CSReflect.int(key)
                if i < 0 { i += chars.count }
                return chars.indices.contains(i) ? chars[i] : nil
            }
            if PS.isList(o) {
                let items = PS.each(o)
                if let k = key as? String, (try PS.number(k)) == nil { return try items.first { CS.compare(try PS.str(PS.get($0, "Name")), k, .ordinalIgnoreCase) == 0 } }
                var i = try CSReflect.int(key)
                if i < 0 { i += items.count }
                return items.indices.contains(i) ? CS.plain(items[i]) : nil
            }
            if o is PSObj { return (try PS.number(key)) as? Int == 0 ? o : nil }
            if let r = try CSReflect.call(o, "get_item", [key]) { return CS.plain(r) }
            let zero = try CSReflect.int(key)
            return zero == 0 || zero == -1 ? o : nil
        }

        /// Call a method by name.
        static func call(_ o: Any?, _ name: String, _ args: [Any] = []) throws -> Any? {
            guard let o = CS.plain(o) else { throw NullReferenceException("You cannot call the method \"" + name + "\" on a null value.") }
            let member: Any? = (o as? PSObj)?[name] ?? ((o as? CSMap).flatMap { $0.has(name) ? $0.lookUp(name) : nil })
            if let b = CS.plain(member) as? Block { return try b.run(o, args) }
            // A script block given to Add_Click and other events becomes a handler.
            let event = name.lowercased().hasPrefix("add_")
            let given = try args.map { x -> Any? in
                if event, let b = CS.plain(x) as? Block { return try b.toDelegate(EventHandler.self) }
                return CS.plain(x)
            }
            if let r = try CSReflect.call(o, name.lowercased(), given) { return CS.plain(r) }
            if PS.isList(o) {
                var all = [Any]()
                for x in PS.each(o) { all += PS.each(try PS.call(x, name, args)) }
                return PS.collect(all)
            }
            throw CSOtherException("Method invocation failed because [" + String(reflecting: type(of: o)) + "] does not contain a method named '" + name + "' that the app can call by name.")
        }

    /// Print text, optionally colored.
    static func writeHost(_ value: Any?, _ color: Any? = nil, _ background: Any? = nil, _ newLine: Bool = true, _ separator: String = " ") throws {
        let text: String = value is CSItems && !(value is String) && !(value is CSMap) ? CS.join(separator, CS.select(PS.each(value), PS.str)) : PS.str(value)
        let f: ConsoleColor = CS.consoleColor
        let b: ConsoleColor = CS.consoleBackground
        do {
            defer {
                if CS.plain(color) != nil {
                    CS.consoleColor = f
                }
                if CS.plain(background) != nil {
                    CS.consoleBackground = b
                }
            }
            if CS.plain(color) != nil {
                CS.consoleColor = try (PS.to(color) as ConsoleColor)
            }
            if CS.plain(background) != nil {
                CS.consoleBackground = try (PS.to(background) as ConsoleColor)
            }
            print(text, terminator: "")
        }
        if newLine {
            print()
        }
    }

    static func hash(_ pairs: [Any] = []) -> Hashtable {
        let h = Hashtable(ignoreCase: CS.ignoresCase(StringComparison.currentCultureIgnoreCase))
        do {
            var i = 0
            while i + 1 < pairs.count {
                defer { i += 2 }
                h[pairs[i]] = pairs[i + 1]
            }
        }
        return h
    }

    static func fromJson(_ text: Any?, _ asHashtable: Bool = false) throws -> Any {
        let s: String = PS.strings(text).joined(separator: "\n")
        var i = 0
        let space: () throws -> Void = { () -> Void in
            while i < CS.length(s) && (CS.at(s, i).properties.isWhitespace || CS.at(s, i) == "\u{FEFF}") {
                i += 1
            }
        }
        let bad: (String) throws -> Exception = { m in FormatException("Invalid JSON at position \(i): \(m)") }
        let str: () throws -> String = { () throws -> String in
            let sb = StringBuilder()
            do {
                i += 1
                var first = true
                while true {
                    if first { first = false } else {
                        i += 1
                    }
                    if i >= CS.length(s) {
                        throw try bad("unterminated string")
                    }
                    if CS.at(s, i) == "\"" {
                        i += 1
                        return sb.text
                    }
                    if CS.at(s, i) != "\\" {
                        sb.append(String(CS.at(s, i)))
                        continue
                    }
                    if CS.preIncrement(&i) >= CS.length(s) {
                        throw try bad("unterminated string")
                    }
                    let k: Int = CS.indexOf("nrtbf", String(CS.at(s, i)))
                    if k >= 0 {
                        sb.append(String(CS.at("\n\r\t\u{8}\u{C}", k)))
                    } else if CS.at(s, i) == "u" {
                        if i + 4 >= CS.length(s) {
                            throw try bad("bad escape")
                        }
                        try sb.append(String(CS.char(CS.parseInt(CS.substring(s, i + 1, 4), radix: 16))))
                        i += 4
                    } else {
                        sb.append(String(CS.at(s, i)))
                    }
                }
            }
        }
        var value: (() throws -> Any)? = nil
        value = { () throws -> Any in
            try space()
            if i >= CS.length(s) {
                throw try bad("unexpected end")
            }
            if CS.at(s, i) == "\"" {
                let t: String = try str()
                var date: Date = Date.distantPast
                return try CSRegex("^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\d(\\.\\d+)?(Z|[-+]\\d\\d:\\d\\d)?$").isMatch(t) && CS.tryParse(t, &date) ? date as Any : t as Any
            }
            if CS.at(s, i) == "{" {
                let o = PSObj([])
                let h: Hashtable = PS.hash([])
                i += 1
                try space()
                if i < CS.length(s) && CS.at(s, i) == "}" {
                    i += 1
                    return asHashtable ? h as Any : o as Any
                }
                while true {
                    try space()
                    if i >= CS.length(s) || CS.at(s, i) != "\"" {
                        throw try bad("expected a name")
                    }
                    let name: String = try str()
                    try space()
                    if i >= CS.length(s) || CS.at(s, i) != ":" {
                        throw try bad("expected ':'")
                    }
                    i += 1
                    let v: Any = try value!()
                    if asHashtable {
                        h[name] = v
                    } else {
                        o[name] = v
                    }
                    try space()
                    if i < CS.length(s) && CS.at(s, i) == "," {
                        i += 1
                        continue
                    }
                    if i < CS.length(s) && CS.at(s, i) == "}" {
                        i += 1
                        return asHashtable ? h as Any : o as Any
                    }
                    throw try bad("expected ',' or '}'")
                }
            }
            if CS.at(s, i) == "[" {
                var list = [Any]()
                i += 1
                try space()
                if i < CS.length(s) && CS.at(s, i) == "]" {
                    i += 1
                    return list
                }
                while true {
                    try list.append(value!())
                    try space()
                    if i < CS.length(s) && CS.at(s, i) == "," {
                        i += 1
                        continue
                    }
                    if i < CS.length(s) && CS.at(s, i) == "]" {
                        i += 1
                        return list
                    }
                    throw try bad("expected ',' or ']'")
                }
            }
            let m: CSMatch = try CSRegex("\\G(true|false|null|-?\\d+(\\.\\d+)?([eE][-+]?\\d+)?)").match(s, from: i)
            if !m.success {
                throw try bad("unexpected '\(CS.at(s, i))'")
            }
            i += m.length
            if m.value == "true" || m.value == "false" {
                return m.value == "true"
            }
            return try (m.value == "null" ? (nil as Any?) as Any : PS.number(m.value)) as Any
        }
        let result: Any = try value!()
        try space()
        if i < CS.length(s) {
            throw try bad("unexpected text after the end")
        }
        return result
    }

    /// Turn pipeline output into one value: nothing, the single object, or an array.
    static func collect(_ items: [Any]) -> Any {
        let list: [Any] = items
        return list.count == 0 ? (nil as Any?) as Any : list.count == 1 ? list[0] : list as Any
    }

    static func forEach(_ items: [Any], _ body: @escaping (Any?) throws -> Any) throws -> [Any] {
        var items2: [Any] = []
        for item in items {
            let r: Any? = try body(item)
            if CS.plain(r) == nil {
                items2.append((nil as Any?) as Any)
            } else {
                for o in PS.each(r) {
                    items2.append(o)
                }
            }
        }
        return items2
    }

    static func forEach(_ items: [Any], _ body: @escaping (Any?, PSOutput) throws -> Void) throws -> [Any] {
        var items2: [Any] = []
        for item in items {
            let output = PSOutput()
            try body(item, output)
            for o in output.items {
                items2.append(o)
            }
        }
        return items2
    }

    static func strings(_ v: Any?) -> [String] {
        return CS.select(PS.each(v), PS.str)
    }

    static func toJson(_ v: Any?, _ depth: Int = 2, _ compress: Bool = false, _ indent: String = "") throws -> String {
        if CS.plain(v) == nil || v is DBNull {
            return "null"
        }
        if v is Bool {
            return v! as! Bool ? "true" : "false"
        }
        if v is Date {
            return PS.jsonText(CS.format(v! as! Date, "o"))
        }
        if v is CSEnumValue {
            return try String(CS.wholeNumber(v))
        }
        if v is Double || v is Float {
            return try CS.realNumber(v) == CS.realNumber(v).rounded(.down) && Swift.abs(CS.realNumber(v)) < 1000000000000000.0 ? CS.format(CS.realNumber(v), "0.0") : CS.format(CS.realNumber(v), "R")
        }
        if CS.isPrimitive(CS.typeOf(v!)) && !(v is Unicode.Scalar) || v is Decimal {
            return CS.str(v)
        }
        if v is String || v is Unicode.Scalar || v is UUID || v is URL || v is CSVersion || v is FileSystemInfo && depth < 0 || depth < 0 {
            return PS.jsonText(PS.str(v))
        }
        let nl: String = compress ? "" : "\n"
        let inner: String = compress ? "" : "\(indent)  "
        let end: String = compress ? "" : indent
        if PS.isList(v) {
            let items: [String] = try CS.select(PS.each(v), { x in try "\(inner)\(PS.toJson(x, depth - 1, compress, inner))" })
            return items.count == 0 ? "[]" : "[\(nl)\(CS.join(",\(nl)", items))\(nl)\(end)]"
        }
        let d: CSMap? = v as? CSMap
        let pairs: [String] = try CS.select(d != nil ? CS.select(CS.cast(d!.csKeys.csItems, to: Any.self), { k in (key: PS.str(k), value: d!.lookUp(k) as Any) }) : CS.select(PS.propertyNames(v), { n in try (key: n, value: PS.get(v, n) as Any) }), { p in try "\(inner)\(PS.jsonText(p.key))\(compress ? ":" : ": ")\(PS.toJson(p.value, depth - 1, compress, inner))" })
        return pairs.count == 0 ? "{}" : "{\(nl)\(CS.join(",\(nl)", pairs))\(nl)\(end)}"
    }

    /// A piped value as ConvertTo-Json sees it: one object stays one object.
    static func one(_ v: Any?) -> Any? {
        let s: [Any]? = v as? [Any]
        return s != nil && !(v is CSList) ? PS.collect(s!) : v
    }

        /// Convert a value to a type using PowerShell's rules.
        static func to<T>(_ v: Any?) throws -> T {
            let r = try PS.to(v, T.self)
            if let x = r as? T { return x }
            if CS.plain(r) == nil, let none = Optional<Any>.none as? T { return none }
            throw InvalidCastException("Cannot convert \"" + ((try? PS.str(v)) ?? "") + "\" to type \"" + String(describing: T.self) + "\".")
        }
        static func to(_ v: Any?, _ t: Any.Type) throws -> Any? {
            let v = CS.plain(v)
            if t == Any.self || t == Optional<Any>.self { return v }
            if t == String.self { return try PS.str(v) }
            if t == Bool.self { return try PS.`true`(v) }
            // [type]"Name": a type of the program, or one of the common ones.
            if t == Any.Type.self, let s = v as? String {
                let key = s.trimmingCharacters(in: CharacterSet(charactersIn: "[] ")).lowercased()
                if let found = CSOwnTypes.all[key] ?? CSReflect.builtIn(key) { return found }
                // Here and not in CSReflect, which programs without PowerShell's objects use too.
                if ["object", "system.object", "psobject", "pscustomobject"].contains(key) { return PSObj.self }
                throw InvalidCastException("Unable to find type [" + s + "].")
            }
            if let inner = CSReflect.wrapped(t) { if v == nil || (v as? String) == "" { return nil }; return try PS.to(v, inner) }
            guard let v = v else {
                if let z = CSReflect.zero(t) { return z }
                if t is AnyClass || t is CSArrayType.Type || t is CSMap.Type { return nil }
                throw InvalidCastException("Cannot convert null to type \"" + String(describing: t) + "\".")
            }
            if CSReflect.isInstance(v, t) { return v }
            do {
                if t == [Unicode.Scalar].self, let s = v as? String { return Array(s.unicodeScalars) }
                if let a = t as? CSArrayType.Type { return try a.csMake(try PS.each(v).map { try PS.to($0, a.csElement) }) }
                if let b = v as? Block, let d = try? b.toDelegate(t) { return d }
                if let a = v as? [Any], a.count == 1 { return try PS.to(a[0], t) }
                if let e = t as? CSEnumValue.Type { return try e.csParse(v) }
                if t == Unicode.Scalar.self { if let s = v as? String { return try CS.oneChar(s) }; return CS.char(try CSReflect.int(v)) }
                if let n = try CSReflect.number(v, t) { return n }
                let s = try PS.str(v)
                if t == Date.self { return v is String ? try CS.parseDate(s) : CS.fromTicks(try CSReflect.int(v)) }
                if t == TimeSpan.self { return v is String ? try CS.parseTimeSpan(s) : TimeSpan(Double(try CSReflect.int(v)) / 10_000_000) }
                if t == URL.self, let u = URL(string: s) { return u }
                // [xml]"<a>...</a>"
                if t == XmlDocument.self { let d = XmlDocument(); try d.loadXml(s); return d }
                if t == Hashtable.self, let m = v as? CSMap { return Hashtable(m, ignoreCase: true) }
                if let m = t as? CSMakeable.Type, let r = try m.csMake([v]) { return r }
            } catch let e as InvalidCastException { throw e } catch {
                throw InvalidCastException("Cannot convert value \"" + ((try? PS.str(v)) ?? "") + "\" to type \"" + String(describing: t) + "\". Error: \"" + CS.exception(error).message + "\"")
            }
            throw InvalidCastException("Cannot convert value \"" + ((try? PS.str(v)) ?? "") + "\" to type \"" + String(describing: t) + "\".")
        }

        /// Join-Path, with / between the parts: an iPhone has no \ paths.
        static func joinPath(_ path: Any?, _ children: [String] = []) -> String {
            var r: String = PS.str(path)
            for c in children { r = CS.trim(r, ["\\", "/"], start: false) + "/" + CS.trim(c, ["\\", "/"], end: false) }
            return r.replacingOccurrences(of: "\\", with: "/")
        }

    static func newItem(_ path: Any?, _ name: String?, _ type_: String?, _ value: Any?, _ force: Bool) throws -> Any {
        var s: String? = CS.plain(path) == nil ? name : name == nil ? PS.str(path) : "\(CS.trim(PS.str(path), ["\\", "/"], start: false))\\\(name ?? "")"
        s = try PS.fullPath(s)
        if try PS.isRegistry(s) {
            do {
                let k: RegistryKey? = try PS.regKey(s, true, true)
                defer { k?.close() }
                if CS.plain(value) != nil {
                    try k!.setValue("", PS.str(value))
                }
                return PS.regItem(k)
            }
        }
        let t: String = (type_ ?? "File").lowercased()
        if t == "directory" || t == "d" || t == "container" {
            if CS.folderExists(s) && !force {
                throw IOException("An item with the specified name \(s ?? "") already exists.")
            }
            return try CS.createFolder(s!)
        }
        if t == "symboliclink" || t == "junction" || t == "hardlink" {
            let target: String = try PS.fullPath(value)
            _ = try PS.execRead("cmd.exe", ["/c", "mklink", (t == "junction" ? "/J" : t == "hardlink" ? "/H" : CS.folderExists(target) ? "/D" : nil) as Any, s as Any, target])
            if !CS.fileExists(s) && !CS.folderExists(s) {
                throw IOException("Could not create the link \(s ?? "").")
            }
            return try PS.collect(PS.getItem(s))
        }
        if CS.fileExists(s) && !force {
            throw IOException("The file '\(s ?? "")' already exists.")
        }
        if force {
            try CS.createFolder((s! as NSString).deletingLastPathComponent)
        }
        try CS.writeText(s!, CS.plain(value) == nil ? "" : PS.str(value))
        return FileInfo(s!)
    }

    /// Set-Content and Add-Content.
    static func setContent(_ path: Any?, _ value: Any?, _ append: Bool = false, _ encoding: String? = nil, _ newLine: Bool = true) throws {
        for one in PS.each(path) {
            let p: String = try PS.fullPath(one)
            if value is [UInt8] || CS.compare(encoding ?? "", "Byte", StringComparison.ordinalIgnoreCase) == 0 {
                do {
                    let s = try FileStream(p, append ? FileMode.append : FileMode.create)
                    defer { s.close() }
                    let b: [UInt8]? = try (PS.to(value) as [UInt8]?)
                    try s.write(b!, 0, b!.count)
                }
                continue
            }
            // Read everything first, in case the pipeline is still reading this very file.
            let text: String = CS.select(PS.each(value), { v in "\(PS.str(v))\(newLine ? "\n" : "")" }).joined()
            let enc: String.Encoding = try PS.textEncoding(encoding)
            if append {
                try CS.writeText(p, (CS.fileExists(p) ? CS.readText(p, enc) : "") + text, enc)
            } else {
                try CS.writeText(p, text, enc)
            }
        }
    }

    /// Get-ChildItem for folders, the registry and env:. Folders that refuse access are skipped.
    static func getChildItem(_ path: Any? = nil, _ filter: String? = nil, _ include: Any? = nil, _ exclude: Any? = nil, _ recurse: Bool = false, _ file: Bool = false, _ directory: Bool = false, _ force: Bool = false, _ depth: Int = -1, _ hidden: Bool = false, _ literal: Bool = false) throws -> [Any] {
        var items: [Any] = []
        var inc: [CSRegex]? = try CS.plain(include) == nil ? nil : CS.select(PS.strings(include), { x in try PS.wildcard(x) })
        let exc: [CSRegex]? = try CS.plain(exclude) == nil ? nil : CS.select(PS.strings(exclude), { x in try PS.wildcard(x) })
        let fil: CSRegex? = try filter == nil ? nil : PS.wildcard(filter == "*.*" ? "*" : filter)
        let want: (FileSystemInfo) throws -> Bool = { (f: FileSystemInfo) throws -> Bool in
            if file && f is DirectoryInfo || directory && f is FileInfo {
                return false
            }
            let secret: Bool = try f.attributes().intersection(FileAttributes.hidden) != 0
            if hidden ? !secret : secret && !force {
                return false
            }
            return (fil == nil || fil!.isMatch(f.name)) && (inc == nil || inc!.contains(where: { w in w.isMatch(f.name) })) && (exc == nil || !exc!.contains(where: { w in w.isMatch(f.name) }))
        }
        for one in CS.plain(path) == nil ? (["."] as [Any]) : PS.each(path) {
            var s: String? = try PS.fullPath(one)
            if try CSRegex("^env:", RegexOptions.ignoreCase).isMatch(s!) {
                for e in (CS.orderBy(CS.cast(CS.allEnvironment().csItems, to: DictionaryEntry.self), { e in PS.str(e.key) }).items) {
                    if try CS.length(s!) <= 5 || PS.like(e.key, CS.trim(CS.substring(s!, 4), ["\\"], end: false)) {
                        items.append(PSObj(["Name", e.key, "Value", e.value as Any]))
                    }
                }
                continue
            }
            if try PS.isRegistry(s) {
                var keys = [String]([CS.trim(s!, ["\\", "*"], start: false)])
                var top = true
                while keys.count > 0 {
                    do {
                        let k: RegistryKey? = try PS.regKey(keys.removeFirst(), false, false)
                        defer { k?.close() }
                        if k == nil {
                            if top {
                                try PS.fail(FileNotFoundException("Cannot find path '\(s ?? "")' because it does not exist."))
                            }
                            continue
                        }
                        top = false
                        for n in k!.getSubKeyNames() {
                            var item: PSObj? = nil
                            do {
                                do {
                                    let sub: RegistryKey? = k!.openSubKey(n)
                                    defer { sub?.close() }
                                    if sub != nil {
                                        item = PS.regItem(sub)
                                    }
                                }
                            } catch is CSOtherException {
                            }
                            if item == nil {
                                continue
                            }
                            if ((inc == nil || inc!.contains(where: { w in w.isMatch(n) })) && (exc == nil || !exc!.contains(where: { w in w.isMatch(n) }))) {
                                items.append(item as Any)
                            }
                            if recurse {
                                keys.append("Registry::\(k!.name)\\\(n)")
                            }
                        }
                    }
                }
                continue
            }
            // Get-ChildItem *.txt -Recurse looks for *.txt in every folder below.
            let leaf: String? = (s! as NSString).lastPathComponent
            if recurse && !literal && leaf != nil && PS.hasWildcard(leaf!) && !PS.hasWildcard((s! as NSString).deletingLastPathComponent ?? "") {
                let w: CSRegex = try PS.wildcard(leaf)
                _ = CS.set(&inc, inc ?? [CSRegex]())
                inc!.append(w)
                s = (s! as NSString).deletingLastPathComponent
                _ = CS.str(one)
            } else {
                s = nil
            }
            for root in try PS.items(s ?? one, literal) {
                if root is FileInfo || s == nil && one is String && PS.hasWildcard(one as! String) && !recurse {
                    if try want(root) {
                        items.append(root)
                    }
                    continue
                }
                var dirs: [(key: DirectoryInfo, value: Int)] = [(key: DirectoryInfo, value: Int)]()
                dirs.append((key: root as! DirectoryInfo, value: 0))
                while dirs.count > 0 {
                    let d: (key: DirectoryInfo, value: Int) = dirs.removeLast()
                    var kids: [FileSystemInfo]
                    do {
                        kids = try d.key.everything()
                    } catch let e as UnauthorizedAccessException {
                        if d.value == 0 || PS.quietDepth > 0 {
                            try PS.fail(e)
                        } else {
                            CS.consoleWriter().write(e.message + "\n")
                        }
                        continue
                    }
                    for f in CS.orderBy(kids, { k in k is FileInfo ? 1 : 0 }).thenBy({ k in k.name }, StringComparison.ordinalIgnoreCase).items {
                        if try want(f) {
                            items.append(f)
                        }
                    }
                    if recurse || depth > d.value {
                        for sub in try (CS.orderBy(CS.filter(CS.ofType(kids, DirectoryInfo.self), { k in try k.attributes().intersection(FileAttributes.reparsePoint) == 0 && (force || k.attributes().intersection(FileAttributes.hidden) == 0) }), { k in k.name }, StringComparison.ordinalIgnoreCase, descending: true).items) {
                            if depth < 0 || d.value < depth {
                                dirs.append((key: sub, value: d.value + 1))
                            }
                        }
                    }
                }
            }
        }
        return items
    }

    static func testPath(_ path: Any?, _ type_: String = "Any", _ literal: Bool = false) throws -> Bool {
        var s: String = PS.str(path)
        if s == "" {
            return false
        }
        s = try PS.fullPath(path)
        if try CSRegex("^env:", RegexOptions.ignoreCase).isMatch(s) {
            return CS.environment(CS.trim(CS.substring(s, 4), ["\\"], end: false)) != nil
        }
        if try PS.isRegistry(s) {
            do {
                let k: RegistryKey? = try PS.regKey(s, false, false)
                defer { k?.close() }
                return k != nil && !(CS.compare(type_, "Leaf", StringComparison.ordinalIgnoreCase) == 0)
            }
        }
        if CS.folderExists(s) {
            return !(CS.compare(type_, "Leaf", StringComparison.ordinalIgnoreCase) == 0)
        }
        if CS.fileExists(s) {
            return !(CS.compare(type_, "Container", StringComparison.ordinalIgnoreCase) == 0)
        }
        if literal || !PS.hasWildcard(s) {
            return false
        }
        do {
            return try PS.items(s).contains(where: { f in CS.compare(type_, "Any", StringComparison.ordinalIgnoreCase) == 0 || f is DirectoryInfo == (CS.compare(type_, "Container", StringComparison.ordinalIgnoreCase) == 0) })
        } catch is DirectoryNotFoundException {
            return false
        }
    }

    /// Remove-Item. Like PowerShell, it needs -Recurse before it deletes a folder that has something in it.
    static func removeItem(_ path: Any?, _ recurse: Bool = false, _ force: Bool = false, _ include: Any? = nil, _ exclude: Any? = nil, _ filter: String? = nil, _ literal: Bool = false) throws {
        for one in PS.each(path) {
            try PS.step({ () throws -> Void in
                let s: String = try PS.fullPath(one)
                if try CSRegex("^env:", RegexOptions.ignoreCase).isMatch(s) {
                    CS.setEnvironment(CS.trim(CS.substring(s, 4), ["\\"], end: false), nil)
                    return
                }
                if try PS.isRegistry(s) {
                    let cut: Int = CS.lastIndexOf(CS.trim(s, ["\\"], start: false), String("\\"))
                    do {
                        let parent: RegistryKey? = try PS.regKey(CS.substring(s, 0, cut), true, false)
                        defer { parent?.close() }
                        if parent == nil {
                            throw FileNotFoundException("Cannot find path '\(s)' because it does not exist.")
                        }
                        if recurse {
                            try parent!.deleteSubKeyTree(CS.substring(CS.trim(s, ["\\"], start: false), cut + 1))
                        } else {
                            try parent!.deleteSubKey(CS.substring(CS.trim(s, ["\\"], start: false), cut + 1))
                        }
                    }
                    return
                }
                for f in try PS.items(one, literal) {
                    try PS.step({ () throws -> Void in
                        if try (CS.plain(include) != nil && !PS.strings(include).contains(where: { x in try PS.like(f.name, x) }) || CS.plain(exclude) != nil && PS.strings(exclude).contains(where: { x in try PS.like(f.name, x) }) || filter != nil && !PS.like(f.name, filter!)) {
                            return
                        }
                        let d: DirectoryInfo? = f as? DirectoryInfo
                        if d == nil {
                            if force {
                                try f.setAttributes(FileAttributes.normal)
                            }
                            try f.delete()
                            return
                        }
                        // remove a link, not what it points to
                        if try d!.attributes().intersection(FileAttributes.reparsePoint) != 0 {
                            try d!.delete()
                            return
                        }
                        if try !recurse && d!.everything().count > 0 {
                            throw IOException("The folder \(d!.fullName) is not empty and -Recurse was not given.")
                        }
                        if force {
                            for x in try (CS.filter(CS.ofType(PS.getChildItem(d!.fullName, nil, nil, nil, true, false, false, true, -1, false, true), FileInfo.self), { x in try x.isReadOnly() })) {
                                try x.setReadOnly(false)
                            }
                        }
                        try d!.delete(all: recurse)
                    })
                }
            })
        }
    }

    /// -ErrorAction SilentlyContinue
    static func quiet(_ a: @escaping () throws -> Void) {
        _ = PS.quietValue({ () throws -> Any in
            try a()
            return (nil as Any?) as Any
        })
    }

    static func setItemProperty(_ path: Any?, _ name: String, _ value: Any?, _ type_: String? = nil, _ mustBeNew: Bool = false, _ force: Bool = false) throws {
        var name = name
        let s: String = try PS.fullPath(path)
        if try !PS.isRegistry(s) {
            for item in try PS.items(path) {
                let f = item as! Any
                try PS.set(f, name, value)
            }
            return
        }
        do {
            let k: RegistryKey? = try PS.regKey(s, true, false)
            defer { k?.close() }
            if k == nil {
                throw FileNotFoundException("Cannot find path '\(s)' because it does not exist.")
            }
            if CS.compare(name, "(default)", StringComparison.ordinalIgnoreCase) == 0 {
                name = ""
            }
            let there: Bool = k!.getValueNames().contains(where: { x in CS.compare(CS.str(x), CS.str(name), StringComparison.ordinalIgnoreCase) == 0 })
            if mustBeNew && there && !force {
                throw IOException("The property already exists.")
            }
            let kind: RegistryValueKind = try type_ != nil ? CS.parseEnumType(RegistryValueKind.self, type_!, true) as! RegistryValueKind : there ? k!.getValueKind(name) : value is Int ? RegistryValueKind.dWord : value is Int ? RegistryValueKind.qWord : value is [UInt8] ? RegistryValueKind.binary : PS.isList(value) ? RegistryValueKind.multiString : RegistryValueKind.string
            let v: Any = try kind == RegistryValueKind.dWord ? CS.int32((PS.to(value) as Int)) as Any : kind == RegistryValueKind.qWord ? (PS.to(value) as Int) as Any : kind == RegistryValueKind.binary ? (PS.to(value) as [UInt8]?) as Any : kind == RegistryValueKind.multiString ? PS.strings(value) as Any : PS.str(value) as Any
            try k!.setValue(name, v, kind)
        }
    }

    static func quietStream(_ f: @escaping () throws -> [Any]) -> [Any] {
        var items: [Any] = []
        PS.success = true
        var e: CSIterator? = nil
        while true {
            var current: Any
            PS.quietDepth += 1
            do {
                defer {
                    PS.quietDepth -= 1
                }
                do {
                    if e == nil {
                        e = try CSIterator(f())
                    }
                    if !e!.moveNext() {
                        return items
                    }
                    current = e!.current as! Any
                } catch {
                    let x = CS.exception(error)
                    PS.success = false
                    PS.errors.insertItem(0, x)
                    return items
                }
            }
            items.append(current)
        }
        return items
    }

    static func getItemProperty(_ path: Any?, _ names: Any?) throws -> [Any] {
        var items: [Any] = []
        for one in PS.each(path) {
            let s: String = try PS.fullPath(one)
            if try !PS.isRegistry(s) {
                for item in try PS.items(one) {
                    let f = item as! Any
                    items.append(try CS.plain(names) == nil ? f : PS.collect(PS.select([f], PS.array(names))))
                }
                continue
            }
            let keys: [String] = try CS.endsWith(s, "\\*") ? CS.select(PS.getChildItem(CS.substring(s, 0, CS.length(s) - 2)), { k in PS.str((k as! PSObj)["PSPath"]) }) : [s]
            for key in keys {
                do {
                    let k: RegistryKey? = try PS.regKey(key, false, false)
                    defer { k?.close() }
                    if k == nil {
                        try PS.fail(FileNotFoundException("Cannot find path '\(key)' because it does not exist."))
                        continue
                    }
                    let o = PSObj([])
                    for n in k!.getValueNames() {
                        if try (CS.plain(names) == nil || PS.strings(names).contains(where: { x in try PS.like(n, x) })) {
                            o[n == "" ? "(default)" : n] = k!.getValue(n)
                        }
                    }
                    if CS.plain(names) != nil && o.names.count == 0 {
                        if keys.count == 1 {
                            try PS.fail(ArgumentException("Property \(PS.str(names)) does not exist at path \(k!.name)."))
                        }
                        continue
                    }
                    o["PSPath"] = "Registry::\(k!.name)"
                    o["PSChildName"] = CS.substring(k!.name, CS.lastIndexOf(k!.name, String("\\")) + 1)
                    items.append(o)
                }
            }
        }
        return items
    }

    /// Query WMI. Results are plain objects with the properties of the class.
    static func cim(_ className: String, _ filter: String? = nil, _ scope: String? = nil, _ query: String? = nil, _ computer: String? = nil) throws -> [Any] {
        var scope = scope
        var items: [Any] = []
        scope = (scope ?? "root\\cimv2").replacingOccurrences(of: String("/"), with: String("\\"))
        if !CS.isNullOrEmpty(computer) && computer != "." && !(CS.compare(computer!, "localhost", StringComparison.ordinalIgnoreCase) == 0) {
            scope = "\\\\\(computer ?? "")\\\(scope ?? "")"
        }
        do {
            let s = ManagementObjectSearcher(scope!, query ?? "SELECT * FROM \(className)\(CS.isNullOrEmpty(filter) ? "" : " WHERE \(filter ?? "")")")
            defer { s.dispose() }
            for m in s.get() {
                let o = PSObj([])
                for p in m.properties {
                    var v: Any? = p.value
                    if p.type == CimType.dateTime && v is String {
                        do {
                            v = try CS.contains(p.name, "Interval") || CS.contains(v! as! String, ":") ? ManagementDateTimeConverter.toTimeSpan((v as! String?)!) as Any : ManagementDateTimeConverter.toDateTime((v as! String?)!) as Any
                        } catch is ArgumentException {
                            if CS.startsWith(v! as! String, "99999999") {
                                v = TimeSpan(922337203685.4775)
                            }
                        }
                    }
                    o[p.name] = v
                }
                o["CimClass"] = m.className
                o["__PATH"] = m.path
                items.append(o)
            }
        }
        return items
    }

    static func getCommand(_ names: Any?) throws -> [Any] {
        var items: [Any] = []
        for n in PS.strings(names) {
            let p: String? = try PS.findProgram(n)
            if p == nil {
                throw CSOtherException("The term '\(n)' is not recognized as the name of a program.")
            }
            items.append(PSObj(["CommandType", "Application", "Name", (p! as NSString).lastPathComponent, "Source", p as Any, "Path", p as Any]))
        }
        return items
    }

    /// Run a program in this console and wait for it.
    static func exec(_ program: String, _ args: [Any] = []) throws {
        CS.consoleWriter().flush()
        do {
            let p: CSProcess = try CSProcess.start(PS.startInfo(program, args))
            defer { p.close() }
            p.waitForExit()
            PS.lastExitCode = p.exitCode
            PS.success = p.exitCode == 0
        }
    }

    static func getProcess(_ names: Any?, _ ids: Any?) throws -> [Any] {
        var items: [Any] = []
        if CS.plain(ids) != nil {
            for i in PS.each(ids) {
                var one: CSProcess? = nil
                try PS.step({ one = try CSProcess.getProcessById((PS.to(i) as Int)) })
                if one != nil {
                    items.append(one as Any)
                }
            }
            return items
        }
        let all: [CSProcess] = CS.orderBy(CSProcess.getProcesses(), { p in p.processName }, StringComparison.ordinalIgnoreCase).items
        if CS.plain(names) == nil {
            for p in all {
                items.append(p)
            }
            return items
        }
        for n in PS.each(names) {
            if n is CSProcess {
                items.append(n)
                continue
            }
            let s: String = PS.str(n)
            let hits: [CSProcess] = try CS.filter(all, { p in try PS.like(p.processName, s) })
            if hits.count == 0 && CS.indexOfAny(s, (["*", "?"] as [Unicode.Scalar])) < 0 {
                try PS.fail(ArgumentException("Cannot find a process with the name \"\(s)\"."))
            }
            for p in hits {
                items.append(p)
            }
        }
        return items
    }

    /// A comparison used as a value: true/false for one object, the matching elements for a list.
    static func compare(_ a: Any?, _ test: @escaping (Any?) throws -> Bool) throws -> Any {
        if a is CSItems && !(a is String) && !(a is CSMap) && !(a is XmlNode) {
            return try CS.filter(PS.each(a), test)
        }
        return try test(a)
    }

    static func ne(_ a: Any?, _ b: Any?, _ caseSensitive: Bool = false) throws -> Bool {
        return try PS.anyOf(a, { x in try !PS.same(x, b, caseSensitive) })
    }

    static func mul(_ a: Any?, _ b: Any?) throws -> Any {
        if a is String {
            return try PS.`repeat`(a as! String?, (PS.to(b) as Int))
        }
        if a is CSItems {
            let one: [Any] = PS.each(a)
            return try Array(0..<(0 + (PS.to(b) as Int))).flatMap({ i in one })
        }
        return try PS.arith("*", a, b)
    }

    /// The & operator: run a script block or an external program.
    static func invoke(_ command: Any?, _ args: [Any] = []) throws -> Any {
        let b: Block? = command as? Block
        if b != nil {
            return try b!.run(nil, args ?? ([(nil as Any?) as Any] as [Any]))
        }
        if CS.plain(command) == nil {
            throw InvalidOperationException("There is no command to run.")
        }
        return try PS.collect(PS.execRead(PS.str(command), args))
    }

    /// Evaluate something and throw the result away.
    static func void(_ value: Any?) {
        let lazy: [Any]? = value as? [Any]
        if lazy != nil && !(value is CSCollection) {
            for o in lazy! {
            }
        }
    }

        /// Change one element or a hashtable key. An array of Swift is a value, so the variable that holds it is changed.
        static func setIndex<T>(_ o: inout T, _ key: Any?, _ value: Any?) throws {
            if var a = CS.plain(o) as? [Any] {
                var i = try CSReflect.int(key)
                if i < 0 { i += a.count }
                if !a.indices.contains(i) { throw IndexOutOfRangeException("Index was outside the bounds of the array.") }
                a[i] = value ?? (nil as Any?) as Any
                if let back = try (T.self as? CSArrayType.Type)?.csMake(a.map { CS.plain($0) }) as? T { o = back; return }
                if let back = a as? T { o = back; return }
                if let back = Optional<Any>.some(a) as? T { o = back; return }
            }
            try PS.setIndex(o as Any?, key, value)
        }
        static func setIndex(_ o: Any?, _ key: Any?, _ value: Any?) throws {
            guard let o = CS.plain(o) else { throw NullReferenceException("Cannot index into a null array.") }
            if let d = o as? OrderedDictionary, let i = CS.plain(key) as? Int, i < d.count { d.setAt(i, value); return }
            if let d = o as? CSMap { try d.put(CS.plain(key), value); return }
            if let l = o as? ArrayList {
                var i = try CSReflect.int(key)
                if i < 0 { i += l.csCount }
                try l.setItem(i, value); return
            }
            if try CSReflect.call(o, "set_item", [CS.plain(key), value]) != nil { return }
            throw NotSupportedException("Swift cannot change an item of this " + String(describing: type(of: o)) + " here, because it changes a copy. Keep it in a variable, or use an ArrayList or a hashtable.")
        }

    /// Show a value on the console the way PowerShell does.
    static func out(_ value: Any?) throws {
        for line in try PS.layout(PS.each(value)) {
            print(line)
        }
    }

        /// Swift cannot list the members of a type; CSReflect finds them on the object instead.
        private static func findMember(_ t: Any.Type, _ name: String?, _ isStatic: Bool) throws -> Any? { return nil }

    private static func isList(_ o: Any?) -> Bool {
        return o is CSItems && !(o is String) && !(o is CSMap) && !(o is XmlNode)
    }

    /// Properties that PowerShell adds to .NET objects.
    private static func extraProperty(_ o: Any?, _ name: String) throws -> Any? {
        if name == "psobject" {
            return try PSObj(["Properties", CS.select(PS.propertyNames(o), { n in try PSObj(["Name", n, "Value", PS.get(o, n) as Any]) }), "TypeNames", [String(reflecting: CS.typeOf(o!))]])
        }
        let p: CSProcess? = o as? CSProcess
        // protected processes refuse to answer
        if p != nil {
            do {
                switch name {
                case "name":
                    return p!.processName
                case "cpu":
                    return p!.totalProcessorTime.totalSeconds
                case "ws", "workingset":
                    return p!.workingSet64
                case "pm":
                    return p!.pagedMemorySize64
                case "vm":
                    return p!.virtualMemorySize64
                case "npm":
                    return p!.nonpagedSystemMemorySize64
                case "handles":
                    return p!.handleCount
                case "path":
                    return p!.mainModule.fileName
                case "company":
                    return p!.mainModule.fileVersionInfo.companyName
                case "description":
                    return p!.mainModule.fileVersionInfo.fileDescription
                case "fileversion":
                    return p!.mainModule.fileVersionInfo.fileVersion
                case "product":
                    return p!.mainModule.fileVersionInfo.productName
                default:
                    break
                }
            } catch {
                return nil
            }
        }
        let f: FileSystemInfo? = o as? FileSystemInfo
        if f != nil {
            switch name {
            case "basename":
                return f is DirectoryInfo ? f!.name : ((f!.name as NSString).lastPathComponent as NSString).deletingPathExtension
            case "psiscontainer":
                return f is DirectoryInfo
            case "pspath", "fullname":
                return f!.fullName
            case "pschildname":
                return f!.name
            case "psparentpath":
                return (f!.fullName as NSString).deletingLastPathComponent
            case "versioninfo":
                return f is FileInfo ? FileVersionInfo.getVersionInfo(f!.fullName) : nil
            case "mode":
                return try "\(f is DirectoryInfo ? "d" : "-")\(f!.attributes().intersection(FileAttributes.archive) != 0 ? "a" : "-")\(f!.attributes().intersection(FileAttributes.readOnly) != 0 ? "r" : "-")\(f!.attributes().intersection(FileAttributes.hidden) != 0 ? "h" : "-")\(f!.attributes().intersection(FileAttributes.system) != 0 ? "s" : "-")-"
            default:
                break
            }
        }
        if o is DictionaryEntry && name == "name" {
            return (o! as! DictionaryEntry).key
        }
        if o is Exception {
            return name == "exception" ? o : (name == "fullyqualifiederrorid" ? String(describing: CS.typeOf(o!)) : nil) as Any
        }
        if name == "name" && String(describing: CS.typeOf(o!)) == "ServiceController" {
            return try PS.get(o, "ServiceName")
        }
        return nil
    }

        static func has(_ o: Any?, _ name: String?) throws -> Bool {
            guard let o = CS.plain(o), let name = name else { return false }
            if let p = o as? PSObj { return p.has(name) }
            if let d = o as? CSMap, d.has(name) { return true }
            let n = name.lowercased()
            if CSReflect.get(o, n) != nil { return true }
            if n == "count" || n == "length" { return false }
            return try CS.plain(PS.get(o, name)) != nil
        }

    /// The number in a value: an int where possible, like PowerShell. Null when there is none.
    static func number(_ v: Any?) throws -> Any? {
        if CS.plain(v) == nil {
            return 0
        }
        if v is Int || v is Double || v is Int || v is Decimal {
            return v
        }
        if v is Bool {
            return v! as! Bool ? 1 : 0
        }
        if v is Unicode.Scalar {
            return Int((v! as! Unicode.Scalar).value)
        }
        if v is Float {
            return Double(v! as! Float)
        }
        if v is UInt64 {
            return (v! as! UInt64) <= UInt64(Int.max) ? Int(truncatingIfNeeded: v! as! UInt64) as Any : Double(v! as! UInt64) as Any
        }
        if v is CSEnumValue {
            return try CS.wholeNumber(v)
        }
        if CS.isPrimitive(CS.typeOf(v!)) {
            let n: Int = try CS.wholeNumber(v)
            return n == CS.int32(n) ? CS.int32(n) as Any : n as Any
        }
        var s: String? = v as? String
        if s == nil {
            return nil
        }
        s = s!.trimmingCharacters(in: .whitespacesAndNewlines)
        if s == "" {
            return 0
        }
        var i: Int = 0
        var l: Int = 0
        var d: Double = 0
        if CS.tryParse(s, &i) {
            return i
        }
        if CS.tryParse(s, &l) {
            return l
        }
        let unit: CSMatch = try CSRegex("^([-+]?[\\d.]+)(kb|mb|gb|tb|pb)$", RegexOptions.ignoreCase).match(s!)
        if unit.success && CS.tryParse(unit.groups[1].value, &d) {
            return try PS.number(String(CS.wholeNumber(d * pow(1024.0, Double(CS.indexOf("kmgtp", String(CS.lower(CS.at(unit.groups[2].value, 0)))) + 1)))))
        }
        if try CSRegex("^0x[0-9a-f]{1,16}$", RegexOptions.ignoreCase).isMatch(s!) {
            return try CS.length(s!) <= 10 ? CS.parseInt(s!, radix: 16) as Any : CS.parseInt(s!, radix: 16) as Any
        }
        if CS.tryParse(s, &d) {
            return d
        }
        return nil
    }

        /// Not used in Swift: CSReflect calls the methods.
        private static func invokeBest(_ all: [Any], _ target: Any?, _ args: [Any]?, _ what: String) throws -> Any {
            throw CSOtherException("Cannot find an overload for \"" + what + "\".")
        }

    private static func jsonText(_ s: String) -> String {
        let sb = StringBuilder("\"")
        for c in s.unicodeScalars {
            let k: Int = CS.indexOf("\"\\\n\r\t\u{8}\u{C}", String(c))
            if k >= 0 {
                sb.append("\\").append(String(CS.at("\"\\nrtbf", k)))
            } else if c < " " {
                sb.append("\\u").append(CS.format(Int(c.value), "x4"))
            } else {
                sb.append(String(c))
            }
        }
        return sb.append("\"").text
    }

        /// The properties worth showing for an object.
        static func propertyNames(_ o: Any?) throws -> [String] {
            guard let o = CS.plain(o) else { return [] }
            if let p = o as? PSObj { return p.names }
            if let d = o as? CSMap { return try d.csKeys.map { try PS.str($0) } }
            if let x = o as? XmlNode {
                var all = (x.attributes ?? []).map { $0.name }
                for c in x.childNodes where !all.contains(c.name) { all.append(c.name) }
                return all
            }
            return CSReflect.names(o)
        }

        /// The full path of a file or folder, with / between the parts: an iPhone has no \ paths.
        static func fullPath(_ path: Any?) throws -> String {
            var s: String = PS.str(path)
            if let ps = path as? PSObj { s = PS.str(CS.plain(ps["PSPath"]) ?? CS.plain(ps["FullName"]) ?? CS.plain(ps["Path"]) ?? ps["Name"]) }
            s = try CSRegex(#"^(Microsoft\.PowerShell\.Core\\)?FileSystem::"#, RegexOptions.ignoreCase).replace(s, "")
            if try PS.isRegistry(s) || CSRegex("^env:", RegexOptions.ignoreCase).isMatch(s) { return s }
            if s == "" { throw ArgumentException("The path is empty.") }
            s = s.replacingOccurrences(of: "\\", with: "/")
            if s == "~" || s.hasPrefix("~/") { s = CS.folder(SpecialFolder.userProfile) + String(s.dropFirst()) }
            if !s.hasPrefix("/") { s = FileManager.default.currentDirectoryPath + "/" + (s.hasPrefix("./") ? String(s.dropFirst(2)) : s) }
            if s.contains("*") || s.contains("?") { return s }
            let full = URL(fileURLWithPath: s).standardizedFileURL.path
            return full.count > 1 && full.hasSuffix("/") ? String(full.dropLast()) : full
        }

    private static func isRegistry(_ s: String?) throws -> Bool {
        return try CSRegex("^(Microsoft\\.PowerShell\\.Core\\\\)?(Registry::)?(HKLM:|HKCU:|HKCR:|HKU:|HKCC:|HKEY_)", RegexOptions.ignoreCase).isMatch(s!)
    }

    /// Open a registry key from a path such as HKLM:\Software\X.
    static func regKey(_ path: String?, _ write: Bool, _ create: Bool) throws -> RegistryKey? {
        let s: String = try CSRegex("^(Microsoft\\.PowerShell\\.Core\\\\)?(Registry::)?", RegexOptions.ignoreCase).replace(path!, "").replacingOccurrences(of: String("/"), with: String("\\"))
        let i: Int = CS.indexOf(s, String("\\"))
        let hive: String = CS.trim(i < 0 ? s : CS.substring(s, 0, i), [":"], start: false).uppercased()
        let rest: String = i < 0 ? "" : CS.trim(CS.substring(s, i + 1), ["\\"])
        let root: RegistryKey = hive == "HKLM" || hive == "HKEY_LOCAL_MACHINE" ? RegistryKey.localMachine : hive == "HKCU" || hive == "HKEY_CURRENT_USER" ? RegistryKey.currentUser : hive == "HKCR" || hive == "HKEY_CLASSES_ROOT" ? RegistryKey.classesRoot : hive == "HKU" || hive == "HKEY_USERS" ? RegistryKey.users : RegistryKey.currentConfig
        return create ? root.createSubKey(rest) : root.openSubKey(rest, write)
    }

    private static func regItem(_ k: RegistryKey?) -> PSObj {
        return PSObj(["Name", k!.name, "Property", CS.cast(k!.getValueNames(), to: Any.self), "PSChildName", CS.substring(k!.name, CS.lastIndexOf(k!.name, String("\\")) + 1), "PSPath", "Registry::\(k!.name)", "SubKeyCount", k!.subKeyCount, "ValueCount", k!.valueCount])
    }

    /// Run a program and return its output lines.
    static func execRead(_ program: String, _ args: [Any] = []) throws -> [Any] {
        return try PS.execCore(program, args, nil, false)
    }

    static func getItem(_ path: Any?, _ literal: Bool = false, _ force: Bool = false) throws -> [Any] {
        var items: [Any] = []
        for one in PS.each(path) {
            let s: String = try PS.fullPath(one)
            if try PS.isRegistry(s) {
                do {
                    let k: RegistryKey? = try PS.regKey(s, false, false)
                    defer { k?.close() }
                    if k == nil {
                        try PS.fail(FileNotFoundException("Cannot find path '\(s)' because it does not exist."))
                    } else {
                        items.append(PS.regItem(k))
                    }
                }
            } else {
                for f in try PS.items(one, literal) {
                    items.append(f)
                }
            }
        }
        return items
    }

    private static func textEncoding(_ name: String?) throws -> String.Encoding {
        switch (name ?? "").lowercased() {
        case "ascii":
            return String.Encoding.ascii
        case "unicode", "string", "utf16", "utf-16":
            return String.Encoding.utf16LittleEndian
        case "bigendianunicode":
            return String.Encoding.utf16BigEndian
        case "utf32":
            return String.Encoding.utf32LittleEndian
        case "default", "oem", "ansi":
            return String.Encoding.utf8
        case "utf8", "utf8bom", "utf-8":
            return String.Encoding.utf8
        case "", "utf8nobom":
            return String.Encoding.utf8
        default:
            return try CS.encodingOf(name!)
        }
    }

    /// Turn a wildcard pattern (* ? [a-z]) into a regular expression.
    static func wildcard(_ pattern: String?, _ caseSensitive: Bool = false) throws -> CSRegex {
        let sb = StringBuilder("^")
        do {
            var i = 0
            while i < CS.length(pattern!) {
                defer { i += 1 }
                let c: Unicode.Scalar = CS.at(pattern!, i)
                let close: Int = c == "[" ? CS.indexOf(pattern!, String("]"), from: i + 1) : -1
                if c == "*" {
                    sb.append(".*")
                } else if c == "?" {
                    sb.append(".")
                } else if c == "`" && i + 1 < CS.length(pattern!) {
                    sb.append(NSRegularExpression.escapedPattern(for: String(CS.at(pattern!, CS.preIncrement(&i)))))
                } else if close > i + 1 {
                    sb.append("[").append(CS.substring(pattern!, i + 1, close - i - 1).replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "^", with: "\\^")).append("]")
                    i = close
                } else {
                    sb.append(NSRegularExpression.escapedPattern(for: String(c)))
                }
            }
        }
        return try CSRegex(sb.append("$").text, RegexOptions.singleline.union(caseSensitive ? RegexOptions.none : RegexOptions.ignoreCase))
    }

    static func like(_ a: Any?, _ pattern: String, _ caseSensitive: Bool = false) throws -> Bool {
        let r: CSRegex = try PS.wildcard(pattern, caseSensitive)
        return try PS.anyOf(a, { x in r.isMatch(PS.str(x)) })
    }

    /// One item of a list failed. With SilentlyContinue the command goes on with the next one; otherwise this stops it.
    static func fail(_ e: Exception) throws {
        if PS.quietDepth == 0 {
            throw e
        }
        PS.success = false
        PS.errors.insertItem(0, e)
    }

    private static func hasWildcard(_ s: String) -> Bool {
        return CS.indexOfAny(s, (["*", "?"] as [Unicode.Scalar])) >= 0
    }

        /// The files and folders that paths (with wildcards) refer to. A missing plain path is an error.
        static func items(_ path: Any?, _ literal: Bool = false) throws -> [FileSystemInfo] {
            var items: [FileSystemInfo] = []
            for one in PS.each(path) {
                if let f = one as? FileSystemInfo { items.append(f); continue }
                let p: String = try PS.fullPath(one)
                if CS.folderExists(p) { items.append(DirectoryInfo(p)); continue }
                if CS.fileExists(p) { items.append(FileInfo(p)); continue }
                let brackets = p.contains("[") && p.contains("]")
                if literal || !(p.contains("*") || p.contains("?")) && !brackets {
                    try PS.fail(FileNotFoundException("Cannot find path '\(p)' because it does not exist."))
                    continue
                }
                let parts = p.components(separatedBy: "/")
                var found = ["/"]
                for i in 1..<parts.count {
                    let part = parts[i], last = i == parts.count - 1
                    if part == "" { continue }
                    if !(part.contains("*") || part.contains("?")) && !part.contains("[") {
                        found = found.map { CS.path([$0, part]) }.filter { CS.folderExists($0) || last && CS.fileExists($0) }
                        continue
                    }
                    let w: CSRegex = try PS.wildcard(part)
                    found = try found.flatMap { f in try last ? DirectoryInfo(f).everything().map { $0.fullName } : CS.folders(f) }.filter { w.isMatch(($0 as NSString).lastPathComponent) }
                }
                for f in found { items.append(CS.folderExists(f) ? DirectoryInfo(f) : FileInfo(f)) }
            }
            return items
        }
    /// Above 0 while a command with -ErrorAction SilentlyContinue runs.
    private static var quietDepth: Int = 0

    /// Do one item of a list; see Fail.
    static func step(_ a: @escaping () throws -> Void) throws {
        do {
            try a()
        } catch {
            let e = CS.exception(error)
            if PS.quietDepth == 0 {
                throw error
            }
            try PS.fail(e)
        }
    }

    static func quietValue(_ f: @escaping () throws -> Any) -> Any? {
        PS.success = true
        PS.quietDepth += 1
        do {
            defer {
                PS.quietDepth -= 1
            }
            do {
                return try f()
            } catch {
                let e = CS.exception(error)
                PS.success = false
                PS.errors.insertItem(0, e)
                return nil
            }
        }
    }
    static var success: Bool = true
    static var errors: ArrayList = ArrayList()

    /// Select-Object.
    static func select(_ items: [Any], _ props: [Any]?, _ first: Int = -1, _ last: Int = -1, _ skip: Int = 0, _ skipLast: Int = 0, _ unique: Bool = false, _ expand: String? = nil, _ exclude: [Any]? = nil, _ index: [Int]? = nil) throws -> [Any] {
        var items = items
        var items2: [Any] = []
        if last >= 0 && first < 0 {
            let all: [Any] = items
            items = Array(Array(all.dropFirst(Swift.max(0, Swift.max(0, all.count - last - skip)))).prefix(Swift.max(0, Swift.min(last, Swift.max(0, all.count - skip)))))
        } else if last >= 0 {
            let all: [Any] = Array(items.dropFirst(Swift.max(0, skip)))
            items = Array(all.prefix(Swift.max(0, first))) + Array(all.dropFirst(Swift.max(0, Swift.max(first, all.count - last))))
        } else {
            if skip > 0 {
                items = Array(items.dropFirst(Swift.max(0, skip)))
            }
            if skipLast > 0 {
                let all: [Any] = items
                items = Array(all.prefix(Swift.max(0, Swift.max(0, all.count - skipLast))))
            }
            if first >= 0 {
                items = Array(items.prefix(Swift.max(0, first)))
            }
        }
        if index != nil {
            let all: [Any] = items
            items = CS.select(CS.orderBy(CS.filter(index!, { i in i >= 0 && i < all.count }), { i in i }).items, { i in all[i] })
        }
        var seen = Set<String>()
        let no: [CSRegex]? = try exclude == nil ? nil : CS.select(exclude!, { x in try PS.wildcard(PS.str(x)) })
        for item in items {
            let o: Any? = item
            var result: [Any]
            if expand != nil {
                if try CS.plain(o) != nil && !PS.has(o, expand) {
                    throw ArgumentException("Property \"\(expand ?? "")\" cannot be found.")
                }
                result = try PS.each(PS.get(o, expand))
            } else if props != nil || no != nil {
                let r = PSObj([])
                let from: Any? = o
                for p in try PS.props(props, from) {
                    if (no == nil || !no!.contains(where: { n in n.isMatch(p.name) })) {
                        r[p.name] = try p.value(from)
                    }
                }
                result = [r]
            } else {
                result = [o as Any]
            }
            for x in result {
                if !unique || seen.insert(x is PSObj ? CS.str(x) : PS.str(x)).inserted {
                    items2.append(x)
                }
            }
        }
        return items2
    }

    static func array(_ value: Any?) -> [Any] {
        return value as? [Any] ?? PS.each(value)
    }

        /// The programs an iPhone app can run are done inside the app; see CSPrograms.
        static func findProgram(_ name: String) throws -> String? {
            return CSPrograms.knows(name) ? name : nil
        }

    private static func startInfo(_ program: String, _ args: [Any]) throws -> ProcessStartInfo {
        let exe: String? = try PS.findProgram(program)
        if exe == nil {
            throw CSOtherException("The program '\(program)' was not found.")
        }
        return try CS.with(ProcessStartInfo(exe!, PS.commandLine(args)), { $0.useShellExecute = false; $0.workingDirectory = FileManager.default.currentDirectoryPath })
    }
    static var lastExitCode: Int = 0

    /// Comparisons with a list on the left ask whether any element matches.
    private static func anyOf(_ a: Any?, _ test: @escaping (Any?) throws -> Bool) throws -> Bool {
        if a is CSItems && !(a is String) && !(a is CSMap) && !(a is XmlNode) {
            return try PS.each(a).contains(where: test)
        }
        return try test(a)
    }

    private static func same(_ a: Any?, _ b: Any?, _ caseSensitive: Bool) throws -> Bool {
        if CS.plain(a) == nil || CS.plain(b) == nil {
            return CS.same(a, b)
        }
        if a is String || a is Bool || a is Unicode.Scalar || a is any Comparable {
            do {
                return try PS.compareValues(a, b, caseSensitive) == 0
            } catch is InvalidCastException {
                return false
            } catch is ArgumentException {
                return false
            }
        }
        return CS.same(a!, b) || a is Any.Type && b is Any.Type && CS.same(a, b)
    }

    static func `repeat`(_ s: String?, _ times: Int) -> String {
        return StringBuilder().insert(0, String(repeating: s ?? "", count: Swift.max(0, times))).text
    }

    private static func arith(_ op: Unicode.Scalar, _ a: Any?, _ b: Any?) throws -> Any {
        let x: Any? = try PS.number(a)
        let y: Any? = try PS.number(b)
        if CS.plain(x) == nil || CS.plain(y) == nil {
            throw InvalidCastException("Cannot convert value \"\(PS.str(CS.plain(x) == nil ? a : b))\" to a number.")
        }
        if x is Decimal || y is Decimal {
            let m: Decimal = try CS.exactNumber(x)
            let n: Decimal = try CS.exactNumber(y)
            return op == "+" ? m + n : op == "-" ? m - n : op == "*" ? m * n : op == "/" ? m / n : CS.remainder(m, n)
        }
        let p: Double = try CS.realNumber(x)
        let q: Double = try CS.realNumber(y)
        if x is Double || y is Double {
            return op == "+" ? p + q : op == "-" ? p - q : op == "*" ? p * q : op == "/" ? p / q : p.truncatingRemainder(dividingBy: q)
        }
        let i: Int = try CS.wholeNumber(x)
        let j: Int = try CS.wholeNumber(y)
        var r: Int = 0
        if (op == "/" || op == "%") && j == 0 {
            throw DivideByZeroException("Attempted to divide by zero.")
        }
        if op == "/" && i % j != 0 {
            return p / q
        }
        do {
            do {
                r = op == "+" ? i + j : op == "-" ? i - j : op == "*" ? i * j : op == "/" ? i / j : i % j
            }
        } catch is OverflowException {
            return op == "+" ? p + q : op == "-" ? p - q : p * q
        }
        if x is Int && y is Int {
            return r == CS.int32(r) ? CS.int32(r) as Any : Double(r) as Any
        }
        return r
    }

    /// Text lines for a series of objects: tables for up to four properties, lists for more.
    static func layout(_ items: [Any]) throws -> [String] {
        var items2: [String] = []
        var batch = [Any]()
        var kind: String? = nil
        for item in items.flatMap(PS.each) + ([PS.self] as [Any]) {
            let o: Any? = item
            let end: Bool = o is Any.Type && (o as! Any.Type?)! == PS.self
            let k: String? = try end || PS.isPlain(o) ? nil : "\(String(reflecting: CS.typeOf(o!)))|\(PS.defaultColumns(o).joined(separator: ","))"
            if batch.count > 0 && k != kind {
                let cols: [Any] = try CS.cast(PS.defaultColumns(batch[0]), to: Any.self)
                let table: Bool = cols.count <= 4 || batch[0] is CSProcess
                for s in try table ? PS.table(batch, cols, kind) : PS.listLines(batch, cols) {
                    items2.append(s)
                }
                batch.removeAll()
            }
            kind = k
            if end {
                return items2
            }
            if k != nil {
                batch.append((o is CSMap ? CS.select(CS.cast((o! as! CSMap).csItems, to: DictionaryEntry.self), { e in PSObj(["Name", e.key, "Value", e.value as Any]) }) as Any : o) as Any)
                if o is CSMap {
                    let rows: [Any] = batch[batch.count - 1] as! [Any]
                    batch.remove(at: batch.count - 1)
                    batch.append(contentsOf: rows)
                }
            } else if CS.plain(o) != nil {
                PS.lastColumns = nil
                items2.append(o is Date ? CS.format(o! as! Date, "F") : o is Exception ? (o! as! Exception).message : o is CSFormattable ? CS.formatted(o! as! CSFormattable, nil) : CS.str(o))
            }
        }
        return items2
    }

    private static func execCore(_ program: String, _ args: [Any], _ input: [Any]?, _ errorsToo: Bool) throws -> [Any] {
        var items: [Any] = []
        let info: ProcessStartInfo = try PS.startInfo(program, args)
        info.redirectStandardOutput = true
        info.redirectStandardError = errorsToo
        info.redirectStandardInput = input != nil
        do {
            let p: CSProcess = try CSProcess.start(info)
            defer { p.close() }
            do {
                let lines = BlockingCollection<String>()
                defer { lines.dispose() }
                var `open`: Int = errorsToo ? 2 : 1
                let got: (Any?, DataReceivedEventArgs) throws -> Void = { (s: Any?, e: DataReceivedEventArgs) throws -> Void in
                    if e.data != nil {
                        try lines.add(e.data!)
                    } else if CS.interlocked(&`open`, add: -1) == 0 {
                        lines.completeAdding()
                    }
                }
                p.outputDataReceived.append(got)
                try p.beginOutputReadLine()
                if errorsToo {
                    p.errorDataReceived.append(got)
                    try p.beginErrorReadLine()
                }
                if input != nil {
                    do {
                        for o in input! {
                            p.standardInput.write(PS.str(o) + "\n")
                        }
                        p.standardInput.close()
                    } catch is IOException {
                    }
                }
                for l in lines.getConsumingEnumerable() {
                    items.append(l)
                }
                p.waitForExit()
                PS.lastExitCode = p.exitCode
                PS.success = p.exitCode == 0
            }
        }
        return items
    }

    /// Expand a property list: names, wildcards and computed properties.
    private static func props(_ list: [Any]?, _ sample: Any?) throws -> [Prop] {
        var r = [Prop]()
        for o in list ?? (["*"] as [Any]) {
            if o is Prop {
                r.append(o as! Prop)
                continue
            }
            if o is CSMap {
                let d: CSMap = o as! CSMap
                let ex: Any? = CS.plain(d.lookUp("Expression")) ?? d.lookUp("e")
                let n: String = PS.str(CS.plain(d.lookUp("Name")) ?? CS.plain(d.lookUp("n")) ?? CS.plain(d.lookUp("Label")) ?? CS.plain(d.lookUp("l")) ?? ex)
                r.append(Prop(n, ex is Block ? { x in try (ex! as! Block).run(x, []) } : { x in try PS.get(x, PS.str(ex)) }))
                continue
            }
            if o is Block {
                let b: Block = o as! Block
                r.append(Prop("Value", { x in try b.run(x, []) }))
                continue
            }
            let name: String = PS.str(o)
            if CS.indexOfAny(name, (["*", "?"] as [Unicode.Scalar])) < 0 {
                try r.append(Prop(CS.plain(sample) == nil ? name : PS.propertyNames(sample).first(where: { n in CS.compare(n, name, StringComparison.ordinalIgnoreCase) == 0 }) ?? name, nil))
                continue
            }
            let w: CSRegex = try PS.wildcard(name)
            if CS.plain(sample) != nil {
                for n in try (CS.filter(PS.propertyNames(sample), { n in w.isMatch(n) && !r.contains(where: { x in x.name == n }) })) {
                    r.append(Prop(n, nil))
                }
            }
        }
        return r
    }

    /// Quote arguments so that the program receives them exactly as given.
    static func commandLine(_ args: [Any]?) throws -> String {
        return try CS.join(" ", CS.select(CS.select((args ?? [Any]()).flatMap(PS.each), PS.str), { a in try a != "" && CS.indexOfAny(a, ([" ", "\t", "\"", "\n"] as [Unicode.Scalar])) < 0 ? a : "\"\(CSRegex("(\\\\+)$").replace(CSRegex("(\\\\*)\"").replace(a, "$1$1\\\""), "$1$1"))\"" }))
    }

    /// Order two values; the right one is converted to the type of the left one.
    static func compareValues(_ a: Any?, _ b: Any?, _ caseSensitive: Bool = false) throws -> Int {
        if CS.plain(a) == nil || CS.plain(b) == nil {
            return try CS.same(a, b) ? 0 : CS.plain(a) == nil ? (CS.plain(PS.number(b)) != nil && !(b is String) && CS.realNumber(PS.number(b)) < 0.0 ? 1 : -1) : CS.plain(PS.number(a)) != nil && !(a is String) && CS.realNumber(PS.number(a)) < 0.0 ? -1 : 1
        }
        if a is String {
            return CS.compare(a as! String?, PS.str(b), (!caseSensitive) ? .currentCultureIgnoreCase : .currentCulture)
        }
        if a is Bool {
            return try ((a! as! Bool) ? 1 : 0) - (PS.`true`(b) ? 1 : 0)
        }
        if a is Unicode.Scalar {
            return CS.compare(CS.str(a), PS.str(b), (!caseSensitive) ? .currentCultureIgnoreCase : .currentCulture)
        }
        let x: Any? = try a is CSEnumValue ? (nil as Any?) as Any : PS.number(a)
        if CS.plain(x) != nil {
            let y: Any? = try PS.number(b)
            if CS.plain(y) == nil {
                throw InvalidCastException("Cannot compare \"\(PS.str(a))\" with \"\(PS.str(b))\".")
            }
            if x is Double || y is Double {
                return try CS.order(CS.realNumber(x), CS.realNumber(y))
            }
            return try CS.order(CS.exactNumber(x), CS.exactNumber(y))
        }
        if a is any Comparable {
            return try CS.orderOf(a! as! any Comparable, PS.to(b, CS.typeOf(a!)))
        }
        return CS.compare(PS.str(a), PS.str(b), (!caseSensitive) ? .currentCultureIgnoreCase : .currentCulture)
    }

    /// Is this shown as text rather than as a table?
    private static func isPlain(_ o: Any?) -> Bool {
        return CS.plain(o) == nil || o is String || CS.isPrimitive(CS.typeOf(o!)) || o is Decimal || o is CSEnumValue || o is Date || o is Exception || o is URL || o is Block || o is IPAddress
    }

    private static func defaultColumns(_ o: Any?) throws -> [String] {
        if o is CSMap {
            return ["Name", "Value"]
        }
        if o is FileSystemInfo {
            return ["Mode", "LastWriteTime", "Length", "Name"]
        }
        if o is CSProcess {
            return ["Handles", "WS", "CPU", "Id", "ProcessName"]
        }
        if String(describing: CS.typeOf(o!)) == "ServiceController" {
            return ["Status", "Name", "DisplayName"]
        }
        return try PS.propertyNames(o)
    }
    private static var lastColumns: String? = nil
    private static var lastWidths: [Int]!

    /// Lines of a table.
    static func table(_ items: [Any], _ columns: [Any]? = nil, _ continues: String? = nil, _ hideHeaders: Bool = false, _ groupBy: String? = nil) throws -> [String] {
        var items2: [String] = []
        let rows: [Any] = CS.filter(items, { o in CS.plain(o) != nil })
        if rows.count == 0 {
            return items2
        }
        if groupBy != nil {
            for g in try (CS.groupBy(rows, { r in try PS.str(PS.get(r, groupBy)) })) {
                items2.append("")
                items2.append("   \(groupBy ?? ""): \(g.key)")
                for s in try PS.table(g.items, columns, nil, hideHeaders) {
                    items2.append(s)
                }
            }
            return items2
        }
        if rows.allSatisfy(PS.isPlain) {
            for o in rows {
                items2.append(PS.str(o))
            }
            return items2
        }
        let cols: [Prop] = try PS.props(columns ?? CS.cast(PS.defaultColumns(rows[0]), to: Any.self), rows[0])
        let cells: [[Any]] = try CS.select(rows, { r in try CS.select(cols, { c in try c.value(r) }) })
        let text: [[String]] = try CS.select(cells, { r in try CS.select(r, { v, i in try PS.cell(v, cols[i]) }) })
        let right: [Bool] = CS.select(cols, { (c: Prop, i: Int) -> Bool in
            return c.right ?? (cells.contains(where: { r in CS.plain(r[i]) != nil }) && CS.filter(cells, { r in CS.plain(r[i]) != nil }).allSatisfy({ r in CS.isPrimitive(CS.typeOf(r[i])) && !(r[i] is Bool) && !(r[i] is Unicode.Scalar) || r[i] is Decimal }))
        })
        let go: Bool = continues != nil && continues == PS.lastColumns && PS.lastWidths.count == cols.count
        let width: [Int] = try go ? PS.lastWidths : CS.select(cols, { c, i in try c.width > 0 ? c.width : Swift.max(CS.length(c.name), CS.max(text, { r in CS.length(r[i]) })) })
        let line: ([String]) throws -> String = { (r: [String]) -> String in
            CS.trim(CS.join(" ", CS.select(r, { (s: String, i: Int) -> String in
                var s = s
                if cols[i].width > 0 && CS.length(s) > width[i] {
                    s = width[i] > 3 ? "\(CS.substring(s, 0, width[i] - 3))..." : CS.substring(s, 0, width[i])
                }
                return right[i] ? CS.padLeft(s, width[i]) : i == cols.count - 1 ? s : CS.padRight(s, width[i])
            })), nil, start: false)
        }
        if !go {
            items2.append("")
            if !hideHeaders {
                items2.append(try line(CS.select(cols, { c in c.name })))
                items2.append(try line(CS.select(cols, { c in String(repeating: String("-"), count: CS.length(c.name)) })))
            }
        }
        for r in text {
            items2.append(try line(r))
        }
        PS.lastColumns = continues
        PS.lastWidths = width
        if continues == nil {
            items2.append("")
        }
        return items2
    }

    /// Lines of "Name : value", one block per object.
    static func listLines(_ items: [Any], _ columns: [Any]? = nil) throws -> [String] {
        var items2: [String] = []
        for o in (CS.filter(items, { x in CS.plain(x) != nil })) {
            if PS.isPlain(o) {
                items2.append(PS.str(o))
                continue
            }
            let row: Any? = o is CSMap ? PS.toPSObj(o) : o
            let cols: [Prop] = try PS.props(columns, row)
            let w: Int = try cols.count == 0 ? 0 : CS.max(cols, { c in CS.length(c.name) })
            items2.append("")
            for c in cols {
                items2.append(try "\(CS.padRight(c.name, w)) : \(PS.cell(c.value(row), c))")
            }
        }
        items2.append("")
        return items2
    }

    private static func cell(_ v: Any?, _ p: Prop) throws -> String {
        if p.format != nil && v is CSFormattable {
            return CS.contains(p.format!, "{") ? CS.formatText(p.format!, [v]) : CS.formatted(v! as! CSFormattable, p.format)
        }
        if v is Double || v is Float {
            return try CS.format(CS.realNumber(v), Swift.abs(CS.realNumber(v).truncatingRemainder(dividingBy: 1.0)) < 1E-12 ? "0" : "0.00").replacingOccurrences(of: "-0.00", with: "0.00")
        }
        if v is CSMap {
            return "{\(CS.join(", ", CS.select(CS.cast((v! as! CSMap).csKeys.csItems, to: Any.self), PS.str)))}"
        }
        if PS.isList(v) {
            let all: [String] = CS.select(Array(PS.each(v).prefix(Swift.max(0, 5))), PS.str)
            return "{\(CS.join(", ", Array(all.prefix(Swift.max(0, 4)))))\(all.count > 4 ? "..." : "")}"
        }
        if v is Date {
            return CS.str(v! as! Date)
        }
        return PS.str(v).replacingOccurrences(of: "\r", with: "").replacingOccurrences(of: "\n", with: " ")
    }

    static func toPSObj(_ v: Any?) -> Any? {
        let d: CSMap? = v as? CSMap
        if d == nil {
            return v
        }
        let o = PSObj([])
        for item in d!.csItems {
            let e = item as! DictionaryEntry
            o[PS.str(e.key)] = e.value
        }
        return o
    }
}

/// The program's types by their C# name, for PowerShell code that names a type in text.
enum CSOwnTypes {
    static let all: [String: Any.Type] = [
        "program": Program.self,
        "psobj": PSObj.self,
        "block": Block.self,
        "psrunspace": PSRunspace.self,
        "psworker": PSWorker.self,
        "psoutput": PSOutput.self,
        "prop": Prop.self,
        "": Void.self]
}

extension Block: CSDynamic {
    func csGet(_ name: String) -> Any?? { return nil }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? {
        switch (name.lowercased(), args.count) {
        case ("todelegate", 1): return .some(try self.toDelegate(try CSReflect.cast(args[0])))
        case ("callback", 1): return .some(try self.callback(try CSReflect.cast(args[0])))
        default: return nil
        }
    }
}

extension PSRunspace: CSDynamic {
    func csGet(_ name: String) -> Any?? { return nil }
    func csSet(_ name: String, _ value: Any?) throws -> Bool {
        switch name.lowercased() {
        case "apartmentstate": self.apartmentState = try CSReflect.cast(value) as Any?; return true
        default: return false
        }
    }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? {
        switch (name.lowercased(), args.count) {
        case ("setvariable", 2): try self.setVariable(try CSReflect.cast(args[0]), try CSReflect.cast(args[1])); return .some(nil)
        case ("close", 0): try self.close(); return .some(nil)
        case ("dispose", 0): try self.dispose(); return .some(nil)
        default: return nil
        }
    }
}

extension PSWorker: CSDynamic {
    func csGet(_ name: String) -> Any?? { return nil }
    func csSet(_ name: String, _ value: Any?) throws -> Bool {
        switch name.lowercased() {
        case "runspace": self.runspace = try CSReflect.cast(value) as Any?; return true
        case "error": self.error = try CSReflect.cast(value) as Exception?; return true
        default: return false
        }
    }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? {
        switch (name.lowercased(), args.count) {
        case ("addscript", 1): return .some(try self.addScript(try CSReflect.cast(args[0])))
        case ("begininvoke", 0): return .some(try self.beginInvoke())
        case ("dispose", 0): try self.dispose(); return .some(nil)
        default: return nil
        }
    }
}

extension PSOutput: CSDynamic {
    func csGet(_ name: String) -> Any?? { return nil }
    func csCall(_ name: String, _ args: [Any?]) throws -> Any?? {
        switch (name.lowercased(), args.count) {
        case ("write", 1): try self.write(try CSReflect.cast(args[0])); return .some(nil)
        case ("result", 0): return .some(try self.result())
        default: return nil
        }
    }
}

extension Prop: CSDynamic {
    func csGet(_ name: String) -> Any?? { return nil }
    func csSet(_ name: String, _ value: Any?) throws -> Bool {
        switch name.lowercased() {
        case "name": self.name = try CSReflect.cast(value) as String; return true
        case "format": self.format = try CSReflect.cast(value) as String?; return true
        case "descending": self.descending = try CSReflect.cast(value) as Bool?; return true
        case "right": self.right = try CSReflect.cast(value) as Bool?; return true
        case "width": self.width = try CSReflect.cast(value) as Int; return true
        default: return false
        }
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func parseQuery(_ text: String) -> NameValueCollection {
        let all = NameValueCollection()
        func plain(_ s: String) -> String { return CS.urlDecode(s.replacingOccurrences(of: "+", with: " ")) }
        for part in (text.hasPrefix("?") ? String(text.dropFirst()) : text).components(separatedBy: "&") where part != "" {
            if let i = part.firstIndex(of: "=") { all.add(plain(String(part[..<i])), plain(String(part[part.index(after: i)...]))) } else { all.add("", plain(part)) }
        }
        return all
    }

    static func padRight(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return s + String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) }

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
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

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
    }

    static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
    static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

    static func trim(_ s: String, _ chars: [Unicode.Scalar]?, start: Bool = true, end: Bool = true) -> String {
        var u = Substring(s).unicodeScalars
        func out(_ c: Unicode.Scalar) -> Bool { return chars == nil || chars!.isEmpty ? c.properties.isWhitespace : chars!.contains(c) }
        while start, let c = u.first, out(c) { u.removeFirst() }
        while end, let c = u.last, out(c) { u.removeLast() }
        return String(u)
    }

    /// Where, also with the place of each item: list.Where((x, i) => ...).
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element) throws -> Bool) rethrows -> [S.Element] { return try list.filter(f) }
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element, Int) throws -> Bool) rethrows -> [S.Element] { return try list.enumerated().filter { try f($0.element, $0.offset) }.map { $0.element } }

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
    }

    static func startsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let n = CS.length(what)
        return CS.length(s) >= n && CS.compare(CS.slice(s, 0, n), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func endsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let (n, all) = (CS.length(what), CS.length(s))
        return all >= n && CS.compare(CS.slice(s, all - n, all), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func preIncrement<T: Numeric>(_ n: inout T) -> T { n += 1; return n }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func isPrimitive(_ type: Any.Type) -> Bool {
        let all: [Any.Type] = [Bool.self, Unicode.Scalar.self, Int.self, Int8.self, Int16.self, UInt8.self, UInt16.self, UInt32.self, UInt64.self, Double.self, Float.self]
        return all.contains { $0 == type }
    }

    /// object.GetType(): the type of what the value holds, not of the optional around it.
    static func typeOf(_ v: Any?) -> Any.Type {
        guard let x = CS.plain(v) else { return Any.self }
        return type(of: x)
    }

    static func realNumber(_ value: Any?) throws -> Double {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Double { return d }
        if let f = v as? Float { return Double(f) }
        if let d = v as? Decimal { return CS.double(d) }
        if let s = v as? String { return try CS.parseDouble(s) }
        return Double(try CS.wholeNumber(v))
    }

    static func postIncrement<T: Numeric>(_ n: inout T) -> T { let old = n; n += 1; return old }

    static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

    static func cast<T, R>(_ list: [T], to type: R.Type) -> [R] { return list.map { $0 as! R } }

    /// IFormattable.ToString(format, provider).
    static func formatted(_ value: Any, _ format: String?) -> String { return format == nil || format == "" ? CS.str(value) : CS.format(value, format!) }

    /// Console.ForegroundColor and BackgroundColor: kept, but the text in the app has no colors.
    static var consoleColor = ConsoleColor.gray
    static var consoleBackground = ConsoleColor.black

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

    static func at(_ s: String, _ i: Int) -> Unicode.Scalar { return s.unicodeScalars[s.unicodeScalars.index(s.unicodeScalars.startIndex, offsetBy: i)] }

    static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
        let fold = CS.ignoresCase(comparison)
        return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
    }

    static func char(_ code: Int) -> Unicode.Scalar { return Unicode.Scalar(UInt32(truncatingIfNeeded: code)) ?? "\u{FFFD}" }

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func substring(_ s: String, _ start: Int) -> String { return CS.slice(s, start, CS.length(s)) }
    static func substring(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, start, start + count) }

    static func tryParse(_ text: String?, _ value: inout Int) -> Bool {
        let n = text.flatMap { try? CS.parseInt($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Double) -> Bool {
        let n = text.flatMap { CS.toDouble($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Decimal) -> Bool {
        let n = text.flatMap { try? CS.parseDecimal($0) }
        value = n ?? 0
        return n != nil
    }
    static func tryParse(_ text: String?, _ value: inout Bool) -> Bool {
        let b = text.flatMap { try? CS.parseBool($0) }
        value = b ?? false
        return b != nil
    }
    static func tryParse(_ text: String?, _ value: inout Date) -> Bool {
        let d = text.flatMap { try? CS.parseDate($0) }
        value = d ?? Date.distantPast
        return d != nil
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

    /// Convert.ToInt64 for a value of any type: true is 1, null is 0, and numbers are rounded to even.
    static func wholeNumber(_ value: Any?) throws -> Int {
        guard let v = CS.plain(value) else { return 0 }
        switch v {
        case let b as Bool: return b ? 1 : 0
        case let s as String: return try CS.parseInt(s)
        case let c as Unicode.Scalar: return Int(c.value)
        case let i as any BinaryInteger: return Int(i)
        case let e as CSEnumValue: return e.csNumber
        case let d as Decimal: return CS.int(CS.round(d, 0))
        case let d as Double:
            if !(abs(d) < 9.2e18) { throw OverflowException("Value was either too large or too small for an Int64.") }
            return Int(d.rounded(.toNearestOrEven))
        case let f as Float: return try CS.wholeNumber(Double(f))
        default: throw InvalidCastException("Unable to cast object of type '\(type(of: v))' to type 'System.IConvertible'.")
        }
    }

    static func oneChar(_ text: String) throws -> Unicode.Scalar {
        guard let c = text.unicodeScalars.first, text.unicodeScalars.count == 1 else { throw FormatException("String must be exactly one character long.") }
        return c
    }

    static func parseDate(_ text: String, _ format: String? = nil) throws -> Date {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let reader = DateFormatter()
        reader.locale = Locale(identifier: "en_US_POSIX")
        reader.isLenient = false
        if let f = format {
            // Swift writes the weekday as E and AM/PM as a.
            reader.dateFormat = f.replacingOccurrences(of: "dddd", with: "EEEE").replacingOccurrences(of: "ddd", with: "EEE").replacingOccurrences(of: "tt", with: "a").replacingOccurrences(of: "f", with: "S").replacingOccurrences(of: "T", with: "'T'")
            if let d = reader.date(from: t) { return d }
        } else {
            let iso = ISO8601DateFormatter()
            if let d = iso.date(from: t) { return d }
            iso.formatOptions.insert(.withFractionalSeconds)
            if let d = iso.date(from: t) { return d }
            for day in ["yyyy-M-d", "M/d/yyyy", "yyyy/M/d", "MMMM d, yyyy", "MMM d, yyyy", "d MMMM yyyy", "d MMM yyyy"] {
                for time in ["", " H:mm", " H:mm:ss", " h:mm a", " h:mm:ss a", "'T'HH:mm", "'T'HH:mm:ss", "'T'HH:mm:ss.SSS"] {
                    reader.dateFormat = day + time
                    if let d = reader.date(from: t) { return d }
                }
            }
        }
        throw FormatException("String '" + text + "' was not recognized as a valid DateTime.")
    }

    /// Ticks are ten-millionths of a second since the year 1.
    static func fromTicks(_ ticks: Int) -> Date {
        let seconds = ticks / 10_000_000
        let day = Calendar.current.dateComponents([.year, .month, .day], from: CS.addDays(CS.date(2000, 1, 1), Double(seconds / 86400 - 730119)))
        let rest = seconds % 86400
        return CS.date(day.year!, day.month!, day.day!, rest / 3600, rest / 60 % 60, rest % 60).addingTimeInterval(Double(ticks % 10_000_000) / 10_000_000)
    }

    // ---- the phone as a computer ----

    static func parseTimeSpan(_ text: String) throws -> TimeSpan {
        let wrong = FormatException("String '" + text + "' was not recognized as a valid TimeSpan.")
        var t = text.trimmingCharacters(in: .whitespaces)
        let minus = t.hasPrefix("-")
        if minus { t.removeFirst() }
        var parts = t.components(separatedBy: ":")
        var days = 0
        if parts.count == 1 {
            guard let d = Int(t) else { throw wrong }
            return TimeSpan(Double(minus ? -d : d) * 86400)
        }
        if parts.count == 4 {
            guard let d = Int(parts.removeFirst()) else { throw wrong }
            days = d
        } else if let dot = parts[0].firstIndex(of: ".") {
            guard let d = Int(parts[0][..<dot]) else { throw wrong }
            days = d
            parts[0] = String(parts[0][parts[0].index(after: dot)...])
        }
        guard parts.count == 2 || parts.count == 3, let h = Int(parts[0]), let m = Int(parts[1]), let s = Double(parts.count == 3 ? parts[2] : "0") else { throw wrong }
        guard h >= 0, h < 24, m >= 0, m < 60, s >= 0, s < 60 else { throw OverflowException("The TimeSpan string '" + text + "' could not be parsed because at least one of the numeric components is out of range or contains too many digits.") }
        let all = Double(days * 86400 + h * 3600 + m * 60) + s
        return TimeSpan(minus ? -all : all)
    }

    static func folderExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
    }

    static func createFolder(_ path: String) throws {
        do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw IOException(error.localizedDescription) }
    }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
        let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
        if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
    }

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    static func orderBy<T, K: Comparable>(_ list: [T], _ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, key, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { try key($0) ? 1 : 0 }, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { CSTextKey(try key($0), how) }, descending)
    }

    static func allEnvironment() -> Hashtable {
        let all = Hashtable()
        for (k, v) in ProcessInfo.processInfo.environment.sorted(by: { $0.key < $1.key }) { all.put(k, v) }
        return all
    }

    static func set<T>(_ variable: inout T, _ value: T) -> T { variable = value; return value }

    static func consoleWriter() -> StreamWriter { return StreamWriter(put: { print($0, terminator: "") }, save: { }, done: { }) }

    // ---- JSON without a class ----

    static func ofType<T, R>(_ list: [T], _ type: R.Type) -> [R] { return list.compactMap { $0 as? R } }

    static func environment(_ name: String) -> String? { return getenv(name).map { String(cString: $0) } }

    static func setEnvironment(_ name: String, _ value: String?) { if let v = value, v != "" { setenv(name, v, 1) } else { unsetenv(name) } }

    static func lastIndexOf(_ s: String, _ what: String) -> Int { return CS.find(Array(s.unicodeScalars), Array(what.unicodeScalars), from: 0, backwards: true) }

    /// Enum.Parse(typeof(X), text): X must be an enum of the program, or one of the helpers.
    static func parseEnumType(_ t: Any.Type, _ text: String, _ ignoreCase: Bool = true) throws -> Any {
        guard let e = t as? CSEnumValue.Type else { throw ArgumentException("Type provided must be an Enum.") }
        return try e.csParse(text)
    }

    /// Keeps the lowest 32 bits, like (int) in C#.
    static func int32(_ n: Int) -> Int { return Int(Int32(truncatingIfNeeded: n)) }

    static func isNullOrEmpty(_ s: String?) -> Bool { return s?.isEmpty ?? true }

    static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

    static func indexOfAny(_ s: String, _ chars: [Unicode.Scalar]) -> Int { return Array(s.unicodeScalars).firstIndex(where: { chars.contains($0) }) ?? -1 }

    static func lower(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.lowercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

    static func folder(_ f: SpecialFolder) -> String {
        let place: FileManager.SearchPathDirectory = f == .applicationData || f == .commonApplicationData ? .applicationSupportDirectory : f == .localApplicationData ? .cachesDirectory : .documentDirectory
        let path = NSSearchPathForDirectoriesInDomains(place, .userDomainMask, true)[0]
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return path
    }

    static func encodingOf(_ number: Int) throws -> String.Encoding {
        let all: [Int: String.Encoding] = [65001: .utf8, 1200: .utf16LittleEndian, 1201: .utf16BigEndian, 12000: .utf32LittleEndian, 20127: .ascii, 28591: .isoLatin1, 28592: .isoLatin2, 1250: .windowsCP1250, 1251: .windowsCP1251, 1252: .windowsCP1252, 932: .shiftJIS]
        guard let e = all[number] else { throw NotSupportedException("No data is available for encoding \(number).") }
        return e
    }
    static func encodingOf(_ name: String) throws -> String.Encoding {
        let all: [String: Int] = ["utf-8": 65001, "utf-16": 1200, "utf-16le": 1200, "unicode": 1200, "utf-16be": 1201, "utf-32": 12000, "us-ascii": 20127, "ascii": 20127, "iso-8859-1": 28591, "latin1": 28591, "iso-8859-2": 28592, "windows-1250": 1250, "windows-1251": 1251, "windows-1252": 1252, "shift_jis": 932]
        guard let n = all[name.lowercased()] else { throw ArgumentException("'" + name + "' is not a supported encoding name.") }
        return try CS.encodingOf(n)
    }

    static func path(_ parts: [String]) -> String {
        return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
    }

    static func folders(_ folder: String) throws -> [String] {
        if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
        return try FileManager.default.contentsOfDirectory(atPath: folder).sorted().map { (folder as NSString).appendingPathComponent($0) }.filter { CS.folderExists($0) }
    }

    /// For "new Person { Name = ... }".
    static func with<T>(_ value: T, _ change: (inout T) throws -> Void) rethrows -> T {
        var copy = value
        try change(&copy)
        return copy
    }

    /// object.Equals: equal values, or the same object.
    static func same(_ a: Any?, _ b: Any?) -> Bool {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil }
        guard let y = CS.plain(b), type(of: x) == type(of: y) else { return false }
        if let h = x as? AnyHashable, let k = y as? AnyHashable { return h == k }
        return type(of: x) is AnyClass && (x as AnyObject) === (y as AnyObject)
    }

    static func exactNumber(_ value: Any?) throws -> Decimal {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Decimal { return d }
        if let s = v as? String { return try CS.parseDecimal(s) }
        if v is Double || v is Float { return Decimal(string: "\(v)") ?? 0 }
        return Decimal(try CS.wholeNumber(v))
    }

    static func remainder(_ a: Decimal, _ b: Decimal) -> Decimal { return a - CS.truncate(a / b) * b }

    /// Interlocked: one lock for all of them, so that two threads never change the number at the same time.
    static let interlockLock = NSLock()
    @discardableResult static func interlocked<T: Numeric>(_ n: inout T, add: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; n += add; return n }
    @discardableResult static func exchange<T>(_ n: inout T, _ value: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; n = value; return old }
    @discardableResult static func compareExchange<T: Equatable>(_ n: inout T, _ value: T, _ comparand: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; if n == comparand { n = value }; return old }

    static func order<T: Comparable>(_ a: T, _ b: T) -> Int { return a < b ? -1 : a == b ? 0 : 1 }

    /// IComparable.CompareTo for values of any type.
    static func orderOf(_ a: Any?, _ b: Any?) throws -> Int {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil ? 0 : -1 }
        guard let y = CS.plain(b) else { return 1 }
        if let s = x as? String, let t = y as? String { return CS.compare(s, t, .currentCulture) }
        if let s = x as? Bool, let t = y as? Bool { return s == t ? 0 : s ? 1 : -1 }
        func go<T: Comparable>(_ v: T) throws -> Int {
            guard let w = y as? T else { throw ArgumentException("Object must be of type \(T.self).") }
            return v < w ? -1 : v == w ? 0 : 1
        }
        guard let c = x as? any Comparable else { throw ArgumentException("At least one object must implement IComparable.") }
        return try go(c)
    }

    static func groupBy<T, K: Hashable>(_ list: [T], _ key: (T) throws -> K) rethrows -> [CSGroup<K, T>] { return try CS.groupBy(list, key, { $0 }) }
    static func groupBy<T, K: Hashable, V>(_ list: [T], _ key: (T) throws -> K, _ value: (T) throws -> V) rethrows -> [CSGroup<K, V>] {
        var (groups, places) = ([CSGroup<K, V>](), [K: Int]())
        for item in list {
            let k = try key(item)
            if places[k] == nil { places[k] = groups.count; groups.append(CSGroup(key: k, items: [])) }
            groups[places[k]!].items.append(try value(item))
        }
        return groups
    }

    static func max<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
        guard let x = try list.map(f).max(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }

    static func padLeft(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) + s }

    /// string.Format
    static func formatText(_ format: String, _ values: [Any?]) -> String {
        let f = Array(format)
        var (out, i) = ("", 0)
        while i < f.count {
            if (f[i] == "{" || f[i] == "}") && i + 1 < f.count && f[i + 1] == f[i] { out.append(f[i]); i += 2; continue }
            guard f[i] == "{", let end = f[i...].firstIndex(of: "}") else { out.append(f[i]); i += 1; continue }
            let inside = String(f[(i + 1)..<end])
            let colon = inside.firstIndex(of: ":")
            let front = (colon.map { String(inside[..<$0]) } ?? inside).components(separatedBy: ",")
            let n = Int(front[0].trimmingCharacters(in: .whitespaces)) ?? -1
            precondition(values.indices.contains(n), "string.Format has no value for {" + inside + "}")
            let text = colon.map { CS.format(values[n], String(inside[inside.index(after: $0)...])) } ?? CS.str(values[n])
            out += front.count > 1 ? CS.align(text, Int(front[1].trimmingCharacters(in: .whitespaces)) ?? 0) : text
            i = end + 1
        }
        return out
    }

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
    }

    static func urlEncode(_ text: String) -> String {
        return text.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")) ?? text
    }

    static func urlDecode(_ text: String) -> String { return text.removingPercentEncoding ?? text }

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

    static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

    static func parseDouble(_ text: String) throws -> Double {
        guard let n = CS.toDouble(text) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func copyChange() -> Exception { return NotSupportedException("This collection is a copy in Swift, so changing it here would be lost. Use an ArrayList or a Hashtable.") }

    static func split(_ s: String, _ chars: [Unicode.Scalar], count: Int = Int.max, options: StringSplitOptions = []) -> [String] {
        return CS.split(s, texts: chars.isEmpty ? [" ", "\t", "\r", "\n"] : chars.map { String($0) }, count: count, options: options)
    }
    static func split(_ s: String, texts: [String], count: Int = Int.max, options: StringSplitOptions = []) -> [String] {
        let u = Array(s.unicodeScalars)
        let marks = texts.map { Array($0.unicodeScalars) }.filter { !$0.isEmpty }
        var (parts, start, i) = ([String](), 0, 0)
        func add(_ from: Int, _ to: Int) {
            var part = CS.text(Array(u[from..<to]))
            if options.contains(.trimEntries) { part = CS.trim(part, nil) }
            if !options.contains(.removeEmptyEntries) || !part.isEmpty { parts.append(part) }
        }
        while i < u.count {
            if parts.count < count - 1, let m = marks.first(where: { m in i + m.count <= u.count && m.indices.allSatisfy { u[i + $0] == m[$0] } }) {
                add(start, i)
                i += m.count
                start = i
            } else { i += 1 }
        }
        if count > 0 { add(start, u.count) }
        return parts
    }

    static func url(_ text: String) throws -> URL {
        // A full file path is a file:// address, as new Uri("C:\\...") or new Uri("/...") gives in .NET.
        if text.hasPrefix("/") || text.hasPrefix("\\\\") { return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/")) }
        if text.count > 2, text.dropFirst().hasPrefix(":"), text.first!.isLetter, ["\\", "/"].contains(text[text.index(text.startIndex, offsetBy: 2)]) {
            return URL(fileURLWithPath: text.replacingOccurrences(of: "\\", with: "/"))
        }
        guard let u = URL(string: text), u.scheme != nil else { throw FormatException("Invalid URI: The format of the URI could not be determined.") }
        return u
    }

    static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

    static func fileAttributes(_ path: String) throws -> FileAttributes {
        let found: [FileAttributeKey: Any]
        do { found = try FileManager.default.attributesOfItem(atPath: path) } catch { throw CS.fileError(path, error) }
        var all: FileAttributes = []
        if CS.folderExists(path) { all.insert(.directory) }
        if let kind = found[.type] as? FileAttributeType, kind == .typeSymbolicLink { all.insert(.reparsePoint) }
        if (path as NSString).lastPathComponent.hasPrefix(".") { all.insert(.hidden) }
        if let mode = found[.posixPermissions] as? Int, mode & 0o200 == 0 { all.insert(.readOnly) }
        return all.isEmpty ? .normal : all
    }

    /// Only "read only" exists on an iPhone.
    static func setFileAttributes(_ path: String, _ new: FileAttributes) throws {
        do {
            let mode = try FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? Int ?? 0o644
            try FileManager.default.setAttributes([.posixPermissions: new.contains(.readOnly) ? mode & ~0o222 : mode | 0o200], ofItemAtPath: path)
        } catch { throw CS.fileError(path, error) }
    }

    static func deleteFile(_ path: String) throws {
        if !CS.fileExists(path) { return }
        do { try FileManager.default.removeItem(atPath: path) } catch { throw CS.fileError(path, error) }
    }

    static func insert(_ s: String, _ at: Int, _ new: String) -> String { return CS.slice(s, 0, at) + new + CS.substring(s, at) }

    static func remove(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, 0, start) + CS.substring(s, start + count) }
    @discardableResult static func remove<T: Equatable>(_ list: inout [T], _ item: T) -> Bool {
        guard let i = list.firstIndex(of: item) else { return false }
        list.remove(at: i)
        return true
    }

    static func find(_ s: [Unicode.Scalar], _ what: [Unicode.Scalar], from: Int, backwards: Bool = false) -> Int {
        let last = s.count - what.count
        if from < 0 || from > last { return -1 }
        let places = backwards ? Array((from...last).reversed()) : Array(from...last)
        for i in places where what.indices.allSatisfy({ s[i + $0] == what[$0] }) { return i }
        return -1
    }

    static func upper(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.uppercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
    }

    static func parseDecimal(_ text: String) throws -> Decimal {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseBool(_ text: String) throws -> Bool {
        switch text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "true": return true
        case "false": return false
        default: throw FormatException("String '" + text + "' was not recognized as a valid Boolean.")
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

    static func int(_ d: Decimal) -> Int { return NSDecimalNumber(decimal: CS.truncate(d)).intValue }

    static func round(_ d: Decimal, _ digits: Int, _ how: MidpointRounding = .toEven) -> Decimal {
        switch how {
        case .toEven: return CS.rounded(d, digits, .bankers)
        case .awayFromZero: return CS.rounded(d, digits, .plain)
        case .toZero: return CS.rounded(d, digits, d < 0 ? .up : .down)
        case .toNegativeInfinity: return CS.rounded(d, digits, .down)
        case .toPositiveInfinity: return CS.rounded(d, digits, .up)
        }
    }
    static func round(_ d: Double, _ digits: Int, _ how: MidpointRounding = .toEven) -> Double {
        let power = pow(10.0, Double(digits))
        let n = d * power
        switch how {
        case .toEven: return n.rounded(.toNearestOrEven) / power
        case .awayFromZero: return n.rounded(.toNearestOrAwayFromZero) / power
        case .toZero: return n.rounded(.towardZero) / power
        case .toNegativeInfinity: return n.rounded(.down) / power
        case .toPositiveInfinity: return n.rounded(.up) / power
        }
    }

    static func addDays(_ d: Date, _ days: Double) -> Date {
        let whole = days.rounded(.towardZero)
        return Calendar.current.date(byAdding: .day, value: Int(whole), to: d)!.addingTimeInterval((days - whole) * 86400)
    }

    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func copyFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
        if CS.fileExists(to) && !overwrite { throw IOException("The file '" + to + "' already exists.") }
        try CS.writeBytes(to, try CS.readBytes(from))
    }

    static func moveFile(_ from: String, _ to: String, overwrite: Bool = false) throws {
        if CS.fileExists(to) {
            if !overwrite { throw IOException("Cannot create a file when that file already exists.") }
            try CS.deleteFile(to)
        }
        do { try FileManager.default.moveItem(atPath: from, toPath: to) } catch { throw CS.fileError(from, error) }
    }

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func deleteFolder(_ path: String, _ all: Bool) throws {
        if !CS.folderExists(path) { throw DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        let inside = try FileManager.default.contentsOfDirectory(atPath: path)
        if !all && !inside.isEmpty { throw IOException("The directory is not empty. : '" + path + "'") }
        try FileManager.default.removeItem(atPath: path)
    }

    static func files(_ folder: String, _ pattern: String = "*", deep: Bool = false) throws -> [String] {
        if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
        let names = deep ? try FileManager.default.subpathsOfDirectory(atPath: folder) : try FileManager.default.contentsOfDirectory(atPath: folder)
        let wanted = "^" + NSRegularExpression.escapedPattern(for: pattern).replacingOccurrences(of: "\\*", with: ".*").replacingOccurrences(of: "\\?", with: ".") + "$"
        return names.sorted().filter { ($0 as NSString).lastPathComponent.range(of: pattern == "*.*" ? "" : wanted, options: [.regularExpression, .caseInsensitive]) != nil || pattern == "*.*" }
            .map { (folder as NSString).appendingPathComponent($0) }.filter { CS.fileExists($0) }
    }

    static func truncate(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, d < 0 ? .up : .down) }

    /// The order C# uses: text by the rules of the language, other things by size.
    static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
        if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
        return a < b
    }

    /// The number after the comma in $"{x,10}".
    static func align(_ s: String, _ width: Int) -> String { return width < 0 ? CS.padRight(s, -width) : CS.padLeft(s, width) }

    /// Task.Result and Task.Wait(): waits on this thread. Do not use it on the main thread for work that needs the main thread.
    static func wait<T>(_ task: Task<T, Error>) throws -> T {
        let done = DispatchSemaphore(value: 0)
        let box = CSBox<Result<T, Error>?>(nil)
        Task.detached { do { box.value = .success(try await task.value) } catch { box.value = .failure(error) }; done.signal() }
        done.wait()
        return try box.value!.get()
    }
    static func wait<T>(_ task: Task<T, Error>, _ milliseconds: Int) throws -> Bool {
        let done = DispatchSemaphore(value: 0)
        Task.detached { _ = try? await task.value; done.signal() }
        return done.wait(timeout: .now() + .milliseconds(milliseconds)) == .success
    }

    static func text(_ scalars: [Unicode.Scalar]) -> String {
        var s = String.UnicodeScalarView()
        s.append(contentsOf: scalars)
        return String(s)
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
    }

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
    }

    static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var (from, to) = (d, Decimal())
        NSDecimalRound(&to, &from, digits, mode)
        return to
    }
}

/// Keeps the items in the order they were added.
class Hashtable: CSMap {
    private var entries = [AnyHashable: DictionaryEntry]()
    fileprivate var order = [AnyHashable]()
    private let ignoreCase: Bool
    init(ignoreCase: Bool = false) { self.ignoreCase = ignoreCase }
    init(_ from: CSMap, ignoreCase: Bool = false) {
        self.ignoreCase = ignoreCase
        for k in from.csKeys { put(k, from.lookUp(k)) }
    }
    private func id(_ key: Any?) -> AnyHashable {
        guard let k = CS.plain(key) else { preconditionFailure("A key cannot be null.") }
        if let s = k as? String { return AnyHashable(ignoreCase ? s.lowercased() : s) }
        if let h = k as? AnyHashable { return h }
        return AnyHashable(ObjectIdentifier(k as AnyObject))
    }
    var count: Int { return order.count }
    var csCount: Int { return order.count }
    var csItems: [Any?] { return order.map { entries[$0]! } }
    var csKeys: [Any] { return order.map { entries[$0]!.key } }
    var csValues: [Any?] { return order.map { entries[$0]!.value } }
    subscript(_ key: Any?) -> Any? { get { return lookUp(key) } set { put(key, newValue) } }
    func lookUp(_ key: Any?) -> Any? { return entries[id(key)]?.value }
    func has(_ key: Any?) -> Bool { return entries[id(key)] != nil }
    func put(_ key: Any?, _ value: Any?) {
        let i = id(key)
        if entries[i] == nil { order.append(i) }
        entries[i] = DictionaryEntry(entries[i]?.key ?? CS.plain(key)!, value)
    }
    func addNew(_ key: Any?, _ value: Any?) throws {
        if has(key) { throw ArgumentException("Item has already been added. Key in dictionary: '" + CS.str(key) + "'  Key being added: '" + CS.str(key) + "'") }
        put(key, value)
    }
    func drop(_ key: Any?) {
        let i = id(key)
        if entries.removeValue(forKey: i) != nil { order.removeAll { $0 == i } }
    }
    func dropAll() { entries = [:]; order = [] }
    func hasValue(_ value: Any?) -> Bool { return csValues.contains { CS.same($0, value) } }
    func copy() -> Hashtable { return Hashtable(self, ignoreCase: ignoreCase) }
}

class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) {
        groups = CSGroups(result, text, count, aliases)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
    }
}

class CSRegex: CustomStringConvertible {
    private let regex: NSRegularExpression
    private let pattern: String
    /// C# lets two groups have one name, and names with _; Apple's regex does not. Each name lists its groups here.
    private var aliases = [String: [String]]()
    init(_ pattern: String, _ options: RegexOptions = []) throws {
        self.pattern = pattern
        var o: NSRegularExpression.Options = []
        if options.contains(.ignoreCase) { o.insert(.caseInsensitive) }
        if options.contains(.multiline) { o.insert(.anchorsMatchLines) }
        if options.contains(.singleline) { o.insert(.dotMatchesLineSeparators) }
        if options.contains(.ignorePatternWhitespace) { o.insert(.allowCommentsAndWhitespace) }
        var given = pattern as NSString
        let find = try! NSRegularExpression(pattern: "(?<!\\\\)\\(\\?<([A-Za-z_]\\w*)>")
        let found = find.matches(in: pattern, range: NSRange(location: 0, length: given.length))
        // Apple's names are letters and digits only, so every named group gets one of its own: csg1, csg2...
        var renames = [(NSRange, String)]()
        for (i, r) in found.enumerated() {
            let name = given.substring(with: r.range(at: 1)), own = "csg" + String(i + 1)
            aliases[name, default: []].append(own)
            renames.append((r.range(at: 1), own))
        }
        for (range, to) in renames.reversed() { given = given.replacingCharacters(in: range, with: to) as NSString }
        do { regex = try NSRegularExpression(pattern: given as String, options: o) } catch { throw ArgumentException("Invalid pattern '" + pattern + "'.") }
    }
    var description: String { return pattern }
    private func all(_ text: String) -> [NSTextCheckingResult] { return regex.matches(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) }
    func isMatch(_ text: String) -> Bool { return regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) != nil }
    func matches(_ text: String) -> [CSMatch] { return all(text).map { CSMatch($0, text, regex.numberOfCaptureGroups, aliases) } }
    func match(_ text: String) -> CSMatch {
        return CSMatch(regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)), text, regex.numberOfCaptureGroups, aliases)
    }
    /// Starts looking at a position. ^ and (?<=...) still see the text before it.
    func match(_ text: String, from start: Int) -> CSMatch {
        let (all, skip) = ((text as NSString).length, CS.slice(text, 0, start).utf16.count)
        return CSMatch(regex.firstMatch(in: text, options: [.withTransparentBounds, .withoutAnchoringBounds], range: NSRange(location: skip, length: all - skip)), text, regex.numberOfCaptureGroups, aliases)
    }
    /// The numbers of the groups without a name, then the names.
    var groupNames: [String] {
        let find = try! NSRegularExpression(pattern: "\\(\\?<([A-Za-z_]\\w*)>")
        let names = find.matches(in: pattern, range: NSRange(location: 0, length: (pattern as NSString).length)).map { (pattern as NSString).substring(with: $0.range(at: 1)) }
        var unique = [String]()
        for n in names where !unique.contains(n) { unique.append(n) }
        return (0...Swift.max(0, regex.numberOfCaptureGroups - names.count)).map { String($0) } + unique
    }
    func replace(_ text: String, _ change: (CSMatch) throws -> String) rethrows -> String {
        let ns = text as NSString
        var (out, at) = ("", 0)
        for r in all(text) {
            out += ns.substring(with: NSRange(location: at, length: r.range.location - at))
            out += try change(CSMatch(r, text, regex.numberOfCaptureGroups, aliases))
            at = r.range.location + r.range.length
        }
        return out + ns.substring(from: at)
    }
    /// $1, ${name}, $& and $$ mean the same as in C#.
    func replace(_ text: String, _ with: String) -> String {
        let f = Array(with)
        return replace(text) { m in
            var (out, i) = ("", 0)
            while i < f.count {
                guard f[i] == "$", i + 1 < f.count else { out.append(f[i]); i += 1; continue }
                if f[i + 1] == "$" { out += "$"; i += 2; continue }
                if f[i + 1] == "&" { out += m.value; i += 2; continue }
                if f[i + 1] == "{", let end = f[i...].firstIndex(of: "}") {
                    let name = String(f[(i + 2)..<end])
                    out += Int(name).map { m.groups[$0].value } ?? m.groups[name].value
                    i = end + 1
                    continue
                }
                var n = i + 1
                while n < f.count, f[n].isNumber, let g = Int(String(f[(i + 1)...n])), g < m.groups.count { n += 1 }
                if n == i + 1 { out += "$"; i += 1; continue }
                out += m.groups[Int(String(f[(i + 1)..<n]))!].value
                i = n
            }
            return out
        }
    }
    func split(_ text: String, _ count: Int = 0) -> [String] {
        let ns = text as NSString
        var (parts, at) = ([String](), 0)
        for (n, m) in matches(text).enumerated() where count <= 0 || n < count - 1 {
            parts.append(ns.substring(with: NSRange(location: at, length: m.start - at)))
            for g in 1..<Swift.max(1, m.groups.count) where m.groups[g].success { parts.append(m.groups[g].value) }
            at = m.start + (m.value as NSString).length
        }
        return parts + [ns.substring(from: at)]
    }
}

/// Names with text, such as headers. A name can be there more than once, and capitals do not matter.
class NameValueCollection: CustomStringConvertible, CSDynamic {
    private var all = [(name: String, values: [String])]()
    private func find(_ name: String) -> Int? { return all.firstIndex { $0.name.lowercased() == name.lowercased() } }
    var count: Int { return all.count }
    var allKeys: [String] { return all.map { $0.name } }
    subscript(_ name: String) -> String? {
        get { return find(name).map { all[$0].values.joined(separator: ",") } }
        set {
            let list = newValue.map { [$0] } ?? []
            if let i = find(name) { all[i].values = list } else { all.append((name: name, values: list)) }
        }
    }
    func add(_ name: String, _ value: String) { if let i = find(name) { all[i].values.append(value) } else { all.append((name: name, values: [value])) } }
    func remove(_ name: String) { if let i = find(name) { all.remove(at: i) } }
    func clear() { all = [] }
    // By name, for PowerShell: $q["name"] = value, $q.Add(...), $q.ToString().
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "count": return .some(count)
        case "allkeys", "keys": return .some(allKeys)
        default: return nil
        }
    }
    func csCall(_ n: String, _ a: [Any?]) throws -> Any?? {
        func text(_ i: Int) -> String { return i < a.count ? CS.str(a[i]) : "" }
        switch (n, a.count) {
        case ("get_item", 1): return .some(self[text(0)])
        case ("set_item", 2): self[text(0)] = CS.plain(a[1]) == nil ? nil : text(1); return .some(nil)
        case ("add", 2): add(text(0), text(1)); return .some(nil)
        case ("set", 2): self[text(0)] = text(1); return .some(nil)
        case ("get", 1): return .some(self[text(0)])
        case ("remove", 1): remove(text(0)); return .some(nil)
        case ("clear", 0): clear(); return .some(nil)
        case ("tostring", 0): return .some(description)
        default: return nil
        }
    }
    var csNames: [String] { return ["Count", "AllKeys"] }
    /// As the part of a web address after the question mark.
    var description: String {
        func code(_ s: String) -> String { return CS.urlEncode(s).replacingOccurrences(of: "%20", with: "+") }
        return all.flatMap { item in item.values.map { code(item.name) + "=" + code($0) } }.joined(separator: "&")
    }
}

enum ConsoleColor: Int, CSEnum {
    case black, darkBlue, darkGreen, darkCyan, darkRed, darkMagenta, darkYellow, gray, darkGray, blue, green, cyan, red, magenta, yellow, white
    var description: String {
        switch self { case .black: return "Black"; case .darkBlue: return "DarkBlue"; case .darkGreen: return "DarkGreen"; case .darkCyan: return "DarkCyan"; case .darkRed: return "DarkRed"; case .darkMagenta: return "DarkMagenta"; case .darkYellow: return "DarkYellow"; case .gray: return "Gray"; case .darkGray: return "DarkGray"; case .blue: return "Blue"; case .green: return "Green"; case .cyan: return "Cyan"; case .red: return "Red"; case .magenta: return "Magenta"; case .yellow: return "Yellow"; case .white: return "White" }
    }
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

/// A program. An iPhone app is the only program it can see; a few others are done inside the app (see CSPrograms).
final class CSProcess: CSDynamic {
    static let current = CSProcess(Int(ProcessInfo.processInfo.processIdentifier), ProcessInfo.processInfo.processName)
    var startInfo = ProcessStartInfo()
    let id: Int
    var processName: String
    var exitCode = 0
    private(set) var hasExited = false
    var enableRaisingEvents = false
    var standardOutput = StreamReader(text: "")
    var standardError = StreamReader(text: "")
    private var input = "", out = "", err = ""
    lazy var standardInput = StreamWriter(put: { [unowned self] in self.input += $0 }, save: { }, done: { })
    var outputDataReceived = [(Any?, DataReceivedEventArgs) throws -> Void]()
    var errorDataReceived = [(Any?, DataReceivedEventArgs) throws -> Void]()
    var exited = [EventHandler]()
    let startTime = Date()

    init(_ id: Int, _ name: String) { self.id = id; processName = name }
    convenience init() { self.init(0, "") }

    static func getCurrentProcess() -> CSProcess { return current }
    static func getProcesses() -> [CSProcess] { return [current] }
    static func getProcessesByName(_ name: String) -> [CSProcess] { return name.lowercased() == current.processName.lowercased() ? [current] : [] }
    static func getProcessById(_ id: Int) throws -> CSProcess {
        if id == current.id { return current }
        throw ArgumentException("Process with an Id of " + String(id) + " is not running.")
    }
    @discardableResult static func start(_ info: ProcessStartInfo) throws -> CSProcess { let p = CSProcess(); p.startInfo = info; _ = try p.start(); return p }
    @discardableResult static func start(_ file: String, _ arguments: String = "") throws -> CSProcess { return try start(ProcessStartInfo(file, arguments)) }

    /// The in-app browser that stands in for Chrome or Edge, while it runs.
    private var browser: AnyObject?

    /// Runs the program to the end at once; the output waits to be read.
    func start() throws -> Bool {
        let args = startInfo.argumentList.isEmpty ? CSPrograms.words(startInfo.arguments) : startInfo.argumentList
        processName = ((startInfo.fileName.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension
        // chrome.exe and msedge.exe: a hidden browser in the app, controlled through DevTools like the real one.
        if CSDevTools.isBrowser(startInfo.fileName) {
            browser = try CSDevTools.launch(args)
            hasExited = false
            return true
        }
        if startInfo.redirectStandardInput && input == "" { }
        // yt-dlp and ffmpeg with their output read: they run beside the app, and each line can be read as it comes,
        // so a progress bar moves while they download.
        if startInfo.redirectStandardOutput && CSPrograms.isLong(startInfo.fileName) {
            let o = StreamReader(pipe: ()), e = StreamReader(pipe: ())
            standardOutput = o
            standardError = startInfo.redirectStandardError ? e : StreamReader(text: "")
            hasExited = false
            let file = startInfo.fileName, given = input, showErrors = startInfo.redirectStandardError, done = DispatchSemaphore(value: 0)
            ended = done
            Thread.detachNewThread { [self] in
                var r: (out: String, err: String, code: Int)
                do { r = try CSPrograms.run(file, args, given, onLine: { o.feed($0 + "\n") }) }
                catch { r = ("", CS.exception(error).message + "\n", 1) }
                self.out = r.out; self.err = r.err
                if showErrors { e.feed(r.err) } else if r.err != "" { print(r.err, terminator: "") }
                self.exitCode = r.code
                self.hasExited = true
                o.finish(); e.finish()
                done.signal()
                for h in self.exited { try? h(self, EventArgs()) }
            }
            return true
        }
        let r = try CSPrograms.run(startInfo.fileName, args, input)
        (out, err, exitCode) = r
        if !startInfo.redirectStandardOutput { if r.out != "" { print(r.out, terminator: "") } }
        if !startInfo.redirectStandardError { if r.err != "" { print(r.err, terminator: "") } }
        standardOutput = StreamReader(text: startInfo.redirectStandardOutput ? r.out : "")
        standardError = StreamReader(text: startInfo.redirectStandardError ? r.err : "")
        hasExited = true
        for h in exited { try h(self, EventArgs()) }
        return true
    }
    private func lines(_ text: String) -> [String] { var l = text.components(separatedBy: "\n").map { $0.hasSuffix("\r") ? String($0.dropLast()) : $0 }; if l.last == "" { l.removeLast() }; return l }
    /// Set while yt-dlp or ffmpeg runs beside the app: signalled when it ends.
    private var ended: DispatchSemaphore?
    func beginOutputReadLine() throws {
        if ended != nil { read(standardOutput, outputDataReceived); return }
        for l in lines(out) { for h in outputDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in outputDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    func beginErrorReadLine() throws {
        if ended != nil { read(standardError, errorDataReceived); return }
        for l in lines(err) { for h in errorDataReceived { try h(self, DataReceivedEventArgs(l)) } }
        for h in errorDataReceived { try h(self, DataReceivedEventArgs(nil)) }
    }
    /// Raises the event for each line while the program runs, then once with null at the end.
    private func read(_ from: StreamReader, _ handlers: [(Any?, DataReceivedEventArgs) throws -> Void]) {
        Thread.detachNewThread { [self] in
            while let l = from.readLine() { for h in handlers { try? h(self, DataReceivedEventArgs(l)) } }
            for h in handlers { try? h(self, DataReceivedEventArgs(nil)) }
        }
    }
    func waitForExit() { if let d = ended { d.wait(); d.signal() } }
    func waitForExit(_ milliseconds: Int) -> Bool {
        guard let d = ended else { return true }
        if d.wait(timeout: .now() + .milliseconds(max(0, milliseconds))) == .timedOut { return false }
        d.signal(); return true
    }
    func kill() throws {
        if self === CSProcess.current { throw InvalidOperationException("An iPhone app cannot end itself.") }
        #if canImport(WebKit)
        (browser as? CSBrowser)?.close()
        #endif
        if browser != nil { browser = nil; hasExited = true; exitCode = -1 }
    }
    func kill(_ entireProcessTree: Bool) throws { try kill() }
    func close() { }
    func refresh() { }
    var responding: Bool { return true }
    var mainWindowTitle: String { return "" }
    var mainModule: ProcessModule { return ProcessModule(Bundle.main.executablePath ?? processName) }
    var workingSet64: Int { return CSProcess.memory() }
    var privateMemorySize64: Int { return CSProcess.memory() }
    var pagedMemorySize64: Int { return CSProcess.memory() }
    var virtualMemorySize64: Int { return CSProcess.memory() }
    var nonpagedSystemMemorySize64: Int { return 0 }
    var handleCount: Int { return 0 }
    var totalProcessorTime: TimeSpan { return TimeSpan(Double(clock()) / Double(CLOCKS_PER_SEC)) }
    var threads: [Any] { return [] }
    /// The memory the app uses, in bytes.
    static func memory() -> Int {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<natural_t>.size)
        let ok = withUnsafeMutablePointer(to: &info) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count) } }
        return ok == KERN_SUCCESS ? Int(info.resident_size) : 0
    }

    func csGet(_ n: String) -> Any?? {
        switch n {
        case "id": return .some(id)
        case "processname", "name": return .some(processName)
        case "exitcode": return .some(exitCode)
        case "hasexited": return .some(hasExited)
        case "starttime": return .some(startTime)
        case "workingset64", "workingset", "ws", "privatememorysize64", "pagedmemorysize64", "pm", "virtualmemorysize64", "vm": return .some(workingSet64)
        case "nonpagedsystemmemorysize64", "npm", "handlecount", "handles": return .some(0)
        case "totalprocessortime": return .some(totalProcessorTime)
        case "cpu": return .some(totalProcessorTime.totalSeconds)
        case "mainmodule": return .some(mainModule)
        case "path": return .some(mainModule.fileName)
        case "mainwindowtitle": return .some(mainWindowTitle)
        case "responding": return .some(true)
        case "standardoutput": return .some(standardOutput)
        case "standarderror": return .some(standardError)
        case "startinfo": return .some(startInfo)
        default: return nil
        }
    }
    func csCall(_ n: String, _ args: [Any?]) throws -> Any?? {
        switch n {
        case "waitforexit" where browser != nil: return .some(args.isEmpty ? nil : false)
        case "waitforexit": return .some(args.isEmpty ? nil : true)
        case "kill": try kill(); return .some(nil)
        case "refresh", "close", "dispose": return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Handles", "WS", "CPU", "Id", "ProcessName"] }
}

// ---- WMI ----

class XmlDocument: XmlNode {
    init() { super.init("#document") }
    var documentElement: XmlElement? { return childNodes.first { $0 is XmlElement } as? XmlElement }
    func loadXml(_ text: String) throws { try load([UInt8](text.utf8)) }
    func load(_ bytes: [UInt8]) throws {
        childNodes = []
        let parser = XMLParser(data: Data(bytes))
        let reader = CSXmlReader(self)
        parser.delegate = reader
        if !parser.parse() { throw XmlException((parser.parserError?.localizedDescription ?? "This is not XML.") + " Line \(parser.lineNumber), position \(parser.columnNumber).") }
    }
}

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

/// new BrushConverter().ConvertFrom("#3B9EFF")
final class CSBrushConverter {
    func convertFrom(_ v: Any?) throws -> Any { return try CSBrush.parse(v) }
    func convertFromString(_ v: String?) throws -> Any { return try CSBrush.parse(v) }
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

/// A type that PowerShell code can make from values: [xml]$text, or New-Object System.Drawing.Font "Segoe UI", 9.
protocol CSMakeable { static func csMake(_ args: [Any?]) throws -> Any? }

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

typealias EventHandler = (Any?, EventArgs) throws -> Void

class InvalidCastException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified cast is not valid." }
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

/// What BeginInvoke gives: is the work done yet?
final class CSAsyncResult: CSDynamic, @unchecked Sendable {
    private let lock = NSLock()
    private var done = false
    var isCompleted: Bool { lock.lock(); defer { lock.unlock() }; return done }
    func finish() { lock.lock(); done = true; lock.unlock() }
    func csGet(_ n: String) -> Any?? { return n == "iscompleted" ? .some(isCompleted) : nil }
}

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

struct RegexOptions: OptionSet {
    let rawValue: Int
    static let none: RegexOptions = []
    static let ignoreCase = RegexOptions(rawValue: 1)
    static let multiline = RegexOptions(rawValue: 2)
    static let compiled = RegexOptions(rawValue: 8)
    static let singleline = RegexOptions(rawValue: 16)
    static let ignorePatternWhitespace = RegexOptions(rawValue: 32)
    static let cultureInvariant = RegexOptions(rawValue: 512)
}

/// IEnumerable: anything foreach can go through.
protocol CSItems { var csItems: [Any?] { get } }
extension Array: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Set: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Dictionary: CSItems { var csItems: [Any?] { return map { DictionaryEntry($0.key, $0.value) } } }
extension String: CSItems { var csItems: [Any?] { return unicodeScalars.map { $0 as Any? } } }

/// IDictionary. A Swift dictionary can be read this way; changing it would only change a copy, so that fails.
protocol CSMap: CSCollection {
    var csKeys: [Any] { get }
    var csValues: [Any?] { get }
    func lookUp(_ key: Any?) -> Any?
    func has(_ key: Any?) -> Bool
    func put(_ key: Any?, _ value: Any?) throws
    func addNew(_ key: Any?, _ value: Any?) throws
    func drop(_ key: Any?) throws
    func dropAll() throws
}
extension Dictionary: CSMap {
    var csKeys: [Any] { return keys.map { $0 as Any } }
    var csValues: [Any?] { return values.map { CS.plain($0) } }
    private func found(_ key: Any?) -> Value? { return (CS.plain(key) as? Key).flatMap { self[$0] } }
    func lookUp(_ key: Any?) -> Any? { return CS.plain(found(key)) }
    func has(_ key: Any?) -> Bool { return found(key) != nil }
    func put(_ key: Any?, _ value: Any?) throws { throw CS.copyChange() }
    func addNew(_ key: Any?, _ value: Any?) throws { throw CS.copyChange() }
    func drop(_ key: Any?) throws { throw CS.copyChange() }
    func dropAll() throws { throw CS.copyChange() }
}

class XmlNode: CSItems {
    let name: String
    var value: String?
    fileprivate(set) weak var parentNode: XmlNode?
    fileprivate(set) var childNodes = [XmlNode]()
    init(_ name: String, _ value: String? = nil) { self.name = name; self.value = value }
    var csItems: [Any?] { return childNodes.map { $0 as Any? } }
    var attributes: [XmlAttribute]? { return nil }
    var hasChildNodes: Bool { return !childNodes.isEmpty }
    var innerText: String {
        get { return value ?? childNodes.map { $0.innerText }.joined() }
        set { if value != nil { value = newValue } else { childNodes = []; append(XmlText("#text", newValue)) } }
    }
    func child(_ name: String) -> XmlElement? { return childNodes.first { $0 is XmlElement && $0.name == name } as? XmlElement }
    func append(_ node: XmlNode) { node.parentNode = self; childNodes.append(node) }
    var innerXml: String { return childNodes.map { $0.outerXml }.joined() }
    var outerXml: String { return innerXml }
    func elements(_ name: String) -> [XmlNode] {
        var all = [XmlNode]()
        for c in childNodes where c is XmlElement {
            if name == "*" || c.name == name { all.append(c) }
            all += c.elements(name)
        }
        return all
    }
    fileprivate func escaped(_ s: String) -> String { return s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;") }
}

/// IList. An array can be read this way; changing it would only change a copy, so that fails.
protocol CSList: CSCollection {
    func item(_ i: Int) -> Any?
    func setItem(_ i: Int, _ value: Any?) throws
    func addItem(_ value: Any?) throws -> Int
    func insertItem(_ i: Int, _ value: Any?) throws
    func removeItem(_ i: Int) throws
    func clearItems() throws
}
extension CSList {
    func place(_ value: Any?) -> Int { return csItems.firstIndex { CS.same($0, value) } ?? -1 }
}
extension Array: CSList {
    func item(_ i: Int) -> Any? { return CS.plain(self[i]) }
    func setItem(_ i: Int, _ value: Any?) throws { throw CS.copyChange() }
    func addItem(_ value: Any?) throws -> Int { throw CS.copyChange() }
    func insertItem(_ i: Int, _ value: Any?) throws { throw CS.copyChange() }
    func removeItem(_ i: Int) throws { throw CS.copyChange() }
    func clearItems() throws { throw CS.copyChange() }
}

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

/// Finding properties and methods by name while the app runs, which .NET does with reflection.
/// Objects of the app's own classes are read with Mirror; helper classes answer through CSDynamic.
enum CSReflect {
    /// Is the value of this type? Works for classes, structs, enums and protocols.
    static func isInstance(_ v: Any, _ t: Any.Type) -> Bool {
        func check<T>(_: T.Type) -> Bool { return v is T }
        return _openExistential(t, do: check)
    }
    /// Can a value of type a be used where type b is asked for?
    static func isAssignable(_ a: Any.Type, to b: Any.Type) -> Bool {
        func outer<B>(_: B.Type) -> Bool {
            func inner<A>(_: A.Type) -> Bool { return A.self is B.Type }
            return _openExistential(a, do: inner)
        }
        return a == b || _openExistential(b, do: outer)
    }
    /// The common types by their name in PowerShell or .NET, in lower case.
    static func builtIn(_ name: String) -> Any.Type? {
        let n = name.hasPrefix("system.") ? String(name.dropFirst(7)) : name
        switch n {
        case "int", "int32", "long", "int64": return Int.self
        case "string": return String.self
        case "double", "single", "float": return Double.self
        case "decimal": return Decimal.self
        case "bool", "boolean": return Bool.self
        case "datetime": return Date.self
        case "timespan": return TimeSpan.self
        case "char": return Unicode.Scalar.self
        case "byte": return UInt8.self
        case "hashtable", "collections.hashtable": return Hashtable.self
        case "collections.arraylist", "arraylist": return ArrayList.self
        case "uri": return URL.self
        case "math": return CSMath.self
        case "type": return Any.Type.self
        default: return nil
        }
    }
    static func wrapped(_ t: Any.Type) -> Any.Type? { return (t as? CSOptionalType.Type)?.csWrapped }
    static func element(_ t: Any.Type) -> Any.Type? { return (t as? CSArrayType.Type)?.csElement }
    static func name(_ t: Any.Type) -> String { return String(reflecting: t) }

    /// A whole number from any value; text such as "3.7" is rounded, as PowerShell does.
    static func int(_ v: Any?) throws -> Int {
        if let s = CS.plain(v) as? String {
            let t = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "")
            if t == "" { return 0 }
            if let i = Int(t) { return i }
            if t.lowercased().hasPrefix("0x"), let i = Int(t.dropFirst(2), radix: 16) { return i }
            if let d = Double(t) { return try CS.wholeNumber(d) }
        }
        return try CS.wholeNumber(v)
    }
    static func double(_ v: Any?) throws -> Double {
        if let s = CS.plain(v) as? String { let t = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ""); if t == "" { return 0 }; if let d = Double(t) { return d } }
        return try CS.realNumber(v)
    }
    /// The items of a list, or the value alone.
    static func items(_ v: Any?) -> [Any?] {
        guard let x = CS.plain(v) else { return [] }
        if x is String { return [x] }
        return (x as? CSItems)?.csItems ?? [x]
    }

    /// A value of type t made from any number or text: nil when t is not a number type.
    static func number(_ v: Any, _ t: Any.Type) throws -> Any? {
        let kinds: [Any.Type] = [Int.self, Int32.self, Int64.self, Int16.self, Int8.self, UInt8.self, UInt16.self, UInt32.self, UInt64.self, UInt.self, Double.self, Float.self, Decimal.self]
        guard kinds.contains(where: { $0 == t }) else { return nil }
        if t == Decimal.self, let s = v as? String {
            guard let d = Decimal(string: s.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces), locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("Input string was not in a correct format.") }
            return d
        }
        if t == Double.self { return try double(v) }
        if t == Float.self { return Float(try double(v)) }
        if t == Decimal.self { return try CS.exactNumber(v) }
        let i = try int(v)
        func fit<I: FixedWidthInteger>(_: I.Type) throws -> I {
            guard let x = I(exactly: i) else { throw OverflowException("Value was either too large or too small for " + String(describing: I.self) + ".") }
            return x
        }
        switch t {
        case is Int32.Type: return try fit(Int32.self)
        case is Int64.Type: return try fit(Int64.self)
        case is Int16.Type: return try fit(Int16.self)
        case is Int8.Type: return try fit(Int8.self)
        case is UInt8.Type: return try fit(UInt8.self)
        case is UInt16.Type: return try fit(UInt16.self)
        case is UInt32.Type: return try fit(UInt32.self)
        case is UInt64.Type: return try fit(UInt64.self)
        case is UInt.Type: return try fit(UInt.self)
        default: return i
        }
    }

    /// The value a type has when nothing is given: 0, false, "" or an empty date.
    static func zero(_ t: Any.Type) -> Any? {
        switch t {
        case is Int.Type: return 0
        case is Int32.Type: return Int32(0)
        case is Int64.Type: return Int64(0)
        case is UInt8.Type: return UInt8(0)
        case is UInt32.Type: return UInt32(0)
        case is Double.Type: return 0.0
        case is Float.Type: return Float(0)
        case is Decimal.Type: return Decimal(0)
        case is Bool.Type: return false
        case is Date.Type: return Date.distantPast
        case is TimeSpan.Type: return TimeSpan(0)
        default: return nil
        }
    }

    /// Mirror labels without what Swift adds for lazy and wrapped properties.
    private static func label(_ l: String) -> String {
        var s = l
        if s.hasPrefix("$__lazy_storage_$_") { s = String(s.dropFirst(18)) }
        if s.hasPrefix("_") { s = String(s.dropFirst()) }
        return s
    }
    private static func unwrap(_ v: Any) -> Any? {
        let m = Mirror(reflecting: v)
        if m.displayStyle == .optional { return m.children.first.map { $0.value } }
        return v
    }

    /// A property by name (in lower case): nil when there is none.
    static func get(_ o: Any, _ n: String) -> Any?? {
        if let d = o as? CSDynamic, let v = d.csGet(n) { return v }
        switch o {
        case let s as String:
            if n == "length" || n == "count" { return .some(CS.length(s)) }
        case let f as FileSystemInfo:
            switch n {
            case "name": return .some(f.name)
            case "fullname", "pspath": return .some(f.fullName)
            case "extension": return .some(f.suffix)
            case "exists": return .some(f.exists)
            case "lastwritetime": return .some(f.lastWriteTime)
            case "creationtime": return .some(f.creationTime)
            case "length": if let file = f as? FileInfo { return .some(try? file.length()) }
            case "directoryname": if let file = f as? FileInfo { return .some(file.directoryName) }
            case "psiscontainer": return .some(f is DirectoryInfo)
            default: break
            }
        case let p as CGPoint:
            if n == "x" { return .some(Double(p.x)) }
            if n == "y" { return .some(Double(p.y)) }
        case let d as Date:
            let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday], from: d)
            switch n {
            case "year": return .some(c.year ?? 0)
            case "month": return .some(c.month ?? 0)
            case "day": return .some(c.day ?? 0)
            case "hour": return .some(c.hour ?? 0)
            case "minute": return .some(c.minute ?? 0)
            case "second": return .some(c.second ?? 0)
            case "millisecond": return .some((c.nanosecond ?? 0) / 1_000_000)
            case "dayofweek": return .some(Calendar(identifier: .gregorian).weekdaySymbols[(c.weekday ?? 1) - 1])
            case "dayofyear": return .some(Calendar.current.ordinality(of: .day, in: .year, for: d) ?? 0)
            case "date": return .some(Calendar.current.startOfDay(for: d))
            case "timeofday": return .some(TimeSpan(d.timeIntervalSince(Calendar.current.startOfDay(for: d))))
            case "ticks": return .some(Int((d.timeIntervalSince1970 + 62_135_596_800) * 10_000_000))
            default: break
            }
        case let t as TimeSpan:
            let all = t.totalSeconds
            switch n {
            case "totaldays": return .some(all / 86400)
            case "totalhours": return .some(all / 3600)
            case "totalminutes": return .some(all / 60)
            case "totalseconds": return .some(all)
            case "totalmilliseconds": return .some(all * 1000)
            case "days": return .some(Int(all / 86400))
            case "hours": return .some(Int(all / 3600) % 24)
            case "minutes": return .some(Int(all / 60) % 60)
            case "seconds": return .some(Int(all) % 60)
            case "milliseconds": return .some(Int(all * 1000) % 1000)
            case "ticks": return .some(Int(all * 10_000_000))
            default: break
            }
        case let e as Exception:
            switch n {
            case "message": return .some(e.message)
            case "innerexception": return .some(e.innerException)
            case "stacktrace": return .some("")
            default: break
            }
        case let e as DictionaryEntry:
            switch n {
            case "key", "name": return .some(e.key)
            case "value": return .some(e.value)
            default: break
            }
        case let t as CSWaitable:
            switch n {
            case "result": return .some(try? t.csResult())
            case "iscompleted": return .some((try? t.csWait(0)) ?? true)
            default: break
            }
        case let u as URL:
            switch n {
            case "absoluteuri", "originalstring": return .some(u.absoluteString)
            case "host": return .some(u.host ?? "")
            case "scheme": return .some(u.scheme ?? "")
            case "port": return .some(u.port ?? (u.scheme == "https" ? 443 : 80))
            case "absolutepath", "localpath": return .some(u.path)
            case "query": return .some(u.query.map { "?" + $0 } ?? "")
            default: break
            }
        case let m as CSMap:
            switch n {
            case "count": return .some(m.csCount)
            case "keys": return .some(m.csKeys)
            case "values": return .some(m.csValues.map { $0 as Any })
            default: break
            }
        case let c as CSCollection:
            if n == "count" || n == "length" { return .some(c.csCount) }
        default: break
        }
        var mirror: Mirror? = Mirror(reflecting: o)
        while let m = mirror {
            for child in m.children { if let l = child.label, label(l).lowercased() == n { return .some(unwrap(child.value)) } }
            mirror = m.superclassMirror
        }
        return nil
    }

    /// Changes a property by name (in lower case): false when there is none that can be changed.
    static func set(_ o: Any, _ n: String, _ value: Any?) throws -> Bool {
        if let d = o as? CSDynamic { return try d.csSet(n, value) }
        return false
    }

    /// The names of the properties worth showing.
    static func names(_ o: Any) -> [String] {
        if let d = o as? CSDynamic, !d.csNames.isEmpty { return d.csNames }
        var all = [String]()
        var mirror: Mirror? = Mirror(reflecting: o)
        var chain = [Mirror]()
        while let m = mirror { chain.insert(m, at: 0); mirror = m.superclassMirror }
        for m in chain { for child in m.children { if let l = child.label { let s = label(l); let up = s.prefix(1).uppercased() + s.dropFirst(); if !all.contains(up) { all.append(up) } } } }
        return all
    }

    /// Calls a method by name (in lower case): nil when there is none.
    static func call(_ o: Any, _ n: String, _ a: [Any?]) throws -> Any?? {
        if let d = o as? CSDynamic, let r = try d.csCall(n, a) { return r }
        let s0 = a.count > 0 ? CS.str(a[0]) : "", c = a.count
        switch o {
        case let s as String:
            switch (n, c) {
            case ("tostring", _), ("clone", 0), ("normalize", _): return .some(s)
            case ("toupper", _), ("toupperinvariant", _): return .some(s.uppercased())
            case ("tolower", _), ("tolowerinvariant", _): return .some(s.lowercased())
            case ("trim", 0): return .some(s.trimmingCharacters(in: .whitespacesAndNewlines))
            case ("trimstart", 0): return .some(CS.trim(s, nil, end: false))
            case ("trimend", 0): return .some(CS.trim(s, nil, start: false))
            case ("trim", _), ("trimstart", _), ("trimend", _):
                let chars = a.flatMap { x -> [Unicode.Scalar] in (x as? [Unicode.Scalar]) ?? Array(CS.str(x).unicodeScalars) }
                return .some(CS.trim(s, chars, start: n != "trimend", end: n != "trimstart"))
            case ("substring", 1): return .some(CS.substring(s, try int(a[0])))
            case ("substring", 2): return .some(CS.substring(s, try int(a[0]), try int(a[1])))
            case ("startswith", _): return .some(CS.startsWith(s, s0, c > 1 && CS.str(a[1]).lowercased().contains("ignorecase") ? .ordinalIgnoreCase : .ordinal))
            case ("endswith", _): return .some(CS.endsWith(s, s0, c > 1 && CS.str(a[1]).lowercased().contains("ignorecase") ? .ordinalIgnoreCase : .ordinal))
            case ("contains", 1): return .some(CS.contains(s, s0))
            case ("indexof", 1): return .some(CS.indexOf(s, s0))
            case ("indexof", 2): return .some(CS.indexOf(s, s0, from: try int(a[1])))
            case ("lastindexof", 1): return .some(CS.lastIndexOf(s, s0))
            case ("replace", 2): return .some(s.replacingOccurrences(of: s0, with: CS.str(a[1])))
            case ("padleft", _), ("padright", _):
                let w = try int(a[0]), fill = c > 1 ? CS.str(a[1]) : " ", extra = String(repeating: fill, count: Swift.max(0, w - CS.length(s)))
                return .some(n == "padleft" ? extra + s : s + extra)
            case ("split", _):
                if c == 0 { return .some(CS.split(s, [" "])) }
                let chars = a[0] as? [Unicode.Scalar] ?? Array(s0.unicodeScalars)
                return .some(CS.split(s, chars))
            case ("tochararray", 0): return .some(Array(s.unicodeScalars))
            case ("insert", 2): return .some(CS.substring(s, 0, try int(a[0])) + CS.str(a[1]) + CS.substring(s, try int(a[0])))
            case ("remove", 1): return .some(CS.substring(s, 0, try int(a[0])))
            case ("remove", 2): let i = try int(a[0]); return .some(CS.substring(s, 0, i) + CS.substring(s, i + (try int(a[1]))))
            case ("equals", 1): return .some(s == s0)
            case ("compareto", 1): return .some(CS.compare(s, s0, .ordinal))
            case ("gethashcode", 0): return .some(s.hashValue)
            default: break
            }
        case let d as Date:
            switch (n, c) {
            case ("tostring", 0): return .some(CS.str(d))
            case ("tostring", _): return .some(CS.format(d, s0))
            case ("adddays", 1): return .some(d.addingTimeInterval(try double(a[0]) * 86400))
            case ("addhours", 1): return .some(d.addingTimeInterval(try double(a[0]) * 3600))
            case ("addminutes", 1): return .some(d.addingTimeInterval(try double(a[0]) * 60))
            case ("addseconds", 1): return .some(d.addingTimeInterval(try double(a[0])))
            case ("addmilliseconds", 1): return .some(d.addingTimeInterval(try double(a[0]) / 1000))
            case ("addmonths", 1): return .some(Calendar.current.date(byAdding: .month, value: try int(a[0]), to: d) ?? d)
            case ("addyears", 1): return .some(Calendar.current.date(byAdding: .year, value: try int(a[0]), to: d) ?? d)
            case ("add", 1): return .some(d.addingTimeInterval((a[0] as? TimeSpan)?.totalSeconds ?? 0))
            case ("subtract", 1):
                if let o = a[0] as? Date { return .some(TimeSpan(d.timeIntervalSince(o))) }
                return .some(d.addingTimeInterval(-((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            case ("tolocaltime", 0), ("touniversaltime", 0): return .some(d)
            default: break
            }
        case let t as TimeSpan:
            switch (n, c) {
            case ("tostring", 0): return .some(t.description)
            case ("tostring", _): return .some(CS.format(t, s0))
            case ("add", 1): return .some(TimeSpan(t.totalSeconds + ((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            case ("subtract", 1): return .some(TimeSpan(t.totalSeconds - ((a[0] as? TimeSpan)?.totalSeconds ?? 0)))
            default: break
            }
        case let l as ArrayList:
            switch (n, c) {
            case ("add", 1): return .some(l.addItem(a[0]))
            case ("addrange", 1): l.addRange(items(a[0])); return .some(nil)
            case ("remove", 1): l.remove(a[0]); return .some(nil)
            case ("removeat", 1): try l.removeItem(try int(a[0])); return .some(nil)
            case ("insert", 2): try l.insertItem(try int(a[0]), a[1]); return .some(nil)
            case ("clear", 0): l.clearItems(); return .some(nil)
            case ("contains", 1): return .some(l.place(a[0]) >= 0)
            case ("indexof", 1): return .some(l.place(a[0]))
            case ("toarray", _): return .some(l.items.map { $0 as Any })
            case ("reverse", 0): l.reverse(); return .some(nil)
            case ("sort", 0): try l.sort(); return .some(nil)
            default: break
            }
        case let t as CSWaitable:
            switch (n, c) {
            case ("wait", 0): try t.csWait(nil); return .some(true)
            case ("wait", 1): return .some(try t.csWait(try int(a[0])))
            case ("getawaiter", 0): return .some(t)
            case ("getresult", 0), ("result", 0): return .some(try t.csResult())
            default: break
            }
        case let m as CSMap:
            switch (n, c) {
            case ("add", 2): try m.addNew(a[0], a[1]); return .some(nil)
            case ("remove", 1): try m.drop(a[0]); return .some(nil)
            case ("clear", 0): try m.dropAll(); return .some(nil)
            case ("containskey", 1), ("contains", 1): return .some(m.has(a[0]))
            case ("containsvalue", 1): return .some(m.csValues.contains { CS.same($0, a[0]) })
            case ("clone", 0): return .some((m as? Hashtable)?.copy() ?? m)
            case ("getenumerator", 0): return .some(m.csItems)
            default: break
            }
        case let list as CSItems:
            let items = list.csItems
            switch (n, c) {
            case ("contains", 1): return .some(items.contains { CS.same($0, a[0]) })
            case ("indexof", 1): return .some(items.firstIndex { CS.same($0, a[0]) } ?? -1)
            case ("getvalue", 1): let i = try int(a[0]); return .some(items.indices.contains(i) ? items[i] : nil)
            case ("tostring", 0): return .some(String(reflecting: type(of: o)))
            case ("getenumerator", 0): return .some(items)
            case ("add", _), ("remove", _), ("clear", _), ("insert", _), ("removeat", _):
                throw NotSupportedException("Collection was of a fixed size. Use an ArrayList or a List to add and remove items.")
            default: break
            }
        default: break
        }
        switch (n, c) {
        case ("tostring", 0): return .some(CS.str(o))
        case ("tostring", _): return .some(CS.formatted(o, s0))
        case ("equals", 1): return .some(CS.same(o, a[0]))
        case ("gethashcode", 0): return .some((o as? AnyHashable)?.hashValue ?? 0)
        case ("gettype", 0): return .some(type(of: o))
        case ("compareto", 1): return .some(try CS.orderOf(o, a[0]))
        case ("dispose", 0), ("close", 0): return .some(nil)
        default: return nil
        }
    }

    /// Calls a static method by name (in lower case), of Math, String, the number types or a type of the app.
    static func callStatic(_ t: Any.Type, _ n: String, _ a: [Any?]) throws -> Any?? {
        if let s = t as? CSStatic.Type, let r = try s.csCallStatic(n, a) { return r }
        let c = a.count
        switch t {
        case is CSMath.Type:
            func d(_ i: Int) throws -> Double { return try double(a[i]) }
            let whole = a.allSatisfy { x in x is Int || x is Int32 || x is Int64 }
            switch (n, c) {
            case ("max", 2): return .some(whole ? Swift.max(try int(a[0]), try int(a[1])) as Any : Swift.max(try d(0), try d(1)) as Any)
            case ("min", 2): return .some(whole ? Swift.min(try int(a[0]), try int(a[1])) as Any : Swift.min(try d(0), try d(1)) as Any)
            case ("abs", 1): return .some(whole ? abs(try int(a[0])) as Any : abs(try d(0)) as Any)
            case ("sign", 1): let v = try d(0); return .some(v > 0 ? 1 : v < 0 ? -1 : 0)
            case ("round", 1): return .some((try d(0)).rounded(.toNearestOrEven))
            case ("round", 2): let p = pow(10, try d(1)); return .some(((try d(0)) * p).rounded(.toNearestOrEven) / p)
            case ("floor", 1): return .some((try d(0)).rounded(.down))
            case ("ceiling", 1): return .some((try d(0)).rounded(.up))
            case ("truncate", 1): return .some((try d(0)).rounded(.towardZero))
            case ("pow", 2): return .some(pow(try d(0), try d(1)))
            case ("sqrt", 1): return .some((try d(0)).squareRoot())
            case ("log", 1): return .some(log(try d(0)))
            case ("log10", 1): return .some(log10(try d(0)))
            case ("exp", 1): return .some(exp(try d(0)))
            case ("sin", 1): return .some(sin(try d(0)))
            case ("cos", 1): return .some(cos(try d(0)))
            case ("tan", 1): return .some(tan(try d(0)))
            case ("atan2", 2): return .some(atan2(try d(0), try d(1)))
            case ("clamp", 3): return .some(Swift.min(Swift.max(try d(0), try d(1)), try d(2)))
            default: break
            }
        case is String.Type:
            switch (n, c) {
            case ("join", _): return .some((c == 2 ? items(a[1]) : Array(a.dropFirst())).map { CS.str($0) }.joined(separator: CS.str(a.first ?? "")))
            case ("concat", _): return .some(a.map { CS.str($0) }.joined())
            case ("isnullorempty", 1): return .some(CS.str(a[0]).isEmpty)
            case ("isnullorwhitespace", 1): return .some(CS.str(a[0]).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            case ("equals", 2): return .some(CS.str(a[0]) == CS.str(a[1]))
            case ("compare", 2): return .some(CS.compare(CS.str(a[0]), CS.str(a[1]), .ordinal))
            default: break
            }
        default:
            if n == "parse" && c >= 1, let v = try number(CS.str(a[0]), t) { return .some(v) }
        }
        return nil
    }

    /// Makes an object of a type that is only known while the app runs.
    static func make(_ t: Any.Type, _ a: [Any?]) throws -> Any? {
        if let m = t as? CSMakeable.Type, let r = try m.csMake(a) { return r }
        if a.isEmpty, let z = zero(t) { return z }
        switch t {
        case is String.Type: return a.isEmpty ? "" : CS.str(a[0])
        case is Hashtable.Type: return Hashtable(ignoreCase: true)
        case is ArrayList.Type: return ArrayList()
        case is Date.Type where a.count >= 3:
            return CSReflect.date(try int(a[0]), try int(a[1]), try int(a[2]), a.count > 3 ? try int(a[3]) : 0, a.count > 4 ? try int(a[4]) : 0, a.count > 5 ? try int(a[5]) : 0)
        case is TimeSpan.Type where a.count == 3: return TimeSpan(Double(try int(a[0]) * 3600 + int(a[1]) * 60 + int(a[2])))
        case is TimeSpan.Type where a.count == 4: return TimeSpan(Double(try int(a[0]) * 86400 + int(a[1]) * 3600 + int(a[2]) * 60 + int(a[3])))
        case is URL.Type where a.count == 1: return try CS.url(CS.str(a[0]))
        default: break
        }
        if let s = t as? CSStatic.Type, let r = try s.csCallStatic("new", a) { return r }
        throw CSOtherException("The app cannot make a " + String(describing: t) + " from " + String(a.count) + " values here. Use the type in the code instead of New-Object with a type name.")
    }
    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ mi: Int, _ s: Int) -> Date {
        return Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: mi, second: s)) ?? Date()
    }

    /// A value for a parameter of a method of the app that is called by name.
    static func cast<T>(_ v: Any?) throws -> T {
        if let x = v as? T { return x }
        if let x = CS.plain(v) as? T { return x }
        if let x = try? number(CS.plain(v) ?? 0, T.self) as? T { return x }
        if T.self == String.self, let x = CS.str(v) as? T { return x }
        if CS.plain(v) == nil, let none = Optional<Any>.none as? T { return none }
        throw InvalidCastException("Cannot convert \"" + CS.str(v) + "\" to " + String(describing: T.self) + ".")
    }
}

class XmlElement: XmlNode {
    private var list = [XmlAttribute]()
    override var attributes: [XmlAttribute]? { return list }
    func attribute(_ name: String) -> String { return list.first { $0.name == name }?.value ?? "" }
    func hasAttribute(_ name: String) -> Bool { return list.contains { $0.name == name } }
    func setAttribute(_ name: String, _ value: String) { if let a = list.first(where: { $0.name == name }) { a.value = value } else { list.append(XmlAttribute(name, value)) } }
    func removeAttribute(_ name: String) { list.removeAll { $0.name == name } }
    override var outerXml: String {
        let start = "<" + name + list.map { " " + $0.outerXml }.joined()
        return childNodes.isEmpty ? start + " />" : start + ">" + innerXml + "</" + name + ">"
    }
}

/// IEnumerator: goes through items by hand.
class CSIterator {
    private let items: [Any?]
    private var at = -1
    init(_ from: CSItems) { items = from.csItems }
    func moveNext() -> Bool { at = Swift.min(at + 1, items.count); return at < items.count }
    var current: Any? { return items.indices.contains(at) ? items[at] : nil }
    func reset() { at = -1 }
}

class FileSystemInfo: CustomStringConvertible {
    fileprivate(set) var fullName: String
    private let given: String
    init(_ path: String) { given = path; fullName = URL(fileURLWithPath: path).standardizedFileURL.path }
    var name: String { return (fullName as NSString).lastPathComponent }
    var suffix: String { return CS.fileExtension(fullName) }
    var exists: Bool { return CS.fileExists(fullName) }
    var description: String { return given }
    private func date(_ key: FileAttributeKey) -> Date { return (try? FileManager.default.attributesOfItem(atPath: fullName))?[key] as? Date ?? Date(timeIntervalSince1970: -11644473600) }
    var lastWriteTime: Date { return date(.modificationDate) }
    var creationTime: Date { return date(.creationDate) }
    func attributes() throws -> FileAttributes { return try CS.fileAttributes(fullName) }
    func setAttributes(_ new: FileAttributes) throws { try CS.setFileAttributes(fullName, new) }
    func delete() throws { try CS.deleteFile(fullName) }
}

/// Values that can be written with a format, as IFormattable in C#.
protocol CSFormattable { }
extension Int: CSFormattable { }
extension Int64: CSFormattable { }
extension Int32: CSFormattable { }
extension UInt8: CSFormattable { }
extension UInt32: CSFormattable { }
extension UInt64: CSFormattable { }
extension Double: CSFormattable { }
extension Float: CSFormattable { }
extension Decimal: CSFormattable { }
extension Date: CSFormattable { }
extension TimeSpan: CSFormattable { }

class XmlText: XmlNode { override var outerXml: String { return escaped(value ?? "") } }

class XmlCDataSection: XmlNode { override var outerXml: String { return "<![CDATA[" + (value ?? "") + "]]>" } }

class NullReferenceException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Object reference not set to an instance of an object." }
}

class CSGroups {
    private let result: NSTextCheckingResult?, text: String
    let count: Int
    private let aliases: [String: [String]]
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) { (self.result, self.text, self.count, self.aliases) = (result, text, result == nil ? 1 : count + 1, aliases) }
    private let none = NSRange(location: NSNotFound, length: 0)
    subscript(_ i: Int) -> CSCapture { return CSCapture(i >= 0 && i < count ? result?.range(at: i) ?? none : none, text) }
    subscript(_ name: String) -> CSCapture { if let i = Int(name) { return self[i] };
        // Of groups with the same name, the one that matched, as in C#.
        for n in aliases[name] ?? [name] { if let r = result?.range(withName: n), r.location != NSNotFound { return CSCapture(r, text) } }
        return CSCapture(none, text)
    }
}

class OrderedDictionary: Hashtable {
    func at(_ i: Int) -> Any? { return csValues[i] }
    func setAt(_ i: Int, _ value: Any?) { put(csKeys[i], value) }
    func insert(_ i: Int, _ key: Any?, _ value: Any?) throws { try addNew(key, value); order.insert(order.removeLast(), at: i) }
    func removeAt(_ i: Int) { drop(csKeys[i]) }
}

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

class StringBuilder: CustomStringConvertible {
    var text: String
    init(_ text: String = "") { self.text = text }
    @discardableResult func append(_ s: String) -> StringBuilder { text += s; return self }
    @discardableResult func insert(_ at: Int, _ s: String) -> StringBuilder { text = CS.insert(text, at, s); return self }
    @discardableResult func remove(_ from: Int, _ count: Int) -> StringBuilder { text = CS.remove(text, from, count); return self }
    @discardableResult func replace(_ old: String, _ new: String) -> StringBuilder { text = text.replacingOccurrences(of: old, with: new); return self }
    @discardableResult func clear() -> StringBuilder { text = ""; return self }
    var length: Int {
        get { return CS.length(text) }
        set { text = newValue <= length ? CS.slice(text, 0, newValue) : CS.padRight(text, newValue, "\0") }
    }
    var description: String { return text }
}

/// The empty value of a database.
final class DBNull: CustomStringConvertible {
    static let value = DBNull()
    var description: String { return "" }
}

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
}

struct CSVersion: Hashable, Comparable, CustomStringConvertible {
    let major: Int, minor: Int, build: Int, revision: Int
    init(_ major: Int, _ minor: Int, _ build: Int = -1, _ revision: Int = -1) { (self.major, self.minor, self.build, self.revision) = (major, minor, build, revision) }
    init(_ text: String) throws {
        let parts = text.components(separatedBy: ".").map { Int($0.trimmingCharacters(in: .whitespaces)) ?? -1 }
        if parts.count < 2 || parts.count > 4 { throw ArgumentException("Version string portion was too short or too long.") }
        if parts.contains(where: { $0 < 0 }) { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        self.init(parts[0], parts[1], parts.count > 2 ? parts[2] : -1, parts.count > 3 ? parts[3] : -1)
    }
    private var all: [Int] { return [major, minor, build, revision] }
    static func < (a: CSVersion, b: CSVersion) -> Bool { return a.all.lexicographicallyPrecedes(b.all) }
    var description: String { return all.filter { $0 >= 0 }.map { String($0) }.joined(separator: ".") }
}

// ---- text, numbers and dates ----

/// Lets code make an array of a type it only knows while the app runs.
protocol CSArrayType {
    static var csElement: Any.Type { get }
    static func csMake(_ items: [Any?]) throws -> Any
}
extension Array: CSArrayType {
    static var csElement: Any.Type { return Element.self }
    static func csMake(_ items: [Any?]) throws -> Any {
        return try items.map { v -> Element in
            if let e = v as? Element { return e }
            if let e = Optional<Any>.none as? Element, CS.plain(v) == nil { return e }
            throw InvalidCastException("Cannot put \"" + CS.str(v) + "\" into a list of " + String(describing: Element.self) + ".")
        }
    }
}

/// The registry of Windows, kept in the settings of this app (UserDefaults). It starts empty: the keys of Windows itself are not there.
final class RegistryKey: CSDynamic, CustomStringConvertible {
    static let currentUser = RegistryKey("HKEY_CURRENT_USER")
    static let localMachine = RegistryKey("HKEY_LOCAL_MACHINE")
    static let classesRoot = RegistryKey("HKEY_CLASSES_ROOT")
    static let users = RegistryKey("HKEY_USERS")
    static let currentConfig = RegistryKey("HKEY_CURRENT_CONFIG")
    private static let roots = ["hkey_current_user", "hkey_local_machine", "hkey_classes_root", "hkey_users", "hkey_current_config"]
    private static let lock = NSLock()
    private static let place = "CSRegistry"

    let name: String
    private let writable: Bool
    init(_ name: String, writable: Bool = true) { self.name = name; self.writable = writable }
    var description: String { return name }

    /// Every key: its path in lower case -> "": its name as written, "v:name": [value, kind, name as written].
    private static var store: [String: [String: Any]] {
        get { return UserDefaults.standard.dictionary(forKey: place) as? [String: [String: Any]] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: place) }
    }
    private var key: String { return name.lowercased() }
    private func child(_ sub: String) -> String { let s = sub.trimmingCharacters(in: CharacterSet(charactersIn: "\\/")).replacingOccurrences(of: "/", with: "\\"); return s == "" ? name : name + "\\" + s }
    private static func exists(_ path: String) -> Bool { let k = path.lowercased(); return roots.contains(k) || store[k] != nil }
    private func node() -> [String: Any] { return RegistryKey.store[key] ?? ["": name] }
    private func save(_ n: [String: Any]) throws {
        if !writable { throw UnauthorizedAccessException("Cannot write to the registry key " + name + ".") }
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store; all[key] = n; RegistryKey.store = all
    }

    func openSubKey(_ sub: String, _ write: Bool = false) -> RegistryKey? {
        let path = child(sub)
        return RegistryKey.exists(path) ? RegistryKey(path, writable: write) : nil
    }
    func createSubKey(_ sub: String, _ write: Bool = true) -> RegistryKey {
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store, path = name
        for part in sub.split(whereSeparator: { $0 == "\\" || $0 == "/" }) {
            path += "\\" + part
            if all[path.lowercased()] == nil && !RegistryKey.roots.contains(path.lowercased()) { all[path.lowercased()] = ["": path] }
        }
        RegistryKey.store = all
        return RegistryKey(path, writable: true)
    }
    func getSubKeyNames() -> [String] {
        let start = key + "\\"
        return RegistryKey.store.compactMap { k, v -> String? in
            guard k.hasPrefix(start), !k.dropFirst(start.count).contains("\\") else { return nil }
            return (v[""] as? String).map { String($0.split(separator: "\\").last ?? "") }
        }.sorted { $0.lowercased() < $1.lowercased() }
    }
    func getValueNames() -> [String] { return node().compactMap { k, v in k.hasPrefix("v:") ? (v as? [Any])?[2] as? String : nil }.sorted { $0.lowercased() < $1.lowercased() } }
    func getValue(_ n: String?, _ otherwise: Any? = nil) -> Any? {
        guard let entry = node()["v:" + (n ?? "").lowercased()] as? [Any] else { return otherwise }
        if let d = entry[0] as? Data { return [UInt8](d) }
        return entry[0]
    }
    func getValueKind(_ n: String?) throws -> RegistryValueKind {
        guard let entry = node()["v:" + (n ?? "").lowercased()] as? [Any] else { throw IOException("The value " + (n ?? "") + " does not exist.") }
        return RegistryValueKind(rawValue: entry[1] as? Int ?? 0) ?? .unknown
    }
    func setValue(_ n: String?, _ value: Any?, _ kind: RegistryValueKind = .unknown) throws {
        var v: Any = CS.str(value), k = kind
        switch CS.plain(value) {
        case let x as Int: v = x; if k == .unknown { k = .dWord }
        case let x as Int64: v = Int(x); if k == .unknown { k = .qWord }
        case let x as [UInt8]: v = Data(x); if k == .unknown { k = .binary }
        case let x as [String]: v = x; if k == .unknown { k = .multiString }
        case let x as [Any]: v = x.map { CS.str($0) }; if k == .unknown { k = .multiString }
        default: if k == .unknown { k = .string }
        }
        var n2 = node(); n2["v:" + (n ?? "").lowercased()] = [v, k.rawValue, n ?? ""]; try save(n2)
    }
    func deleteValue(_ n: String, _ mustExist: Bool = true) throws {
        var n2 = node()
        if n2.removeValue(forKey: "v:" + n.lowercased()) == nil { if mustExist { throw ArgumentException("The value " + n + " does not exist.") }; return }
        try save(n2)
    }
    func deleteSubKey(_ sub: String, _ mustExist: Bool = true) throws {
        guard let k = openSubKey(sub, true) else { if mustExist { throw ArgumentException("The key " + sub + " does not exist.") }; return }
        if k.subKeyCount > 0 { throw InvalidOperationException("The key " + k.name + " has subkeys. Use DeleteSubKeyTree.") }
        try deleteSubKeyTree(sub, mustExist)
    }
    func deleteSubKeyTree(_ sub: String, _ mustExist: Bool = true) throws {
        if !writable { throw UnauthorizedAccessException("Cannot write to the registry key " + name + ".") }
        let path = child(sub).lowercased()
        RegistryKey.lock.lock(); defer { RegistryKey.lock.unlock() }
        var all = RegistryKey.store
        if all[path] == nil { if mustExist { throw ArgumentException("The key " + sub + " does not exist.") }; return }
        for k in all.keys where k == path || k.hasPrefix(path + "\\") { all.removeValue(forKey: k) }
        RegistryKey.store = all
    }
    var subKeyCount: Int { return getSubKeyNames().count }
    var valueCount: Int { return getValueNames().count }
    func close() { }
    func flush() { }

    func csGet(_ n: String) -> Any?? {
        switch n {
        case "name": return .some(name)
        case "subkeycount": return .some(subKeyCount)
        case "valuecount": return .some(valueCount)
        default: return nil
        }
    }
    func csCall(_ n: String, _ args: [Any?]) throws -> Any?? {
        let a = args.map { CS.str($0) }
        switch (n, args.count) {
        case ("getsubkeynames", 0): return .some(getSubKeyNames())
        case ("getvaluenames", 0): return .some(getValueNames())
        case ("getvalue", 1): return .some(getValue(a[0]))
        case ("getvalue", 2): return .some(getValue(a[0], args[1]))
        case ("setvalue", 2): try setValue(a[0], args[1]); return .some(nil)
        case ("opensubkey", _): return .some(openSubKey(a[0], args.count > 1 && args[1] as? Bool == true))
        case ("createsubkey", _): return .some(createSubKey(a[0]))
        case ("deletevalue", _): try deleteValue(a[0], false); return .some(nil)
        case ("deletesubkeytree", _): try deleteSubKeyTree(a[0], false); return .some(nil)
        case ("close", 0), ("dispose", 0): return .some(nil)
        default: return nil
        }
    }
    var csNames: [String] { return ["Name", "SubKeyCount", "ValueCount"] }
}

// ---- other programs ----

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}

class FileInfo: FileSystemInfo {
    func length() throws -> Int {
        guard exists, let size = (try? FileManager.default.attributesOfItem(atPath: fullName))?[.size] as? Int else { throw FileNotFoundException("Could not find file '" + fullName + "'.") }
        return size
    }
    var directoryName: String { return (fullName as NSString).deletingLastPathComponent }
    var directory: DirectoryInfo { return DirectoryInfo(directoryName) }
    func isReadOnly() throws -> Bool { return try attributes().contains(.readOnly) }
    func setReadOnly(_ on: Bool) throws { try setAttributes(on ? .readOnly : .normal) }
    func copy(to path: String, overwrite: Bool = false) throws -> FileInfo { try CS.copyFile(fullName, path, overwrite: overwrite); return FileInfo(path) }
    func move(to path: String) throws { try CS.moveFile(fullName, path); fullName = URL(fileURLWithPath: path).standardizedFileURL.path }
}

class FileStream: CSStream {
    let name: String
    private let file: FileHandle
    private let writable: Bool
    init(_ path: String, _ mode: FileMode) throws {
        name = path
        let exists = CS.fileExists(path)
        if exists && mode == .createNew { throw IOException("The file '" + path + "' already exists.") }
        if !exists && (mode == .open || mode == .truncate) { throw FileNotFoundException("Could not find file '" + path + "'.") }
        if !exists || mode == .create || mode == .truncate { try CS.writeBytes(path, []) }
        if let f = FileHandle(forUpdatingAtPath: path) { file = f; writable = true }
        else if mode == .open, let f = FileHandle(forReadingAtPath: path) { file = f; writable = false }
        else { throw UnauthorizedAccessException("Access to the path '" + path + "' is denied.") }
        super.init()
        if mode == .append { position = length }
    }
    override var canWrite: Bool { return writable }
    override var position: Int {
        get { return Int((try? file.offset()) ?? 0) }
        set { try? file.seek(toOffset: UInt64(newValue)) }
    }
    override var length: Int {
        let old = position
        let end = (try? file.seekToEnd()) ?? 0
        position = old
        return Int(end)
    }
    override func take(_ count: Int) throws -> [UInt8] {
        do { return [UInt8](try file.read(upToCount: count) ?? Data()) } catch { throw IOException(error.localizedDescription) }
    }
    override func put(_ bytes: [UInt8]) throws {
        if !writable { throw NotSupportedException("Stream does not support writing.") }
        do { try file.write(contentsOf: Data(bytes)) } catch { throw IOException(error.localizedDescription) }
    }
    override func setLength(_ count: Int) throws {
        let old = position
        do { try file.truncate(atOffset: UInt64(count)) } catch { throw IOException(error.localizedDescription) }
        position = Swift.min(old, count)
    }
    override func flush() { try? file.synchronize() }
    override func close() { try? file.close() }
}

enum FileMode { case createNew, create, open, openOrCreate, truncate, append }

class DirectoryInfo: FileSystemInfo {
    override var exists: Bool { return CS.folderExists(fullName) }
    var parent: DirectoryInfo? { return fullName == "/" ? nil : DirectoryInfo((fullName as NSString).deletingLastPathComponent) }
    func create() throws { try CS.createFolder(fullName) }
    func subfolder(_ name: String) throws -> DirectoryInfo { let d = DirectoryInfo(CS.path([fullName, name])); try d.create(); return d }
    override func delete() throws { try CS.deleteFolder(fullName, false) }
    func delete(all: Bool) throws { try CS.deleteFolder(fullName, all) }
    func files(_ pattern: String = "*", deep: Bool = false) throws -> [FileInfo] { return try CS.files(fullName, pattern, deep: deep).map { FileInfo($0) } }
    func folders() throws -> [DirectoryInfo] { return try CS.folders(fullName).map { DirectoryInfo($0) } }
    func everything() throws -> [FileSystemInfo] {
        var all: [FileSystemInfo] = try folders()
        all += try files() as [FileSystemInfo]
        return all.sorted { $0.name < $1.name }
    }
}

// ---- web requests that wait for the answer ----

struct FileAttributes: OptionSet, ExpressibleByIntegerLiteral {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    /// (attributes & FileAttributes.Hidden) != 0
    init(integerLiteral value: Int) { rawValue = value }
    static let readOnly = FileAttributes(rawValue: 1)
    static let hidden = FileAttributes(rawValue: 2)
    static let system = FileAttributes(rawValue: 4)
    static let directory = FileAttributes(rawValue: 16)
    static let archive = FileAttributes(rawValue: 32)
    static let normal = FileAttributes(rawValue: 128)
    static let reparsePoint = FileAttributes(rawValue: 1024)
}

struct DictionaryEntry {
    let key: Any, value: Any?
    init(_ key: Any, _ value: Any?) { self.key = key; self.value = CS.plain(value) }
}

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}

class UnauthorizedAccessException: Exception, @unchecked Sendable { }

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

enum RegistryValueKind: Int, CSEnum {
    case none = -1, unknown = 0, string = 1, expandString = 2, binary = 3, dWord = 4, multiString = 7, qWord = 11
    var description: String {
        switch self { case .none: return "None"; case .unknown: return "Unknown"; case .string: return "String"; case .expandString: return "ExpandString"; case .binary: return "Binary"; case .dWord: return "DWord"; case .multiString: return "MultiString"; case .qWord: return "QWord" }
    }
}

/// WMI, answered with facts about the phone. Win32_OperatingSystem, Win32_ComputerSystem, Win32_Processor and
/// Win32_LogicalDisk give one object each; other classes give none. A WHERE in the query is not used.
final class ManagementObjectSearcher {
    let scope: String, query: String
    init(_ query: String) { scope = "root\\cimv2"; self.query = query }
    init(_ scope: String, _ query: String) { self.scope = scope; self.query = query }
    func get() -> [ManagementObject] {
        let words = query.split(separator: " ").map(String.init)
        guard let from = words.firstIndex(where: { $0.lowercased() == "from" }), from + 1 < words.count else { return [] }
        let name = words[from + 1]
        let p = ProcessInfo.processInfo
        var all = [(String, Any?)]()
        switch name.lowercased() {
        case "win32_operatingsystem":
            let v = p.operatingSystemVersion
            all = [("Caption", "iOS " + String(v.majorVersion) + "." + String(v.minorVersion)), ("Version", String(v.majorVersion) + "." + String(v.minorVersion) + "." + String(v.patchVersion)),
                   ("BuildNumber", p.operatingSystemVersionString), ("Manufacturer", "Apple Inc."), ("OSArchitecture", "64-bit"), ("CSName", p.hostName),
                   ("TotalVisibleMemorySize", Int(p.physicalMemory / 1024)), ("FreePhysicalMemory", Int(p.physicalMemory / 1024) - CSProcess.memory() / 1024),
                   ("LastBootUpTime", Date(timeIntervalSinceNow: -p.systemUptime)), ("LocalDateTime", Date()), ("NumberOfProcesses", 1)]
        case "win32_computersystem":
            all = [("Name", p.hostName), ("Manufacturer", "Apple Inc."), ("Model", ManagementObjectSearcher.machine()), ("TotalPhysicalMemory", Int(p.physicalMemory)),
                   ("NumberOfProcessors", 1), ("NumberOfLogicalProcessors", p.activeProcessorCount), ("UserName", NSUserName())]
        case "win32_processor":
            all = [("Name", ManagementObjectSearcher.machine()), ("Manufacturer", "Apple Inc."), ("NumberOfCores", p.processorCount), ("NumberOfLogicalProcessors", p.activeProcessorCount),
                   ("Architecture", 12), ("LoadPercentage", 0)]
        case "win32_logicaldisk":
            let a = (try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())) ?? [:]
            all = [("DeviceID", "/"), ("Size", (a[.systemSize] as? NSNumber)?.intValue ?? 0), ("FreeSpace", (a[.systemFreeSize] as? NSNumber)?.intValue ?? 0), ("FileSystem", "APFS"), ("DriveType", 3)]
        default: return []
        }
        return [ManagementObject(name, all.map { PropertyData($0.0, $0.1) })]
    }
    func dispose() { }
    /// The model of the phone, such as iPhone15,2.
    static func machine() -> String {
        var u = utsname()
        uname(&u)
        return withUnsafeBytes(of: &u.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }
}

enum CimType { case none, sInt8, uInt8, sInt16, uInt16, sInt32, uInt32, sInt64, uInt64, real32, real64, boolean, string, dateTime, reference, char16, object }

enum ManagementDateTimeConverter {
    /// 20240305142233.000000+060
    static func toDateTime(_ text: String) throws -> Date {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMddHHmmss"
        guard text.count >= 14, let d = f.date(from: String(text.prefix(14))) else { throw ArgumentException("The value " + text + " is not a WMI date.") }
        return d
    }
    /// 00000001223344.000000:000 is 1 day, 22:33:44.
    static func toTimeSpan(_ text: String) throws -> TimeSpan {
        let digits = Array(text.prefix(14)).compactMap { Int(String($0)) }
        guard digits.count == 14 else { throw ArgumentException("The value " + text + " is not a WMI interval.") }
        let n = { (a: Int, b: Int) in digits[a..<b].reduce(0) { $0 * 10 + $1 } }
        return TimeSpan(Double(n(0, 8)) * 86400 + Double(n(8, 10)) * 3600 + Double(n(10, 12)) * 60 + Double(n(12, 14)))
    }
}

// ---- threads ----

/// ICollection: a collection that knows its size.
protocol CSCollection: CSItems { var csCount: Int { get } }
extension Array: CSCollection { var csCount: Int { return count } }
extension Set: CSCollection { var csCount: Int { return count } }
extension Dictionary: CSCollection { var csCount: Int { return count } }

class IndexOutOfRangeException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Index was outside the bounds of the array." }
}

class ArrayList: CSList {
    var items: [Any?]
    init(_ from: CSItems? = nil) { items = from?.csItems ?? [] }
    var csItems: [Any?] { return items }
    var csCount: Int { return items.count }
    func item(_ i: Int) -> Any? { return items[i] }
    func setItem(_ i: Int, _ value: Any?) { items[i] = CS.plain(value) }
    func addItem(_ value: Any?) -> Int { items.append(CS.plain(value)); return items.count - 1 }
    func insertItem(_ i: Int, _ value: Any?) { items.insert(CS.plain(value), at: i) }
    func removeItem(_ i: Int) { items.remove(at: i) }
    func clearItems() { items = [] }
    func addRange(_ more: CSItems) { items += more.csItems }
    func remove(_ value: Any?) { let i = place(value); if i >= 0 { items.remove(at: i) } }
    func reverse() { items.reverse() }
    func sort() throws { try items.sort { try CS.orderOf($0, $1) < 0 } }
}

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

/// What Windows reads from a program file; on the phone it comes from the app itself.
final class FileVersionInfo: CSDynamic {
    let fileName: String
    init(_ fileName: String) { self.fileName = fileName }
    static func getVersionInfo(_ fileName: String) -> FileVersionInfo { return FileVersionInfo(fileName) }
    private func info(_ key: String) -> String { return Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "" }
    var companyName: String { return "" }
    var fileDescription: String { return info("CFBundleDisplayName") == "" ? info("CFBundleName") : info("CFBundleDisplayName") }
    var productName: String { return info("CFBundleName") }
    var fileVersion: String { return info("CFBundleVersion") }
    var productVersion: String { return info("CFBundleShortVersionString") }
    func csGet(_ n: String) -> Any?? {
        switch n {
        case "filename": return .some(fileName)
        case "companyname": return .some(companyName)
        case "filedescription": return .some(fileDescription)
        case "productname": return .some(productName)
        case "fileversion": return .some(fileVersion)
        case "productversion": return .some(productVersion)
        default: return nil
        }
    }
    var csNames: [String] { return ["FileName", "FileVersion", "ProductVersion", "ProductName", "FileDescription"] }
}

enum SpecialFolder { case desktop, desktopDirectory, myDocuments, personal, applicationData, localApplicationData, commonApplicationData, myPictures, myMusic, myVideos, userProfile }

/// The few programs an iPhone app can still "run": they are done inside the app.
enum CSPrograms {
    /// Programs that work. Everything else fails with a clear message.
    static func knows(_ name: String) -> Bool {
        let n = ((name as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        return ["curl", "cmd", "where", "hostname", "whoami", "yt-dlp", "yt-dlp_x86", "ffmpeg"].contains(n) || isAddress(name) || CSDevTools.isBrowser(name)
    }
    static func isAddress(_ s: String) -> Bool { return s.range(of: "^(https?|mailto|tel|sms|maps|file):", options: [.regularExpression, .caseInsensitive]) != nil }

    /// Splits a Windows command line into its arguments.
    static func words(_ line: String) -> [String] {
        var all = [String](), cur = "", quoted = false, any = false
        for c in line {
            if c == "\"" { quoted.toggle(); any = true }
            else if c == " " && !quoted { if any || cur != "" { all.append(cur) }; cur = ""; any = false }
            else { cur.append(c) }
        }
        if any || cur != "" { all.append(cur) }
        return all
    }

    /// Runs a program and gives its output, its errors and its exit code.
    /// yt-dlp and ffmpeg run a long time, and write their progress line by line while they do.
    static func isLong(_ file: String) -> Bool {
        return ["yt-dlp", "yt-dlp_x86", "ffmpeg"].contains(((file.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased())
    }
    static func run(_ file: String, _ args: [String], _ input: String, onLine: ((String) -> Void)? = nil) throws -> (out: String, err: String, code: Int) {
        let r = try inside(file, args, input, onLine)
        if r.code != 0 { failed(file, args, r) }
        return r
    }
    /// A program that fails also writes why to programs.txt in Documents (File Sharing): a program that hides its errors still leaves them there.
    private static func failed(_ file: String, _ args: [String], _ r: (out: String, err: String, code: Int)) {
        guard let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let log = folder.appendingPathComponent("programs.txt")
        let text = "--- " + ISO8601DateFormatter().string(from: Date()) + "  " + file + " " + args.joined(separator: " ") + "\nexit code " + String(r.code) + "\n" + r.err + (r.err.hasSuffix("\n") || r.err.isEmpty ? "" : "\n") + String(r.out.suffix(2000)) + "\n"
        if !FileManager.default.fileExists(atPath: log.path) { FileManager.default.createFile(atPath: log.path, contents: nil) }
        if let h = try? FileHandle(forWritingTo: log) { h.seekToEndOfFile(); h.write(Data(text.utf8)); try? h.close() }
    }
    private static func inside(_ file: String, _ args: [String], _ input: String, _ onLine: ((String) -> Void)?) throws -> (out: String, err: String, code: Int) {
        let n = ((file as NSString).lastPathComponent as NSString).deletingPathExtension.lowercased()
        if isAddress(file) { open(file); return ("", "", 0) }
        switch n {
        case "curl": return try curl(args)
        // Downloads a stream and saves it as MP4, inside the app (see CSMediaDownload).
        case "yt-dlp", "yt-dlp_x86": return CSMediaDownload.ytDlp(args, onLine: onLine)
        case "ffmpeg": return CSMediaDownload.ffmpeg(args, onLine: onLine)
        case "hostname": return (ProcessInfo.processInfo.hostName + "\n", "", 0)
        case "whoami": return (NSUserName() + "\n", "", 0)
        case "where": return ("", "INFO: Could not find files for the given pattern(s).\n", 1)
        case "cmd":
            var a = args
            if let first = a.first, first.lowercased() == "/c" || first.lowercased() == "/k" { a.removeFirst() }
            guard let command = a.first?.lowercased() else { return ("", "", 0) }
            a.removeFirst()
            switch command {
            case "echo": return (a.joined(separator: " ") + "\n", "", 0)
            case "mklink":
                let options = a.filter { $0.hasPrefix("/") }.map { $0.lowercased() }, paths = a.filter { !$0.hasPrefix("/") }
                guard paths.count == 2 else { return ("", "The syntax of the command is incorrect.\n", 1) }
                do {
                    if options.contains("/h") { try FileManager.default.linkItem(atPath: paths[1], toPath: paths[0]) }
                    else { try FileManager.default.createSymbolicLink(atPath: paths[0], withDestinationPath: paths[1]) }
                    return ("symbolic link created for " + paths[0] + " <<===>> " + paths[1] + "\n", "", 0)
                } catch { return ("", error.localizedDescription + "\n", 1) }
            default: return ("", "'" + command + "' cannot run on an iPhone.\n", 1)
            }
        default:
            throw CSOtherException("An iPhone app cannot start other programs, so \"" + file + "\" did not run. Do the work in the app itself.")
        }
    }

    /// Opens a web page, a mail address or a file in the app that shows it.
    static func open(_ address: String) {
        #if canImport(UIKit)
        guard let url = URL(string: address) ?? URL(string: address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else { return }
        DispatchQueue.main.async { CSApplication.open(url) }
        #endif
    }

    /// curl, done with URLSession: -X, -H, -d, --data-raw, --data-binary, -o, -A, -u, -I, -i, -L, -s, -k, -m and the address.
    static func curl(_ args: [String]) throws -> (out: String, err: String, code: Int) {
        var method: String? = nil, headers = [(String, String)](), body: Data? = nil, output: String? = nil, address: String? = nil
        var writeOut: String? = nil
        var head = false, include = false, fail = false, timeout = 60.0, i = 0
        func next() -> String { i += 1; return i < args.count ? args[i] : "" }
        while i < args.count {
            let a = args[i]
            switch a {
            case "-X", "--request": method = next()
            case "-H", "--header":
                let h = next()
                if let c = h.firstIndex(of: ":") { headers.append((String(h[..<c]).trimmingCharacters(in: .whitespaces), String(h[h.index(after: c)...]).trimmingCharacters(in: .whitespaces))) }
            case "-d", "--data", "--data-raw", "--data-binary", "--data-ascii", "--json":
                let d = next()
                if a == "--json" { headers.append(("Content-Type", "application/json")) }
                if d.hasPrefix("@") && a != "--data-raw" { body = FileManager.default.contents(atPath: String(d.dropFirst())) } else { body = Data(d.utf8) }
            case "-o", "--output": output = next()
            case "-A", "--user-agent": headers.append(("User-Agent", next()))
            case "-e", "--referer": headers.append(("Referer", next()))
            case "-b", "--cookie": headers.append(("Cookie", next()))
            case "-u", "--user": headers.append(("Authorization", "Basic " + Data(next().utf8).base64EncodedString()))
            case "-m", "--max-time", "--connect-timeout": timeout = Double(next()) ?? timeout
            case "-I", "--head": head = true
            case "-i", "--include": include = true
            case "-f", "--fail", "--fail-with-body": fail = true
            // --doh-url: an app uses the DNS of the phone; iOS has no per-request DNS over HTTPS.
            case "-w", "--write-out": writeOut = next()
            case "--retry", "--retry-delay", "--retry-max-time", "-x", "--proxy", "-r", "--range", "--doh-url", "--resolve", "--connect-to", "--interface",
                 "--cacert", "-E", "--cert", "--key", "-c", "--cookie-jar", "--limit-rate", "--max-redirs", "-T", "--upload-file", "-F", "--form": _ = next()
            default: if !a.hasPrefix("-") { address = a }
            }
            i += 1
        }
        guard let text = address, let url = URL(string: text.contains("://") ? text : "http://" + text) else { return ("", "curl: no URL specified\n", 2) }
        let started = Date()
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.httpMethod = method ?? (head ? "HEAD" : body != nil ? "POST" : "GET")
        if body != nil && !headers.contains(where: { $0.0.lowercased() == "content-type" }) { request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type") }
        for (k, v) in headers { request.setValue(v, forHTTPHeaderField: k) }
        request.httpBody = body
        let done = DispatchSemaphore(value: 0)
        let box = CSBox<(Data?, URLResponse?, Error?)>((nil, nil, nil))
        URLSession.shared.dataTask(with: request) { d, r, e in box.value = (d, r, e); done.signal() }.resume()
        done.wait()
        let data = box.value.0 ?? Data()
        // -w: printed after the body, also when the request failed, as curl does.
        func written() -> String {
            guard let w = writeOut else { return "" }
            let h = box.value.1 as? HTTPURLResponse
            let code = h.map { String($0.statusCode) } ?? "000"
            let vars: [String: String] = ["http_code": code, "response_code": code, "url_effective": h?.url?.absoluteString ?? url.absoluteString,
                                          "content_type": h?.mimeType ?? "", "size_download": String(data.count), "time_total": String(format: "%.6f", Date().timeIntervalSince(started)),
                                          "remote_ip": "", "redirect_url": "", "num_redirects": "0", "scheme": url.scheme?.uppercased() ?? ""]
            var out = w.replacingOccurrences(of: "\\n", with: "\n").replacingOccurrences(of: "\\r", with: "\r").replacingOccurrences(of: "\\t", with: "\t")
            for (k, v) in vars { out = out.replacingOccurrences(of: "%{" + k + "}", with: v) }
            return out
        }
        if let e = box.value.2 { return (written(), "curl: " + e.localizedDescription + "\n", 6) }
        if fail, let h = box.value.1 as? HTTPURLResponse, h.statusCode >= 400 { return (written(), "curl: (22) The requested URL returned error: " + String(h.statusCode) + "\n", 22) }
        var top = ""
        if let h = box.value.1 as? HTTPURLResponse, head || include {
            top = "HTTP/1.1 " + String(h.statusCode) + "\r\n" + h.allHeaderFields.map { CS.str($0.key) + ": " + CS.str($0.value) }.joined(separator: "\r\n") + "\r\n\r\n"
        }
        if let o = output { do { try data.write(to: URL(fileURLWithPath: o)) } catch { return ("", "curl: (23) " + error.localizedDescription + "\n", 23) }; return (top + written(), "", 0) }
        return (top + (String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)) + written(), "", 0)
    }
}

final class ProcessStartInfo {
    var fileName = "", arguments = "", workingDirectory = "", verb = "", userName = ""
    var useShellExecute = false, createNoWindow = false, redirectStandardOutput = false, redirectStandardError = false, redirectStandardInput = false, errorDialog = false, loadUserProfile = false
    var standardOutputEncoding: String.Encoding? = nil, standardErrorEncoding: String.Encoding? = nil, standardInputEncoding: String.Encoding? = nil
    var windowStyle = ProcessWindowStyle.normal
    var argumentList = [String]()
    var environment = [String: String]()
    init(_ fileName: String = "", _ arguments: String = "") { self.fileName = fileName; self.arguments = arguments }
}

class DivideByZeroException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Attempted to divide by zero." }
}

class OverflowException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Arithmetic operation resulted in an overflow." }
}

/// A queue that one thread fills and another empties, waiting when it is empty.
final class BlockingCollection<T>: Sequence, @unchecked Sendable {
    private var items = [T]()
    private var done = false
    private let signal = NSCondition()
    init() { }
    func add(_ item: T) throws {
        signal.lock(); defer { signal.unlock() }
        if done { throw InvalidOperationException("The collection has been marked as complete with regards to additions.") }
        items.append(item); signal.signal()
    }
    func completeAdding() { signal.lock(); done = true; signal.broadcast(); signal.unlock() }
    var isCompleted: Bool { signal.lock(); defer { signal.unlock() }; return done && items.isEmpty }
    var isAddingCompleted: Bool { signal.lock(); defer { signal.unlock() }; return done }
    var count: Int { signal.lock(); defer { signal.unlock() }; return items.count }
    /// The next item, waiting for one; nil once CompleteAdding was called and nothing is left.
    func take() -> T? {
        signal.lock(); defer { signal.unlock() }
        while items.isEmpty && !done { signal.wait() }
        return items.isEmpty ? nil : items.removeFirst()
    }
    func tryTake(_ item: inout T) -> Bool {
        signal.lock(); defer { signal.unlock() }
        if items.isEmpty { return false }
        item = items.removeFirst(); return true
    }
    func tryTake(_ item: inout T?) -> Bool {
        var got: T? = nil
        signal.lock(); defer { signal.unlock() }
        if items.isEmpty { return false }
        got = items.removeFirst(); item = got; return true
    }
    func getConsumingEnumerable() -> BlockingCollection<T> { return self }
    func makeIterator() -> AnyIterator<T> { return AnyIterator { self.take() } }
    func dispose() { }
}

class DataReceivedEventArgs: EventArgs {
    let data: String?
    init(_ data: String?) { self.data = data }
}

struct IPAddress: Hashable, CustomStringConvertible {
    let text: String
    init(_ text: String) { self.text = text }
    static let loopback = IPAddress("127.0.0.1"), any = IPAddress("0.0.0.0"), ipv6Loopback = IPAddress("::1")
    static func parse(_ s: String) throws -> IPAddress { var a = IPAddress.any; if !tryParse(s, &a) { throw FormatException("An invalid IP address was specified.") }; return a }
    static func tryParse(_ s: String?, _ a: inout IPAddress) -> Bool {
        guard let s = s?.trimmingCharacters(in: .whitespaces) else { return false }
        var v4 = in_addr(), v6 = in6_addr()
        if inet_pton(AF_INET, s, &v4) == 1 || inet_pton(AF_INET6, s, &v6) == 1 { a = IPAddress(s); return true }
        return false
    }
    static func tryParse(_ s: String?, _ a: inout IPAddress?) -> Bool {
        var found = IPAddress.any
        if !tryParse(s, &found) { return false }
        a = found; return true
    }
    var description: String { return text }
}

class CSCapture: CustomStringConvertible {
    let success: Bool, value: String, index: Int, start: Int
    init(_ range: NSRange, _ text: String) {
        success = range.location != NSNotFound
        let ns = text as NSString
        value = success ? ns.substring(with: range) : ""
        start = success ? range.location : 0
        index = success ? ns.substring(to: range.location).unicodeScalars.count : 0
    }
    var length: Int { return value.unicodeScalars.count }
    var description: String { return value }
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

class StreamReader {
    private var rest: Substring
    init(_ path: String) throws { rest = Substring(try CS.readText(path)) }
    init(text: String) { rest = Substring(text) }
    // A pipe from a program still running: reading waits for more text, as it does from a real process.
    private var open = false
    private let more = NSCondition()
    init(pipe: ()) { rest = ""; open = true }
    /// More text from the program.
    func feed(_ text: String) { more.lock(); rest += text; more.broadcast(); more.unlock() }
    /// The program has ended: nothing more comes.
    func finish() { more.lock(); open = false; more.broadcast(); more.unlock() }
    private static func isEnd(_ c: Character) -> Bool { return c == "\n" || c == "\r\n" || c == "\r" }
    var endOfStream: Bool {
        more.lock(); defer { more.unlock() }
        while open && rest.isEmpty { more.wait() }
        return rest.isEmpty
    }
    func readLine() -> String? {
        more.lock(); defer { more.unlock() }
        while open && !rest.contains(where: StreamReader.isEnd) { more.wait() }
        if rest.isEmpty { return nil }
        guard let end = rest.firstIndex(where: StreamReader.isEnd) else { defer { rest = "" }; return String(rest) }
        defer { rest = rest[rest.index(after: end)...] }
        return String(rest[..<end])
    }
    func readToEnd() -> String {
        more.lock(); defer { more.unlock() }
        while open { more.wait() }
        defer { rest = "" }
        return String(rest)
    }
    func close() { more.lock(); rest = ""; more.unlock() }
}

class StreamWriter {
    private var put: ((String) -> Void)?
    private let save: () -> Void, done: () -> Void
    init(put: @escaping (String) -> Void, save: @escaping () -> Void, done: @escaping () -> Void) { self.put = put; self.save = save; self.done = done }
    convenience init(_ path: String, _ append: Bool = false) throws {
        if !append || !CS.fileExists(path) { try CS.writeText(path, "") }
        let file = FileHandle(forWritingAtPath: path)
        file?.seekToEndOfFile()
        self.init(put: { file?.write(Data($0.utf8)) }, save: { file?.synchronizeFile() }, done: { file?.closeFile() })
    }
    func write(_ text: String) { put?(text) }
    func flush() { if put != nil { save() } }
    func close() { if put != nil { put = nil; done() } }
    deinit { close() }
}

// ---- HTTP ----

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

final class ProcessModule {
    let fileName: String, moduleName: String
    init(_ fileName: String) { self.fileName = fileName; moduleName = (fileName as NSString).lastPathComponent }
    var fileVersionInfo: FileVersionInfo { return FileVersionInfo(fileName) }
}

class CSXmlReader: NSObject, XMLParserDelegate {
    private var open: [XmlNode], text = ""
    init(_ document: XmlNode) { open = [document]; super.init() }
    /// The empty space between elements does not count, like in C#.
    private func finishText() {
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { open.last!.append(XmlText("#text", text)) }
        text = ""
    }
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        finishText()
        let e = XmlElement(elementName)
        for (k, v) in attributeDict.sorted(by: { $0.key < $1.key }) { e.setAttribute(k, v) }
        open.last!.append(e)
        open.append(e)
    }
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) { finishText(); open.removeLast() }
    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) { finishText(); open.last!.append(XmlCDataSection("#cdata-section", String(decoding: CDATABlock, as: UTF8.self))) }
}

// ---- hashes and encryption ----

class XmlException: Exception, @unchecked Sendable { }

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

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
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

class XmlAttribute: XmlNode { override var outerXml: String { return name + "=\"" + escaped(value ?? "").replacingOccurrences(of: "\"", with: "&quot;") + "\"" } }

/// The Math class as a value, for code that calls its methods by name.
enum CSMath { }

/// Lets code see what an optional type holds: Int? -> Int.
protocol CSOptionalType { static var csWrapped: Any.Type { get } }
extension Optional: CSOptionalType { static var csWrapped: Any.Type { return Wrapped.self } }

/// A Swift Task that code can wait for by name: $task.Wait(1000), $task.Result.
protocol CSWaitable {
    @discardableResult func csWait(_ milliseconds: Int?) throws -> Bool
    func csResult() throws -> Any?
}
extension Task: CSWaitable where Failure == Error {
    @discardableResult func csWait(_ milliseconds: Int?) throws -> Bool {
        if let ms = milliseconds { return try CS.wait(self, ms) }
        _ = try CS.wait(self)
        return true
    }
    func csResult() throws -> Any? { return try CS.wait(self) }
}

/// A type whose static methods can be called by name.
protocol CSStatic {
    static func csCallStatic(_ name: String, _ args: [Any?]) throws -> Any??
    static func csGetStatic(_ name: String) -> Any??
}
extension CSStatic {
    static func csGetStatic(_ name: String) -> Any?? { return nil }
}

// ---- the registry ----

/// Stream: bytes that are read and written one after another.
class CSStream {
    var position: Int = 0
    var length: Int { return 0 }
    var canWrite: Bool { return true }
    func take(_ count: Int) throws -> [UInt8] { return [] }
    func put(_ bytes: [UInt8]) throws { }
    func setLength(_ count: Int) throws { }
    func flush() { }
    func close() { }
    func read(_ buffer: inout [UInt8], _ offset: Int, _ count: Int) throws -> Int {
        let part = try take(count)
        buffer.replaceSubrange(offset..<(offset + part.count), with: part)
        return part.count
    }
    func write(_ buffer: [UInt8], _ offset: Int, _ count: Int) throws { try put(Array(buffer[offset..<(offset + count)])) }
    func readByte() throws -> Int { return try take(1).first.map { Int($0) } ?? -1 }
    func copy(to other: CSStream) throws {
        while true {
            let part = try take(81920)
            if part.isEmpty { return }
            try other.put(part)
        }
    }
    func seek(_ offset: Int, _ from: SeekOrigin) -> Int {
        position = offset + (from == .begin ? 0 : from == .end ? length : position)
        return position
    }
}

/// The result of OrderBy, which ThenBy can sort further.
struct CSOrdered<T> {
    let items: [T]
    private let ranks: [[Int]]
    init<K: Comparable>(_ list: [(T, [Int])], _ key: (T) throws -> K, _ descending: Bool) rethrows {
        // Every item gets a number for its place, the same one for equal keys, so that a next key can be added.
        let keys = try list.map { try key($0.0) }
        let sorted = keys.indices.sorted { CS.less(keys[$0], keys[$1]) }
        var (rank, all) = (0, list.map { $0.1 })
        for (n, i) in sorted.enumerated() {
            if n > 0 && CS.less(keys[sorted[n - 1]], keys[i]) { rank += 1 }
            all[i].append(descending ? -rank : rank)
        }
        let places = all.indices.sorted { all[$0] == all[$1] ? $0 < $1 : all[$0].lexicographicallyPrecedes(all[$1]) }
        items = places.map { list[$0].0 }
        ranks = places.map { all[$0] }
    }
    func thenBy<K: Comparable>(_ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), key, descending) }
    func thenBy(_ key: (T) throws -> String, _ how: StringComparison, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), { CSTextKey(try key($0), how) }, descending) }
    func thenBy(_ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), { try key($0) ? 1 : 0 }, descending) }
}

/// Text to sort by, with its own rules.
struct CSTextKey: Comparable {
    let text: String, how: StringComparison
    init(_ text: String, _ how: StringComparison) { self.text = text; self.how = how }
    static func == (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) == 0 }
    static func < (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) < 0 }
}

final class ManagementObject: CSDynamic {
    let className: String
    let properties: [PropertyData]
    init(_ className: String, _ properties: [PropertyData]) { self.className = className; self.properties = properties }
    var path: String { return "\\\\" + ProcessInfo.processInfo.hostName + "\\root\\cimv2:" + className }
    subscript(_ name: String) -> Any? { return properties.first { $0.name.lowercased() == name.lowercased() }?.value }
    func csGet(_ n: String) -> Any?? { if let p = properties.first(where: { $0.name.lowercased() == n }) { return .some(p.value) }; return nil }
    var csNames: [String] { return properties.map { $0.name } }
    func dispose() { }
}

final class PropertyData {
    let name: String, value: Any?
    init(_ name: String, _ value: Any?) { self.name = name; self.value = value }
    var type: CimType {
        switch value {
        case is Date: return .dateTime
        case is Int: return .sInt64
        case is Double: return .real64
        case is Bool: return .boolean
        default: return .string
        }
    }
}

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

#if canImport(UIKit)
import UIKit
enum CSApplication {
    static func open(_ url: URL) { UIApplication.shared.open(url) }
    /// false keeps the screen on.
    static func idle(_ allowed: Bool) { UIApplication.shared.isIdleTimerDisabled = !allowed }
}
#endif

/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}

enum ProcessWindowStyle { case normal, hidden, minimized, maximized }

struct CSGroup<K, T> {
    let key: K
    var items: [T]
}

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

/// How an element wants to be placed in the space it gets.
struct CSXamlSlot: Equatable {
    var h = "stretch", v = "stretch", dock = "left", isText = false
    var row = 0, column = 0, rowSpan = 1, columnSpan = 1
}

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

struct StringSplitOptions: OptionSet {
    let rawValue: Int
    static let none: StringSplitOptions = []
    static let removeEmptyEntries = StringSplitOptions(rawValue: 1)
    static let trimEntries = StringSplitOptions(rawValue: 2)
}

enum MidpointRounding { case toEven, awayFromZero, toZero, toNegativeInfinity, toPositiveInfinity }

enum SeekOrigin { case begin, current, end }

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
