// Swift written by hand for the PS class that Ps2Cs puts into every converted PowerShell script.
// "//% PS.Get ps2cs" replaces the member Get of the program's class PS, when the program has that class from Ps2Cs.
// The C# versions find properties and methods with .NET reflection; these use CSReflect below.

//## CSOptionalType
/// Lets code see what an optional type holds: Int? -> Int.
protocol CSOptionalType { static var csWrapped: Any.Type { get } }
extension Optional: CSOptionalType { static var csWrapped: Any.Type { return Wrapped.self } }

//## CSArrayType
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

//## CSMakeable
/// A type that PowerShell code can make from values: [xml]$text, or New-Object System.Drawing.Font "Segoe UI", 9.
protocol CSMakeable { static func csMake(_ args: [Any?]) throws -> Any? }

//## CSReflect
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

//## CSAsyncResult
/// What BeginInvoke gives: is the work done yet?
final class CSAsyncResult: CSDynamic, @unchecked Sendable {
    private let lock = NSLock()
    private var done = false
    var isCompleted: Bool { lock.lock(); defer { lock.unlock() }; return done }
    func finish() { lock.lock(); done = true; lock.unlock() }
    func csGet(_ n: String) -> Any?? { return n == "iscompleted" ? .some(isCompleted) : nil }
}

//% PSObj ps2cs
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

//% Block.ToDelegate ps2cs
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

//% PSWorker.BeginInvoke ps2cs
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

//% PS.Get ps2cs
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

//% PS.Has ps2cs
    static func has(_ o: Any?, _ name: String?) throws -> Bool {
        guard let o = CS.plain(o), let name = name else { return false }
        if let p = o as? PSObj { return p.has(name) }
        if let d = o as? CSMap, d.has(name) { return true }
        let n = name.lowercased()
        if CSReflect.get(o, n) != nil { return true }
        if n == "count" || n == "length" { return false }
        return try CS.plain(PS.get(o, name)) != nil
    }

//% PS.FindMember ps2cs
    /// Swift cannot list the members of a type; CSReflect finds them on the object instead.
    private static func findMember(_ t: Any.Type, _ name: String?, _ isStatic: Bool) throws -> Any? { return nil }

//% PS.Set ps2cs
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

//% PS.Call ps2cs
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

//% PS.CallStatic ps2cs
    static func callStatic(_ t: Any.Type, _ name: String, _ args: [Any] = []) throws -> Any {
        if name.lowercased() == "new" { return try PS.new(t, args) }
        if let r = try CSReflect.callStatic(t, name.lowercased(), args.map { CS.plain($0) }) { return r as Any }
        throw CSOtherException("The app cannot call " + String(describing: t) + "." + name + " by name.")
    }

//% PS.New ps2cs
    static func new(_ t: Any.Type, _ args: [Any] = []) throws -> Any {
        return try CSReflect.make(t, args.map { CS.plain($0) }) as Any
    }

//% PS.InvokeBest ps2cs
    /// Not used in Swift: CSReflect calls the methods.
    private static func invokeBest(_ all: [Any], _ target: Any?, _ args: [Any]?, _ what: String) throws -> Any {
        throw CSOtherException("Cannot find an overload for \"" + what + "\".")
    }

//% PS.PropertyNames ps2cs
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

//% PS.To ps2cs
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

//% PS.TryParse ps2cs
    static func tryParse(_ t: Any.Type, _ text: String, _ result: inout Any?) throws -> Bool {
        do { result = try PS.to(text, t); return CS.plain(result) != nil } catch { result = nil; return false }
    }

//% PS.Index ps2cs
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

//% PS.SetIndex ps2cs inout=0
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

//% PS.FindProgram ps2cs
    /// The programs an iPhone app can run are done inside the app; see CSPrograms.
    static func findProgram(_ name: String) throws -> String? {
        return CSPrograms.knows(name) ? name : nil
    }

//% PS.JoinPath ps2cs
    /// Join-Path, with / between the parts: an iPhone has no \ paths.
    static func joinPath(_ path: Any?, _ children: [String] = []) -> String {
        var r: String = PS.str(path)
        for c in children { r = CS.trim(r, ["\\", "/"], start: false) + "/" + CS.trim(c, ["\\", "/"], end: false) }
        return r.replacingOccurrences(of: "\\", with: "/")
    }

//% PS.FullPath ps2cs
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

//% PS.Sort ps2cs
    /// Sort-Object.
    static func sort(_ items: [Any], _ props: [Any]?, _ descending: Bool = false, _ unique: Bool = false, _ caseSensitive: Bool = false, _ top: Int = -1, _ bottom: Int = -1) throws -> [Any] {
        let list: [Any] = CS.filter(items, { o in CS.plain(o) != nil })
        let keys: [Prop] = try props == nil ? ([Prop("", { o in o })] as [Prop]) : PS.props(props, list.first)
        // As Sort-Object does: a key that fails, such as {[int]$_.resolution} on "1080p", counts as empty instead of stopping the program.
        let rows: [(o: Any, k: [Any])] = CS.select(list, { o in (o: o, k: CS.select(keys, { p in ((try? p.value(o)) ?? nil) as Any })) })
        let cmp: (Any?, Any?) throws -> Int = { (a: Any?, b: Any?) throws -> Int in
            var a = a
            var b = b
            if try CS.plain(a) != nil && CS.plain(b) != nil && CS.typeOf(a!) != CS.typeOf(b!) && !(CS.plain(PS.number(a)) != nil && CS.plain(PS.number(b)) != nil && !(a is String) && !(b is String)) || a is CSMap || CS.plain(a) != nil && !(a is any Comparable) {
                a = PS.str(a)
                b = PS.str(b)
            }
            return try PS.compareValues(a, b, caseSensitive)
        }
        let compare: ([Any], [Any]) throws -> Int = { (x: [Any], y: [Any]) throws -> Int in
            for i in 0..<keys.count {
                let c: Int = try cmp(x[i], y[i])
                if c != 0 {
                    return keys[i].descending ?? descending ? -c : c
                }
            }
            return 0
        }
        var sorted: [(r: (o: Any, k: [Any]), i: Int)] = CS.select(rows, { r, i in (r: r, i: i) })
        try CS.sort(&sorted, by: { (a: (r: (o: Any, k: [Any]), i: Int), b: (r: (o: Any, k: [Any]), i: Int)) throws -> Int in
            let c: Int = try compare(a.r.k, b.r.k)
            return c != 0 ? c : CS.order(a.i, b.i)
        })
        if unique {
            sorted = try CS.filter(sorted, { r, i in try i == 0 || compare(sorted[i - 1].r.k, r.r.k) != 0 })
        }
        let result: [Any] = CS.select(sorted, { r in r.r.o })
        return top >= 0 ? Array(result.prefix(Swift.max(0, top))) : bottom >= 0 ? Array(result.dropFirst(Swift.max(0, Swift.max(0, sorted.count - bottom)))) : result
    }

//% PS.Items ps2cs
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
