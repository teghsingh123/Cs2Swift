// Converted from the self test by cs2swift. Swift 5, iOS 16 or later.

import AVFoundation
import Combine
import CommonCrypto
import CryptoKit
import Foundation
import SwiftUI
import UIKit

enum Calls {

    static func call1(_ a0: @escaping () -> Void) {
        let r: Task<Void, Error> = Task<Void, Error>(operation: a0)
    }

    static func call2(_ a0: @escaping () -> Int) {
        let r: Task<Int, Error> = Task<Int, Error>(operation: a0)
    }

    static func call3(_ a0: Int) async throws {
        try await Task.sleep(nanoseconds: UInt64(a0) * 1_000_000)
    }

    static func call4(_ a0: TimeSpan) async throws {
        try await Task.sleep(nanoseconds: UInt64(a0.totalMilliseconds * 1_000_000))
    }

    static func call5(_ a0: Int, _ a1: CancellationToken) async throws {
        try await CS.delay(a0, a1)
    }

    static func call6(_ a0: [Task<Void, Error>]) async throws {
        try await CS.whenAll(a0)
    }

    static func call7(_ a0: [Task<Void, Error>]) async throws {
        try await CS.whenAll(a0)
    }

    static func call8(_ a0: Int) {
        let r: Task<Int, Error> = Task<Int, Error> { [a0] in a0 }
    }

    static func call9() {
        let r: Task<Void, Error> = Task<Void, Error> { }
    }

    static func call10(_ a0: Int) {
        Thread.sleep(forTimeInterval: Double(a0) / 1000)
    }

    static func call11(_ a0: TimeSpan) {
        Thread.sleep(forTimeInterval: a0.totalSeconds)
    }

    static func call12(_ a: Thread) {
    }

    static func call13(_ a0: @escaping () throws -> Void) {
        let r = Thread(block: CS.quiet(a0))
    }

    static func call14(_ me: Thread) {
        me.start()
    }

    static func call15(_ me: Thread) {
        let r: String = me.name ?? ""
    }

    static func call16(_ me: Thread, _ v: String) {
        me.name = v
    }

    static func call17(_ a: @escaping () throws -> Void) {
    }

    static func call18(_ me: Thread) {
        let r: Bool = true
    }

    static func call19(_ me: Thread, _ v: Bool) {
        _ = v
    }

    static func call20(_ a: CancellationTokenSource) {
    }

    static func call21(_ a: CancellationToken) {
    }

    static func call22() {
        let r = CancellationTokenSource()
    }

    static func call23(_ a0: Int) {
        let r = CancellationTokenSource(milliseconds: a0)
    }

    static func call24(_ me: CancellationTokenSource) {
        me.cancel()
    }

    static func call25(_ me: CancellationTokenSource, _ a0: Int) {
        me.cancelAfter(a0)
    }

    static func call26(_ me: CancellationTokenSource) {
        let r: CancellationToken = me.token
    }

    static func call27(_ me: CancellationTokenSource) {
        let r: Bool = me.isCancellationRequested
    }

    static func call28(_ me: CancellationToken) {
        let r: Bool = me.isCancellationRequested
    }

    static func call29(_ me: CancellationToken) throws {
        try me.throwIfCancellationRequested()
    }

    static func call30() {
        let r: CancellationToken = CancellationToken()
    }

    static func call31(_ a: Hashtable) {
    }

    static func call32(_ a: ArrayList) {
    }

    static func call33(_ a: DictionaryEntry) {
    }

    static func call34(_ a: CSItems) {
    }

    static func call35(_ a: CSCollection) {
    }

    static func call36(_ a: CSList) {
    }

    static func call37(_ a: CSMap) {
    }

    static func call38(_ a: CSIterator) {
    }

    static func call39() {
        let r = Hashtable()
    }

    static func call40() {
        let r = Hashtable()
    }

    static func call41(_ a0: CSMap) {
        let r = Hashtable(a0)
    }

    static func call42(_ a0: StringComparison) {
        let r = Hashtable(ignoreCase: CS.ignoresCase(a0))
    }

    static func call43(_ a0: CSMap, _ a1: StringComparison) {
        let r = Hashtable(a0, ignoreCase: CS.ignoresCase(a1))
    }

    static func call44(_ a0: Hashtable) {
        let r: Hashtable = a0
    }

    static func call45(_ me: Hashtable, _ a0: Any?) {
        let r: Any? = me[a0!]
    }

    static func call46(_ me: Hashtable, _ a0: Any?, _ v: Any?) {
        me[a0!] = v
    }

    static func call47(_ me: Hashtable) {
        let r: Int = me.count
    }

    static func call48(_ me: Hashtable, _ a0: Any?, _ a1: Any?) throws {
        try me.addNew(a0, a1)
    }

    static func call49(_ me: Hashtable, _ a0: Any?) {
        let r: Bool = me.has(a0)
    }

    static func call50(_ me: Hashtable, _ a0: Any?) {
        let r: Bool = me.has(a0)
    }

    static func call51(_ me: Hashtable, _ a0: Any?) {
        let r: Bool = me.hasValue(a0)
    }

    static func call52(_ me: Hashtable, _ a0: Any?) {
        me.drop(a0)
    }

    static func call53(_ me: Hashtable) {
        me.dropAll()
    }

    static func call54(_ me: Hashtable) {
        let r: CSCollection = me.csKeys
    }

    static func call55(_ me: CSMap) {
        let r: CSCollection = me.csKeys
    }

    static func call56(_ me: Hashtable) {
        let r: CSCollection = me.csValues
    }

    static func call57(_ me: CSMap) {
        let r: CSCollection = me.csValues
    }

    static func call58(_ me: Hashtable) {
        let r: Any = me.copy()
    }

    static func call59(_ me: Hashtable) {
        let r: Any = me
    }

    static func call60(_ me: ArrayList) {
        let r: Any = me
    }

    static func call61(_ me: CSMap, _ a0: Any?) {
        let r: Any? = me.lookUp(a0!)
    }

    static func call62(_ me: CSMap, _ a0: Any?, _ v: Any?) throws {
        try me.put(a0!, v)
    }

    static func call63(_ me: CSMap, _ a0: Any?, _ a1: Any?) throws {
        try me.addNew(a0, a1)
    }

    static func call64(_ me: CSMap, _ a0: Any?) {
        let r: Bool = me.has(a0)
    }

    static func call65(_ me: CSMap, _ a0: Any?) throws {
        try me.drop(a0)
    }

    static func call66(_ me: CSMap) throws {
        try me.dropAll()
    }

    static func call67(_ me: DictionaryEntry) {
        let r: Any = me.key
    }

    static func call68(_ me: DictionaryEntry) {
        let r: Any? = me.value
    }

    static func call69(_ a0: Any?, _ a1: Any?) {
        let r = DictionaryEntry(a0!, a1)
    }

    static func call70() {
        let r = ArrayList()
    }

    static func call71() {
        let r = ArrayList()
    }

    static func call72(_ a0: CSCollection) {
        let r = ArrayList(a0)
    }

    static func call73(_ a0: ArrayList) {
        let r: ArrayList = a0
    }

    static func call74(_ me: ArrayList) {
        let r: Int = me.csCount
    }

    static func call75(_ me: CSCollection) {
        let r: Int = me.csCount
    }

    static func call76(_ me: ArrayList, _ a0: Int) {
        let r: Any? = me.item(a0)
    }

    static func call77(_ me: ArrayList, _ a0: Int, _ v: Any?) throws {
        try me.setItem(a0, v)
    }

    static func call78(_ me: CSList, _ a0: Int) {
        let r: Any? = me.item(a0)
    }

    static func call79(_ me: CSList, _ a0: Int, _ v: Any?) throws {
        try me.setItem(a0, v)
    }

    static func call80(_ me: ArrayList, _ a0: Any?) {
        let r: Int = me.addItem(a0)
    }

    static func call81(_ me: CSList, _ a0: Any?) throws {
        let r: Int = try me.addItem(a0)
    }

    static func call82(_ me: ArrayList, _ a0: CSCollection) {
        me.addRange(a0)
    }

    static func call83(_ me: ArrayList, _ a0: Int, _ a1: Any?) {
        me.insertItem(a0, a1)
    }

    static func call84(_ me: CSList, _ a0: Int, _ a1: Any?) throws {
        try me.insertItem(a0, a1)
    }

    static func call85(_ me: ArrayList, _ a0: Any?) {
        me.remove(a0)
    }

    static func call86(_ me: ArrayList, _ a0: Int) {
        me.removeItem(a0)
    }

    static func call87(_ me: CSList, _ a0: Int) throws {
        try me.removeItem(a0)
    }

    static func call88(_ me: ArrayList) {
        me.clearItems()
    }

    static func call89(_ me: CSList) throws {
        try me.clearItems()
    }

    static func call90(_ me: ArrayList, _ a0: Any?) {
        let r: Bool = me.place(a0) >= 0
    }

    static func call91(_ me: CSList, _ a0: Any?) {
        let r: Bool = me.place(a0) >= 0
    }

    static func call92(_ me: ArrayList, _ a0: Any?) {
        let r: Int = me.place(a0)
    }

    static func call93(_ me: CSList, _ a0: Any?) {
        let r: Int = me.place(a0)
    }

    static func call94(_ me: ArrayList) {
        me.reverse()
    }

    static func call95(_ me: ArrayList) throws {
        try me.sort()
    }

    static func call96(_ me: ArrayList) {
        let r: [Any?] = me.csItems.map({ x in x as Any })
    }

    static func call97(_ me: CSItems) {
        let r: CSIterator = CSIterator(me)
    }

    static func call98(_ me: ArrayList) {
        let r: CSIterator = CSIterator(me)
    }

    static func call99(_ me: CSIterator) {
        let r: Bool = me.moveNext()
    }

    static func call100(_ me: CSIterator) {
        let r: Any? = me.current
    }

    static func call101(_ me: CSIterator) {
        me.reset()
    }

    static func call102(_ a: OrderedDictionary) {
    }

    static func call103() {
        let r = OrderedDictionary()
    }

    static func call104() {
        let r = OrderedDictionary()
    }

    static func call105(_ a0: StringComparison) {
        let r = OrderedDictionary(ignoreCase: CS.ignoresCase(a0))
    }

    static func call106(_ me: OrderedDictionary, _ a0: Any?) {
        let r: Any? = me[a0!]
    }

    static func call107(_ me: OrderedDictionary, _ a0: Any?, _ v: Any?) {
        me[a0!] = v
    }

    static func call108(_ me: OrderedDictionary, _ a0: Int) {
        let r: Any? = me.at(a0)
    }

    static func call109(_ me: OrderedDictionary, _ a0: Int, _ v: Any?) {
        me.setAt(a0, v)
    }

    static func call110(_ me: OrderedDictionary) {
        let r: Int = me.count
    }

    static func call111(_ me: OrderedDictionary, _ a0: Any?, _ a1: Any?) throws {
        try me.addNew(a0, a1)
    }

    static func call112(_ me: OrderedDictionary, _ a0: Any?) {
        let r: Bool = me.has(a0)
    }

    static func call113(_ me: OrderedDictionary, _ a0: Any?) {
        me.drop(a0)
    }

    static func call114(_ me: OrderedDictionary) {
        me.dropAll()
    }

    static func call115(_ me: OrderedDictionary, _ a0: Int, _ a1: Any?, _ a2: Any?) throws {
        try me.insert(a0, a1, a2)
    }

    static func call116(_ me: OrderedDictionary, _ a0: Int) {
        me.removeAt(a0)
    }

    static func call117(_ me: OrderedDictionary) {
        let r: CSCollection = me.csKeys
    }

    static func call118(_ me: OrderedDictionary) {
        let r: CSCollection = me.csValues
    }

    static func call119(_ a: NameValueCollection) {
    }

    static func call120(_ a: NameValueCollection) {
    }

    static func call121(_ a: [String]) {
    }

    static func call122() {
        let r = NameValueCollection()
    }

    static func call123(_ me: NameValueCollection, _ a0: String) {
        let r: String? = me[a0]
    }

    static func call124(_ me: NameValueCollection, _ a0: String, _ v: String) {
        me[a0] = v
    }

    static func call125(_ me: NameValueCollection, _ a0: String) {
        let r: String? = me[a0]
    }

    static func call126(_ me: NameValueCollection, _ a0: String, _ a1: String) {
        me[a0] = a1
    }

    static func call127(_ me: NameValueCollection, _ a0: String, _ a1: String) {
        me.add(a0, a1)
    }

    static func call128(_ me: NameValueCollection, _ a0: String) {
        me.remove(a0)
    }

    static func call129(_ me: NameValueCollection) {
        me.clear()
    }

    static func call130(_ me: NameValueCollection) {
        let r: [String?] = me.allKeys
    }

    static func call131(_ me: NameValueCollection) {
        let r: [String] = me.allKeys
    }

    static func call132(_ me: NameValueCollection) {
        let r: Int = me.count
    }

    static func call133() {
        let r = [String: String]()
    }

    static func call134() {
        let r = [String: String]()
    }

    static func call135() {
        let r = Set<String>()
    }

    static func call136(_ a: StringComparison) {
    }

    static func call137() {
        let r: StringComparison = StringComparison.ordinal
    }

    static func call138() {
        let r: StringComparison = StringComparison.ordinalIgnoreCase
    }

    static func call139() {
        let r: StringComparison = StringComparison.currentCulture
    }

    static func call140() {
        let r: StringComparison = StringComparison.currentCultureIgnoreCase
    }

    static func call141() {
        let r: StringComparison = StringComparison.invariantCulture
    }

    static func call142() {
        let r: StringComparison = StringComparison.invariantCultureIgnoreCase
    }

    static func call143(_ me: StringComparison, _ a0: String, _ a1: String) {
        let r: Int = CS.compare(a0, a1, me)
    }

    static func call144(_ me: StringComparison, _ a0: String, _ a1: String) {
        let r: Bool = CS.compare(a0, a1, me) == 0
    }

    static func call145(_ a0: [String], _ a1: @escaping (String) -> String, _ a2: StringComparison) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1, a2)
    }

    static func call146(_ a0: [String], _ a1: @escaping (String) -> String, _ a2: StringComparison) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1, a2, descending: true)
    }

    static func call147(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> String, _ a2: StringComparison) {
        let r: CSOrdered<String> = a0.thenBy(a1, a2)
    }

    static func call148(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> String, _ a2: StringComparison) {
        let r: CSOrdered<String> = a0.thenBy(a1, a2, descending: true)
    }

    static func call149(_ a: CSList) {
    }

    static func call150(_ a0: [String], _ a1: Any?) {
        let r: Int = CS.place(a0, a1 as Any)
    }

    static func call151(_ a0: [String], _ a1: inout [String], _ a2: Int) throws {
        try CS.copyItems(a0, 0, &a1, 0, a2)
    }

    static func call152(_ a0: [String], _ a1: Int, _ a2: inout [String], _ a3: Int, _ a4: Int) throws {
        try CS.copyItems(a0, a1, &a2, a3, a4)
    }

    static func call153(_ a: any Comparable) {
    }

    static func call154(_ me: any Comparable, _ a0: Any?) throws {
        let r: Int = try CS.orderOf(me, a0)
    }

    static func call155(_ me: Bool, _ a0: Bool) {
        let r: Int = (me ? 1 : 0) - (a0 ? 1 : 0)
    }

    static func call156(_ a: DBNull) {
    }

    static func call157() {
        let r: DBNull = DBNull.value
    }

    static func call158(_ me: Any.Type) {
        let r: String = String(reflecting: me)
    }

    static func call159(_ me: Any.Type) {
        let r: Bool = String(describing: me).contains("<")
    }

    static func call160(_ me: Any.Type) {
        let r: Bool = CS.isArrayType(me)
    }

    static func call161(_ me: Any.Type) {
        let r: Bool = CS.isEnumType(me)
    }

    static func call162(_ me: Any.Type) {
        let r: Bool = !(me is AnyClass)
    }

    static func call163(_ me: Any.Type) {
        let r: Bool = false
    }

    static func call164(_ me: Any.Type) {
        let r: Bool = false
    }

    static func call165(_ me: Any.Type, _ a0: Any?) {
        let r: Bool = CS.isInstance(a0, me)
    }

    static func call166(_ me: Any.Type, _ a0: Any.Type) {
        let r: Bool = CS.isAssignable(a0, to: me)
    }

    static func call167(_ me: Any.Type) {
        let r: Any.Type? = CS.elementType(me)
    }

    static func call168(_ a0: Any.Type) {
        let r: Any.Type? = CS.wrappedType(a0)
    }

    static func call169(_ a0: Any.Type, _ a1: String) throws {
        let r: Any = try CS.parseEnumType(a0, a1)
    }

    static func call170(_ a0: Any.Type, _ a1: String, _ a2: Bool) throws {
        let r: Any = try CS.parseEnumType(a0, a1, a2)
    }

    static func call171(_ a: CSOtherException) {
    }

    static func call172(_ a: CSOtherException) {
    }

    static func call173(_ a: CSOtherException) {
    }

    static func call174(_ me: Any.Type) {
        let r: Bool = CS.isPrimitive(me)
    }

    static func call175(_ a: CSVersion) {
    }

    static func call176(_ a0: Int, _ a1: Int) {
        let r = CSVersion(a0, a1)
    }

    static func call177(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r = CSVersion(a0, a1, a2)
    }

    static func call178(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        let r = CSVersion(a0, a1, a2, a3)
    }

    static func call179(_ a0: String) throws {
        let r = try CSVersion(a0)
    }

    static func call180(_ a0: String) throws {
        let r: CSVersion = try CSVersion(a0)
    }

    static func call181(_ me: CSVersion) {
        let r: Int = me.major
    }

    static func call182(_ me: CSVersion) {
        let r: Int = me.minor
    }

    static func call183(_ me: CSVersion) {
        let r: Int = me.build
    }

    static func call184(_ me: CSVersion) {
        let r: Int = me.revision
    }

    static func call185(_ me: CSVersion) {
        let r: String = me.description
    }

    static func call186(_ me: CSVersion, _ a0: CSVersion) {
        let r: Int = CS.order(me, a0)
    }

    static func call187(_ a0: String) throws {
        let r: Unicode.Scalar = try CS.oneChar(a0)
    }

    static func call188(_ a0: Any?) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call189(_ a0: Any?) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call190(_ a0: Double) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call191(_ a0: Decimal) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call192(_ a0: Any?) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call193(_ a0: Any?) throws {
        let r: Int = try CS.wholeNumber(a0)
    }

    static func call194(_ a0: Any?) throws {
        let r: UInt64 = try UInt64(CS.wholeNumber(a0))
    }

    static func call195(_ a0: Any?) throws {
        let r: Double = try CS.realNumber(a0)
    }

    static func call196(_ a0: Any?) throws {
        let r: Double = try CS.realNumber(a0)
    }

    static func call197(_ a0: Any?) throws {
        let r: Decimal = try CS.exactNumber(a0)
    }

    static func call198(_ a0: Any?) throws {
        let r: Decimal = try CS.exactNumber(a0)
    }

    static func call199(_ a0: Any?) throws {
        let r: Unicode.Scalar = try CS.char(CS.wholeNumber(a0))
    }

    static func call200(_ a0: String) throws {
        let r: Unicode.Scalar = try CS.oneChar(a0)
    }

    static func call201(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call202(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call203(_ a0: String) {
        var a3: Int = 0
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call204(_ a0: String) {
        var a3: Int = 0
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call205(_ a0: String) {
        var a3: Decimal = 0
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call206(_ a0: Int) {
        let r = CS.fromTicks(a0)
    }

    static func call207(_ a0: String) {
        var a3: Date = Date.distantPast
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call208(_ a0: Int) {
        let r = TimeSpan(Double(a0) / 10_000_000)
    }

    static func call209() {
        let r: TimeSpan = TimeSpan(922337203685.4775)
    }

    static func call210(_ a0: String) throws {
        let r: TimeSpan = try CS.parseTimeSpan(a0)
    }

    static func call211(_ a0: String) throws {
        let r: TimeSpan = try CS.parseTimeSpan(a0)
    }

    static func call212(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: Int = CS.lastIndexOfAny(me, a0)
    }

    static func call213(_ a0: String) {
        let r: String? = CS.environment(a0)
    }

    static func call214(_ a0: String, _ a1: String) {
        CS.setEnvironment(a0, a1)
    }

    static func call215() {
        let r: CSMap = CS.allEnvironment()
    }

    static func call216(_ a0: String) {
        let r: String = CS.expandEnvironment(a0)
    }

    static func call217(_ a: ProcessInfo) {
    }

    static func call218() {
        let r: ProcessInfo = ProcessInfo.processInfo
    }

    static func call219(_ me: ProcessInfo) {
        let r: String = me.operatingSystemVersionString
    }

    static func call220(_ me: ProcessInfo) {
        let r: String = me.operatingSystemVersionString
    }

    static func call221(_ me: ProcessInfo) {
        let r: CSVersion = CS.systemVersion()
    }

    static func call222() {
        let r: CSVersion = CSVersion(10, 0, 0)
    }

    static func call223() {
        let r: StreamWriter = CS.consoleWriter()
    }

    static func call224() {
        let r: StreamWriter = CS.consoleWriter()
    }

    static func call225(_ a0: Int) throws {
        let r: String.Encoding = try CS.encodingOf(a0)
    }

    static func call226(_ a0: String) throws {
        let r: String.Encoding = try CS.encodingOf(a0)
    }

    static func call227() {
        let r: String.Encoding = String.Encoding.utf16BigEndian
    }

    static func call228() {
        let r: String.Encoding = String.Encoding.utf32LittleEndian
    }

    static func call229(_ me: StringBuilder, _ a0: Int, _ a1: String, _ a2: Int) {
        let r: StringBuilder = me.insert(a0, String(repeating: a1, count: a2))
    }

    static func call230(_ me: CSRegex, _ a0: String, _ a1: Int) {
        let r: CSMatch = me.match(a0, from: a1)
    }

    static func call231(_ me: CSRegex, _ a0: String, _ a1: Int) {
        let r: [String] = me.split(a0, a1)
    }

    static func call232(_ me: CSRegex) {
        let r: [String] = me.groupNames
    }

    static func call233(_ a: Exception) {
    }

    static func call234(_ a0: Exception) {
        let r: Exception = a0
    }

    static func call235(_ me: Exception) throws {
        try CS.rethrow(me)
    }

    static func call236(_ a: CSStream) {
    }

    static func call237(_ a: MemoryStream) {
    }

    static func call238(_ a: FileStream) {
    }

    static func call239(_ a: SeekOrigin) {
    }

    static func call240(_ a: FileMode) {
    }

    static func call241() {
        let r = MemoryStream()
    }

    static func call242() {
        let r = MemoryStream()
    }

    static func call243(_ a0: [UInt8]) {
        let r = MemoryStream(a0)
    }

    static func call244(_ me: MemoryStream) {
        let r: [UInt8] = me.bytes
    }

    static func call245(_ a0: String, _ a1: FileMode) throws {
        let r = try FileStream(a0, a1)
    }

    static func call246(_ a0: String, _ a1: FileMode) throws {
        let r = try FileStream(a0, a1)
    }

    static func call247(_ a0: String, _ a1: FileMode) throws {
        let r = try FileStream(a0, a1)
    }

    static func call248(_ me: FileStream) {
        let r: String = me.name
    }

    static func call249(_ a0: String, _ a1: FileMode) throws {
        let r: FileStream = try FileStream(a0, a1)
    }

    static func call250(_ a0: String, _ a1: FileMode) throws {
        let r: FileStream = try FileStream(a0, a1)
    }

    static func call251(_ a0: String, _ a1: FileMode) throws {
        let r: FileStream = try FileStream(a0, a1)
    }

    static func call252(_ a0: String) throws {
        let r: FileStream = try FileStream(a0, FileMode.open)
    }

    static func call253(_ a0: String) throws {
        let r: FileStream = try FileStream(a0, FileMode.openOrCreate)
    }

    static func call254(_ a0: String) throws {
        let r: FileStream = try FileStream(a0, FileMode.create)
    }

    static func call255(_ me: CSStream) {
        let r: Int = me.length
    }

    static func call256(_ me: MemoryStream) {
        let r: Int = me.length
    }

    static func call257(_ me: FileStream) {
        let r: Int = me.length
    }

    static func call258(_ me: CSStream) {
        let r: Int = me.position
    }

    static func call259(_ me: CSStream, _ v: Int) {
        me.position = v
    }

    static func call260(_ me: MemoryStream) {
        let r: Int = me.position
    }

    static func call261(_ me: MemoryStream, _ v: Int) {
        me.position = v
    }

    static func call262(_ me: FileStream) {
        let r: Int = me.position
    }

    static func call263(_ me: FileStream, _ v: Int) {
        me.position = v
    }

    static func call264(_ me: CSStream) {
        let r: Bool = me.canWrite
    }

    static func call265(_ me: CSStream) {
        let r: Bool = true
    }

    static func call266(_ me: CSStream, _ a0: inout [UInt8], _ a1: Int, _ a2: Int) throws {
        let r: Int = try me.read(&a0, a1, a2)
    }

    static func call267(_ me: CSStream, _ a0: [UInt8], _ a1: Int, _ a2: Int) throws {
        try me.write(a0, a1, a2)
    }

    static func call268(_ me: CSStream) throws {
        let r: Int = try me.readByte()
    }

    static func call269(_ me: CSStream, _ a0: UInt8) throws {
        try me.put([a0])
    }

    static func call270(_ me: CSStream, _ a0: CSStream) throws {
        try me.copy(to: a0)
    }

    static func call271(_ me: MemoryStream, _ a0: CSStream) throws {
        try a0.put(me.bytes)
    }

    static func call272(_ me: CSStream, _ a0: Int, _ a1: SeekOrigin) {
        let r: Int = me.seek(a0, a1)
    }

    static func call273(_ me: CSStream, _ a0: Int) throws {
        try me.setLength(a0)
    }

    static func call274(_ me: CSStream) {
        me.flush()
    }

    static func call275(_ me: CSStream) {
        me.close()
    }

    static func call276(_ me: CSStream) {
        me.close()
    }

    static func call277(_ a0: CSStream) throws {
        let r = try StreamReader(text: CS.rest(a0))
    }

    static func call278(_ a0: CSStream, _ a1: String.Encoding) throws {
        let r = try StreamReader(text: CS.rest(a0, a1))
    }

    static func call279(_ a0: String, _ a1: String.Encoding) throws {
        let r = try StreamReader(text: CS.readText(a0, a1))
    }

    static func call280(_ me: StreamReader) {
        let r: String = me.readToEnd()
    }

    static func call281(_ me: StreamReader) {
        me.close()
    }

    static func call282(_ me: StreamReader) async {
        let r: String = await me.readToEnd()
    }

    static func call283(_ a0: CSStream) {
        let r = CS.streamWriter(a0)
    }

    static func call284(_ a0: CSStream, _ a1: String.Encoding) {
        let r = CS.streamWriter(a0, a1)
    }

    static func call285(_ a0: String, _ a1: String.Encoding) throws {
        let r: [String] = try CS.lines(CS.readText(a0, a1))
    }

    static func call286(_ a0: String, _ a1: String.Encoding) throws {
        let r: [String] = try CS.lines(CS.readText(a0, a1))
    }

    static func call287(_ a0: String, _ a1: String, _ a2: String.Encoding) throws {
        try CS.writeText(a0, (CS.fileExists(a0) ? CS.readText(a0, a2) : "") + a1, a2)
    }

    static func call288(_ a: FileAttributes) {
    }

    static func call289(_ a0: String) throws {
        let r: FileAttributes = try CS.fileAttributes(a0)
    }

    static func call290(_ a0: String, _ a1: FileAttributes) throws {
        try CS.setFileAttributes(a0, a1)
    }

    static func call291(_ a0: String) {
        let r: Bool = CS.fileExtension(a0) != ""
    }

    static func call292(_ a0: String) {
        let r: String = a0.hasPrefix("/") ? "/" : ""
    }

    static func call293(_ a0: String, _ a1: String) throws {
        try CS.moveFolder(a0, a1)
    }

    static func call294(_ a0: String) throws {
        let r: [String] = try DirectoryInfo(a0).everything().map({ x in x.fullName })
    }

    static func call295(_ a: FileSystemInfo) {
    }

    static func call296(_ a: FileInfo) {
    }

    static func call297(_ a: DirectoryInfo) {
    }

    static func call298(_ a0: String) {
        let r = FileInfo(a0)
    }

    static func call299(_ a0: String) {
        let r = DirectoryInfo(a0)
    }

    static func call300(_ me: FileSystemInfo) {
        let r: String = me.fullName
    }

    static func call301(_ me: FileSystemInfo) {
        let r: String = me.name
    }

    static func call302(_ me: FileInfo) {
        let r: String = me.name
    }

    static func call303(_ me: DirectoryInfo) {
        let r: String = me.name
    }

    static func call304(_ me: FileSystemInfo) {
        let r: String = me.suffix
    }

    static func call305(_ me: FileSystemInfo) {
        let r: Bool = me.exists
    }

    static func call306(_ me: FileInfo) {
        let r: Bool = me.exists
    }

    static func call307(_ me: DirectoryInfo) {
        let r: Bool = me.exists
    }

    static func call308(_ me: FileSystemInfo) {
        let r: Date = me.lastWriteTime
    }

    static func call309(_ me: FileSystemInfo) {
        let r: Date = me.lastWriteTime
    }

    static func call310(_ me: FileSystemInfo) {
        let r: Date = me.creationTime
    }

    static func call311(_ me: FileSystemInfo) {
        let r: Date = me.creationTime
    }

    static func call312(_ me: FileSystemInfo) throws {
        let r: FileAttributes = try me.attributes()
    }

    static func call313(_ me: FileSystemInfo, _ v: FileAttributes) throws {
        try me.setAttributes(v)
    }

    static func call314(_ me: FileSystemInfo) throws {
        try me.delete()
    }

    static func call315(_ me: FileInfo) throws {
        try me.delete()
    }

    static func call316(_ me: DirectoryInfo) throws {
        try me.delete()
    }

    static func call317(_ me: FileSystemInfo) {
        let r: String = me.description
    }

    static func call318(_ me: FileSystemInfo) {
        CS.unused(me)
    }

    static func call319(_ me: FileInfo) throws {
        let r: Int = try me.length()
    }

    static func call320(_ me: FileInfo) {
        let r: String = me.directoryName
    }

    static func call321(_ me: FileInfo) {
        let r: DirectoryInfo = me.directory
    }

    static func call322(_ me: FileInfo) throws {
        let r: Bool = try me.isReadOnly()
    }

    static func call323(_ me: FileInfo, _ v: Bool) throws {
        try me.setReadOnly(v)
    }

    static func call324(_ me: FileInfo, _ a0: String) throws {
        let r: FileInfo = try me.copy(to: a0)
    }

    static func call325(_ me: FileInfo, _ a0: String, _ a1: Bool) throws {
        let r: FileInfo = try me.copy(to: a0, overwrite: a1)
    }

    static func call326(_ me: FileInfo, _ a0: String) throws {
        try me.move(to: a0)
    }

    static func call327(_ me: FileInfo) throws {
        let r: FileStream = try FileStream(me.fullName, FileMode.open)
    }

    static func call328(_ me: FileInfo) throws {
        let r: StreamReader = try StreamReader(me.fullName)
    }

    static func call329(_ me: DirectoryInfo) {
        let r: DirectoryInfo? = me.parent
    }

    static func call330(_ me: DirectoryInfo) throws {
        try me.create()
    }

    static func call331(_ me: DirectoryInfo, _ a0: String) throws {
        let r: DirectoryInfo = try me.subfolder(a0)
    }

    static func call332(_ me: DirectoryInfo, _ a0: Bool) throws {
        try me.delete(all: a0)
    }

    static func call333(_ me: DirectoryInfo) throws {
        let r: [FileInfo] = try me.files()
    }

    static func call334(_ me: DirectoryInfo) throws {
        let r: [FileInfo] = try me.files()
    }

    static func call335(_ me: DirectoryInfo, _ a0: String) throws {
        let r: [FileInfo] = try me.files(a0)
    }

    static func call336(_ me: DirectoryInfo, _ a0: String) throws {
        let r: [FileInfo] = try me.files(a0)
    }

    static func call337(_ me: DirectoryInfo, _ a0: String, _ a1: Bool) throws {
        let r: [FileInfo] = try me.files(a0, deep: a1)
    }

    static func call338(_ me: DirectoryInfo, _ a0: String, _ a1: Bool) throws {
        let r: [FileInfo] = try me.files(a0, deep: a1)
    }

    static func call339(_ me: DirectoryInfo) throws {
        let r: [DirectoryInfo] = try me.folders()
    }

    static func call340(_ me: DirectoryInfo) throws {
        let r: [DirectoryInfo] = try me.folders()
    }

    static func call341(_ me: DirectoryInfo) throws {
        let r: [FileSystemInfo] = try me.everything()
    }

    static func call342(_ me: DirectoryInfo) throws {
        let r: [FileSystemInfo] = try me.everything()
    }

    static func call343(_ a0: String) {
        let r: String = CS.htmlDecode(a0)
    }

    static func call344(_ a: HttpWebRequest) {
    }

    static func call345(_ a: HttpWebRequest) {
    }

    static func call346(_ a: HttpWebResponse) {
    }

    static func call347(_ a: HttpWebResponse) {
    }

    static func call348(_ a: WebException) {
    }

    static func call349(_ a: NameValueCollection) {
    }

    static func call350(_ a0: String) throws {
        let r: HttpWebRequest = try HttpWebRequest(CS.url(a0))
    }

    static func call351(_ a0: String) throws {
        let r: HttpWebRequest = try HttpWebRequest(CS.url(a0))
    }

    static func call352(_ a0: URL) {
        let r: HttpWebRequest = HttpWebRequest(a0)
    }

    static func call353(_ a0: URL) {
        let r: HttpWebRequest = HttpWebRequest(a0)
    }

    static func call354(_ me: HttpWebRequest) {
        let r: String = me.method
    }

    static func call355(_ me: HttpWebRequest, _ v: String) {
        me.method = v
    }

    static func call356(_ me: HttpWebRequest) {
        let r: String = me.method
    }

    static func call357(_ me: HttpWebRequest, _ v: String) {
        me.method = v
    }

    static func call358(_ me: HttpWebRequest) {
        let r: Int = me.timeout
    }

    static func call359(_ me: HttpWebRequest, _ v: Int) {
        me.timeout = v
    }

    static func call360(_ me: HttpWebRequest) {
        let r: Int = me.timeout
    }

    static func call361(_ me: HttpWebRequest, _ v: Int) {
        me.timeout = v
    }

    static func call362(_ me: HttpWebRequest) {
        let r: NameValueCollection = me.headers
    }

    static func call363(_ me: HttpWebRequest) {
        let r: NameValueCollection = me.headers
    }

    static func call364(_ me: HttpWebResponse) {
        let r: NameValueCollection = me.headers
    }

    static func call365(_ me: HttpWebResponse) {
        let r: NameValueCollection = me.headers
    }

    static func call366(_ me: HttpWebRequest) {
        let r: String = me.headers["Content-Type"] ?? ""
    }

    static func call367(_ me: HttpWebRequest, _ v: String) {
        me.headers["Content-Type"] = v
    }

    static func call368(_ me: HttpWebRequest) {
        let r: String = me.headers["Content-Type"] ?? ""
    }

    static func call369(_ me: HttpWebRequest, _ v: String) {
        me.headers["Content-Type"] = v
    }

    static func call370(_ me: HttpWebRequest) {
        let r: String = me.headers["User-Agent"] ?? ""
    }

    static func call371(_ me: HttpWebRequest, _ v: String) {
        me.headers["User-Agent"] = v
    }

    static func call372(_ me: HttpWebRequest) {
        let r: String = me.headers["Accept"] ?? ""
    }

    static func call373(_ me: HttpWebRequest, _ v: String) {
        me.headers["Accept"] = v
    }

    static func call374(_ me: HttpWebRequest) {
        let r: String = me.headers["Referer"] ?? ""
    }

    static func call375(_ me: HttpWebRequest, _ v: String) {
        me.headers["Referer"] = v
    }

    static func call376(_ me: HttpWebRequest) {
        let r: String = me.headers["Host"] ?? ""
    }

    static func call377(_ me: HttpWebRequest, _ v: String) {
        me.headers["Host"] = v
    }

    static func call378(_ me: HttpWebRequest) {
        let r: CSStream = me.requestStream()
    }

    static func call379(_ me: HttpWebRequest) {
        let r: CSStream = me.requestStream()
    }

    static func call380(_ me: HttpWebRequest) throws {
        let r: HttpWebResponse = try me.response()
    }

    static func call381(_ me: HttpWebRequest) throws {
        let r: HttpWebResponse = try me.response()
    }

    static func call382(_ me: HttpWebResponse) {
        let r: CSStream = me.stream()
    }

    static func call383(_ me: HttpWebResponse) {
        let r: CSStream = me.stream()
    }

    static func call384(_ me: HttpWebResponse) {
        let r: String = me.contentType
    }

    static func call385(_ me: HttpWebResponse) {
        let r: String = me.contentType
    }

    static func call386(_ me: HttpWebResponse) {
        let r: Int = me.contentLength
    }

    static func call387(_ me: HttpWebResponse) {
        let r: Int = me.contentLength
    }

    static func call388(_ me: HttpWebResponse) {
        let r: URL = me.address
    }

    static func call389(_ me: HttpWebResponse) {
        let r: URL = me.address
    }

    static func call390(_ me: HttpWebResponse) {
        let r: HttpStatusCode = me.statusCode
    }

    static func call391(_ me: HttpWebResponse) {
        let r: String = me.statusDescription
    }

    static func call392(_ me: HttpWebResponse) {
        me.close()
    }

    static func call393(_ me: HttpWebResponse) {
        me.close()
    }

    static func call394(_ me: HttpWebResponse) {
        me.close()
    }

    static func call395(_ me: WebException) {
        let r: HttpWebResponse? = me.response
    }

    static func call396(_ a0: String) {
        let r: NameValueCollection = CS.parseQuery(a0)
    }

    static func call397(_ a0: String) {
        let r: String = CS.urlEncode(a0).replacingOccurrences(of: "%20", with: "+")
    }

    static func call398(_ a0: String) {
        let r: String = CS.urlDecode(a0.replacingOccurrences(of: "+", with: " "))
    }

    static func call399(_ a0: String) {
        let r: String = CS.htmlEncode(a0)
    }

    static func call400(_ a0: String) {
        let r: String = CS.htmlDecode(a0)
    }

    static func call401(_ a: JsonSerializerOptions) {
    }

    static func call402() {
        let r = JsonSerializerOptions()
    }

    static func call403(_ me: JsonSerializerOptions, _ a0: String) throws {
        let r: Any? = try CS.jsonObject(a0)
    }

    static func call404(_ me: JsonSerializerOptions, _ a0: String) throws {
        let r: String = try CS.toJson(a0, nil)
    }

    static func call405(_ me: JsonSerializerOptions, _ a0: String) throws {
        let r: String = try CS.fromJson(a0, String.self, CS.with(JsonSerializerOptions(), { $0.propertyNameCaseInsensitive = true }))
    }

    static func call406(_ a: XmlNode) {
    }

    static func call407(_ a: XmlElement) {
    }

    static func call408(_ a: XmlDocument) {
    }

    static func call409(_ a: XmlText) {
    }

    static func call410(_ a: XmlCDataSection) {
    }

    static func call411(_ a: XmlAttribute) {
    }

    static func call412(_ a: [XmlNode]) {
    }

    static func call413(_ a: [XmlAttribute]) {
    }

    static func call414(_ a: [XmlAttribute]) {
    }

    static func call415(_ a: XmlException) {
    }

    static func call416() {
        let r = XmlDocument()
    }

    static func call417(_ me: XmlDocument, _ a0: String) throws {
        try me.loadXml(a0)
    }

    static func call418(_ me: XmlDocument, _ a0: String) throws {
        try me.load(CS.readBytes(a0))
    }

    static func call419(_ me: XmlDocument) {
        let r: XmlElement? = me.documentElement
    }

    static func call420(_ me: XmlDocument, _ a0: String) {
        let r: [XmlNode] = me.elements(a0)
    }

    static func call421(_ me: XmlElement, _ a0: String) {
        let r: [XmlNode] = me.elements(a0)
    }

    static func call422(_ me: XmlNode) {
        let r: String = me.name
    }

    static func call423(_ me: XmlNode) {
        let r: String = me.name
    }

    static func call424(_ me: XmlElement) {
        let r: String = me.name
    }

    static func call425(_ me: XmlAttribute) {
        let r: String = me.name
    }

    static func call426(_ me: XmlDocument) {
        let r: String = me.name
    }

    static func call427(_ me: XmlNode) {
        let r: String? = me.value
    }

    static func call428(_ me: XmlAttribute) {
        let r: String = me.value ?? ""
    }

    static func call429(_ me: XmlAttribute, _ v: String) {
        me.value = v
    }

    static func call430(_ me: XmlNode) {
        let r: String = me.innerText
    }

    static func call431(_ me: XmlNode, _ v: String) {
        me.innerText = v
    }

    static func call432(_ me: XmlElement) {
        let r: String = me.innerText
    }

    static func call433(_ me: XmlElement, _ v: String) {
        me.innerText = v
    }

    static func call434(_ me: XmlAttribute) {
        let r: String = me.innerText
    }

    static func call435(_ me: XmlAttribute, _ v: String) {
        me.innerText = v
    }

    static func call436(_ me: XmlDocument) {
        let r: String = me.innerText
    }

    static func call437(_ me: XmlDocument, _ v: String) {
        me.innerText = v
    }

    static func call438(_ me: XmlNode) {
        let r: String = me.innerXml
    }

    static func call439(_ me: XmlElement) {
        let r: String = me.innerXml
    }

    static func call440(_ me: XmlDocument) {
        let r: String = me.innerXml
    }

    static func call441(_ me: XmlNode) {
        let r: String = me.outerXml
    }

    static func call442(_ me: XmlNode) {
        let r: [XmlNode] = me.childNodes
    }

    static func call443(_ me: XmlNode) {
        let r: Bool = me.hasChildNodes
    }

    static func call444(_ me: XmlNode) {
        let r: XmlNode? = me.childNodes.first
    }

    static func call445(_ me: XmlNode) {
        let r: XmlNode? = me.childNodes.last
    }

    static func call446(_ me: XmlNode) {
        let r: XmlNode? = me.parentNode
    }

    static func call447(_ me: XmlAttribute) {
        let r: XmlNode? = me.parentNode
    }

    static func call448(_ me: XmlDocument) {
        let r: XmlNode? = me.parentNode
    }

    static func call449(_ me: XmlNode) {
        let r: [XmlAttribute]? = me.attributes
    }

    static func call450(_ me: XmlElement) {
        let r: [XmlAttribute]? = me.attributes
    }

    static func call451(_ me: XmlNode, _ a0: String) {
        let r: XmlElement? = me.child(a0)
    }

    static func call452(_ me: [XmlNode]) {
        let r: Int = me.count
    }

    static func call453(_ me: [XmlAttribute]) {
        let r: Int = me.count
    }

    static func call454(_ me: [XmlNode], _ a0: Int) {
        let r: XmlNode = me[a0]
    }

    static func call455(_ me: [XmlAttribute], _ a0: Int) {
        let r: XmlAttribute = me[a0]
    }

    static func call456(_ me: [XmlAttribute], _ a0: String) {
        let r: XmlAttribute? = me.first(where: { a in a.name == a0 })
    }

    static func call457(_ me: XmlElement, _ a0: String) {
        let r: String = me.attribute(a0)
    }

    static func call458(_ me: XmlElement, _ a0: String) {
        let r: Bool = me.hasAttribute(a0)
    }

    static func call459(_ me: XmlElement, _ a0: String, _ a1: String) {
        me.setAttribute(a0, a1)
    }

    static func call460(_ me: XmlElement, _ a0: String) {
        me.removeAttribute(a0)
    }

    static func call461(_ a: HashAlgorithm) {
    }

    static func call462(_ a: HashAlgorithm) {
    }

    static func call463(_ a: HashAlgorithm) {
    }

    static func call464(_ a: HashAlgorithm) {
    }

    static func call465(_ a: HashAlgorithm) {
    }

    static func call466(_ a: HashAlgorithm) {
    }

    static func call467() {
        let r: HashAlgorithm = HashAlgorithm.md5()
    }

    static func call468() {
        let r: HashAlgorithm = HashAlgorithm.sha1()
    }

    static func call469() {
        let r: HashAlgorithm = HashAlgorithm.sha256()
    }

    static func call470() {
        let r: HashAlgorithm = HashAlgorithm.sha512()
    }

    static func call471(_ a0: [UInt8]) {
        let r = HashAlgorithm.hmac256(a0)
    }

    static func call472(_ me: HashAlgorithm, _ a0: [UInt8]) {
        let r: [UInt8] = me.computeHash(a0)
    }

    static func call473(_ me: HashAlgorithm, _ a0: [UInt8], _ a1: Int, _ a2: Int) {
        let r: [UInt8] = me.computeHash(a0, a1, a2)
    }

    static func call474(_ me: HashAlgorithm, _ a0: CSStream) throws {
        let r: [UInt8] = try me.computeHash(a0)
    }

    static func call475(_ me: HashAlgorithm) {
        CS.unused(me)
    }

    static func call476(_ me: HashAlgorithm) {
        CS.unused(me)
    }

    static func call477(_ me: Aes) {
        CS.unused(me)
    }

    static func call478(_ me: Aes) {
        CS.unused(me)
    }

    static func call479(_ me: Rfc2898DeriveBytes) {
        CS.unused(me)
    }

    static func call480(_ me: CSRandomBytes) {
        CS.unused(me)
    }

    static func call481(_ a: CryptographicException) {
    }

    static func call482(_ a0: String) {
        let r = CryptographicException(a0)
    }

    static func call483(_ a: CSRandomBytes) {
    }

    static func call484(_ a: CSRandomBytes) {
    }

    static func call485() {
        let r: CSRandomBytes = CSRandomBytes()
    }

    static func call486() {
        let r = CSRandomBytes()
    }

    static func call487(_ me: CSRandomBytes, _ a0: inout [UInt8]) {
        me.fill(&a0)
    }

    static func call488(_ me: CSRandomBytes, _ a0: inout [UInt8]) {
        me.fill(&a0)
    }

    static func call489(_ a0: Int) {
        let r: [UInt8] = CS.randomBytes(a0)
    }

    static func call490(_ a: Aes) {
    }

    static func call491(_ a: Aes) {
    }

    static func call492(_ a: CSCipher) {
    }

    static func call493(_ a: CipherMode) {
    }

    static func call494(_ a: PaddingMode) {
    }

    static func call495() {
        let r: Aes = Aes()
    }

    static func call496(_ me: Aes) {
        let r: [UInt8] = me.key
    }

    static func call497(_ me: Aes, _ v: [UInt8]) {
        me.key = v
    }

    static func call498(_ me: Aes) {
        let r: [UInt8] = me.iv
    }

    static func call499(_ me: Aes, _ v: [UInt8]) {
        me.iv = v
    }

    static func call500(_ me: Aes) {
        let r: Int = me.keySize
    }

    static func call501(_ me: Aes, _ v: Int) {
        me.keySize = v
    }

    static func call502(_ me: Aes) {
        let r: CipherMode = me.mode
    }

    static func call503(_ me: Aes, _ v: CipherMode) {
        me.mode = v
    }

    static func call504(_ me: Aes) {
        let r: PaddingMode = me.padding
    }

    static func call505(_ me: Aes, _ v: PaddingMode) {
        me.padding = v
    }

    static func call506(_ me: Aes) {
        me.key = CS.randomBytes(me.key.count)
    }

    static func call507(_ me: Aes) {
        me.iv = CS.randomBytes(16)
    }

    static func call508(_ me: Aes) {
        let r: CSCipher = me.encryptor()
    }

    static func call509(_ me: Aes, _ a0: [UInt8], _ a1: [UInt8]) {
        let r: CSCipher = me.encryptor(a0, a1)
    }

    static func call510(_ me: Aes) {
        let r: CSCipher = me.decryptor()
    }

    static func call511(_ me: Aes, _ a0: [UInt8], _ a1: [UInt8]) {
        let r: CSCipher = me.decryptor(a0, a1)
    }

    static func call512(_ me: CSCipher, _ a0: [UInt8], _ a1: Int, _ a2: Int) throws {
        let r: [UInt8] = try me.transformFinalBlock(a0, a1, a2)
    }

    static func call513(_ a: HashAlgorithmName) {
    }

    static func call514() {
        let r: HashAlgorithmName = HashAlgorithmName.sha1
    }

    static func call515() {
        let r: HashAlgorithmName = HashAlgorithmName.sha256
    }

    static func call516() {
        let r: HashAlgorithmName = HashAlgorithmName.sha384
    }

    static func call517() {
        let r: HashAlgorithmName = HashAlgorithmName.sha512
    }

    static func call518(_ a: Rfc2898DeriveBytes) {
    }

    static func call519(_ a: Rfc2898DeriveBytes) {
    }

    static func call520(_ a0: String, _ a1: [UInt8], _ a2: Int) {
        let r = Rfc2898DeriveBytes(a0, a1, a2)
    }

    static func call521(_ a0: [UInt8], _ a1: [UInt8], _ a2: Int) {
        let r = Rfc2898DeriveBytes(a0, a1, a2)
    }

    static func call522(_ a0: String, _ a1: [UInt8], _ a2: Int, _ a3: HashAlgorithmName) {
        let r = Rfc2898DeriveBytes(a0, a1, a2, a3)
    }

    static func call523(_ a0: [UInt8], _ a1: [UInt8], _ a2: Int, _ a3: HashAlgorithmName) {
        let r = Rfc2898DeriveBytes(a0, a1, a2, a3)
    }

    static func call524(_ me: Rfc2898DeriveBytes, _ a0: Int) throws {
        let r: [UInt8] = try me.getBytes(a0)
    }

    static func call525(_ a0: String) {
        CSScreen.message(a0)
    }

    static func call526(_ a0: String, _ a1: String) {
        CSScreen.message(a0, a1)
    }

    static func call527(_ a: CSTimer) {
    }

    static func call528() {
        let r = CSTimer()
    }

    static func call529(_ me: CSTimer) {
        let r: TimeSpan = TimeSpan(Double(me.interval) / 1000)
    }

    static func call530(_ me: CSTimer, _ v: TimeSpan) {
        me.interval = Int(v.totalMilliseconds)
    }

    static func call531(_ me: CSTimer) {
        let r: Bool = me.enabled
    }

    static func call532(_ me: CSTimer, _ v: Bool) {
        me.enabled = v
    }

    static func call533(_ me: CSTimer) {
        me.start()
    }

    static func call534(_ me: CSTimer) {
        me.stop()
    }

    static func call535(_ me: CSTimer, _ h: @escaping EventHandler) {
        me.tick.append(h)
    }

    static func call536(_ me: [String]) {
        let r: Int = me.count
    }

    static func call537(_ me: [String]) {
        let r: Int = me.count
    }

    static func call538(_ me: [String], _ a0: Int) {
        let r: Int = CS.length(me, a0)
    }

    static func call539(_ a0: inout [String]) {
        CS.sort(&a0)
    }

    static func call540(_ a0: inout [String], _ a1: @escaping (String, String) -> Int) {
        CS.sort(&a0, by: a1)
    }

    static func call541(_ a0: [String], _ a1: String) {
        let r: Int = CS.place(a0, a1)
    }

    static func call542(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.first(where: a1)
    }

    static func call543(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = a0.filter(a1)
    }

    static func call544(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Int = a0.firstIndex(where: a1) ?? -1
    }

    static func call545(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.contains(where: a1)
    }

    static func call546(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.allSatisfy(a1)
    }

    static func call547(_ a0: [String], _ a1: @escaping (String) -> Void) {
        a0.forEach(a1)
    }

    static func call548(_ a0: [String], _ a1: @escaping (String) -> String) {
        let r: [String] = a0.map(a1)
    }

    static func call549() {
        let r = [String]()
    }

    static func call550(_ me: [String]) {
        let r: Any = me
    }

    static func call551() {
        let r = [String]()
    }

    static func call552() {
        let r = [String]()
    }

    static func call553(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call554(_ me: [String]) {
        let r: Int = me.count
    }

    static func call555(_ me: [String]) {
        let r: Int = me.count
    }

    static func call556(_ me: [String]) {
        let r: Int = me.count
    }

    static func call557(_ me: [String]) {
        let r: Int = me.capacity
    }

    static func call558(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call559(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call560(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call561(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call562(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call563(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call564(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call565(_ me: inout [String], _ a0: [String]) {
        me.append(contentsOf: a0)
    }

    static func call566(_ me: inout [String], _ a0: Int, _ a1: String) {
        me.insert(a1, at: a0)
    }

    static func call567(_ me: inout [String], _ a0: Int, _ a1: String) {
        me.insert(a1, at: a0)
    }

    static func call568(_ me: inout [String], _ a0: Int, _ a1: [String]) {
        me.insert(contentsOf: a1, at: a0)
    }

    static func call569(_ me: inout [String], _ a0: String) {
        CS.remove(&me, a0)
    }

    static func call570(_ me: inout [String], _ a0: String) {
        CS.remove(&me, a0)
    }

    static func call571(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call572(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call573(_ me: inout [String], _ a0: Int, _ a1: Int) {
        me.removeSubrange(a0..<(a0 + a1))
    }

    static func call574(_ me: inout [String], _ a0: @escaping (String) -> Bool) {
        CS.removeAll(&me, where: a0)
    }

    static func call575(_ me: inout [String]) {
        me.removeAll()
    }

    static func call576(_ me: inout [String]) {
        me.removeAll()
    }

    static func call577(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call578(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call579(_ me: [String], _ a0: String) {
        let r: Int = me.firstIndex(of: a0) ?? -1
    }

    static func call580(_ me: [String], _ a0: String) {
        let r: Int = me.firstIndex(of: a0) ?? -1
    }

    static func call581(_ me: [String], _ a0: String) {
        let r: Int = me.lastIndex(of: a0) ?? -1
    }

    static func call582(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: String? = me.first(where: a0)
    }

    static func call583(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: String? = me.last(where: a0)
    }

    static func call584(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: [String] = me.filter(a0)
    }

    static func call585(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Int = me.firstIndex(where: a0) ?? -1
    }

    static func call586(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Int = me.lastIndex(where: a0) ?? -1
    }

    static func call587(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Bool = me.contains(where: a0)
    }

    static func call588(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Bool = me.allSatisfy(a0)
    }

    static func call589(_ me: [String], _ a0: @escaping (String) -> Void) {
        me.forEach(a0)
    }

    static func call590(_ me: [String], _ a0: @escaping (String) -> String) {
        let r: [String] = me.map(a0)
    }

    static func call591(_ me: inout [String]) {
        CS.sort(&me)
    }

    static func call592(_ me: inout [String], _ a0: @escaping (String, String) -> Int) {
        CS.sort(&me, by: a0)
    }

    static func call593(_ me: inout [String]) {
        me.reverse()
    }

    static func call594(_ me: [String]) {
        let r: [String] = me
    }

    static func call595(_ me: [String], _ a0: Int, _ a1: Int) {
        let r: [String] = Array(me[a0..<(a0 + a1)])
    }

    static func call596(_ me: [String]) {
        let r: [String] = me
    }

    static func call597() {
        let r = [Int: String]()
    }

    static func call598() {
        let r = [Int: String]()
    }

    static func call599(_ a0: [Int: String]) {
        let r = a0
    }

    static func call600(_ me: [Int: String]) {
        let r: Int = me.count
    }

    static func call601(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call602(_ me: inout [Int: String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call603(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call604(_ me: inout [Int: String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call605(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call606(_ me: inout [Int: String], _ a0: Int, _ a1: String) throws {
        try CS.add(&me, a0, a1)
    }

    static func call607(_ me: inout [Int: String], _ a0: Int, _ a1: String) throws {
        try CS.add(&me, a0, a1)
    }

    static func call608(_ me: inout [Int: String], _ a0: Int, _ a1: String) {
        CS.tryAdd(&me, a0, a1)
    }

    static func call609(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call610(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call611(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call612(_ me: [Int: String], _ a0: String) {
        let r: Bool = me.values.contains(a0)
    }

    static func call613(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call614(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call615(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call616(_ a0: [Int: String], _ a1: Int) {
        let r: String? = a0[a1]
    }

    static func call617(_ a0: [Int: String], _ a1: Int, _ a2: String) {
        let r: String = a0[a1] ?? a2
    }

    static func call618(_ me: inout [Int: String], _ a0: Int) {
        let r: Bool = me.removeValue(forKey: a0) != nil
    }

    static func call619(_ me: inout [Int: String], _ a0: Int) {
        let r: Bool = me.removeValue(forKey: a0) != nil
    }

    static func call620(_ me: inout [Int: String]) {
        me.removeAll()
    }

    static func call621(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call622(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call623(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call624(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call625(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call626(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call627(_ a: [Int]) {
    }

    static func call628(_ a: [String]) {
    }

    static func call629(_ me: [Int]) {
        let r: Int = me.count
    }

    static func call630(_ me: [String]) {
        let r: Int = me.count
    }

    static func call631(_ me: (key: Int, value: String)) {
        let r: Int = me.key
    }

    static func call632(_ me: (key: Int, value: String)) {
        let r: String = me.value
    }

    static func call633(_ a0: Int, _ a1: String) {
        let r: (key: Int, value: String) = (key: a0, value: a1)
    }

    static func call634() {
        let r = Set<String>()
    }

    static func call635() {
        let r = Set<String>()
    }

    static func call636(_ a0: [String]) {
        let r = Set<String>(a0)
    }

    static func call637(_ me: Set<String>) {
        let r: Int = me.count
    }

    static func call638(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.insert(a0).inserted
    }

    static func call639(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.insert(a0).inserted
    }

    static func call640(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.remove(a0) != nil
    }

    static func call641(_ me: Set<String>, _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call642(_ me: inout Set<String>) {
        me.removeAll()
    }

    static func call643(_ me: inout Set<String>, _ a0: [String]) {
        me.formUnion(a0)
    }

    static func call644(_ me: inout Set<String>, _ a0: [String]) {
        me.formUnion(a0)
    }

    static func call645(_ me: inout Set<String>, _ a0: [String]) {
        me.formIntersection(a0)
    }

    static func call646(_ me: inout Set<String>, _ a0: [String]) {
        me.formIntersection(a0)
    }

    static func call647(_ me: inout Set<String>, _ a0: [String]) {
        me.subtract(a0)
    }

    static func call648(_ me: inout Set<String>, _ a0: [String]) {
        me.subtract(a0)
    }

    static func call649(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSubset(of: a0)
    }

    static func call650(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSubset(of: a0)
    }

    static func call651(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSuperset(of: a0)
    }

    static func call652(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSuperset(of: a0)
    }

    static func call653(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = !me.isDisjoint(with: a0)
    }

    static func call654(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = !me.isDisjoint(with: a0)
    }

    static func call655(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me == Set(a0)
    }

    static func call656(_ me: inout Set<String>, _ a0: @escaping (String) -> Bool) {
        CS.removeWhere(&me, a0)
    }

    static func call657() {
        let r = [String]()
    }

    static func call658() {
        let r = [String]()
    }

    static func call659() {
        let r = [String]()
    }

    static func call660() {
        let r = [String]()
    }

    static func call661(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call662(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call663(_ me: [String]) {
        let r: Int = me.count
    }

    static func call664(_ me: [String]) {
        let r: Int = me.count
    }

    static func call665(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call666(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call667(_ me: inout [String]) {
        me.removeFirst()
    }

    static func call668(_ me: [String]) {
        let r: String = me.first!
    }

    static func call669(_ me: inout [String]) {
        me.removeLast()
    }

    static func call670(_ me: [String]) {
        let r: String = me.last!
    }

    static func call671(_ me: inout [String]) {
        var a0: String? = nil
        let r: Bool = CS.tryTake(&me, &a0, first: true)
    }

    static func call672(_ me: inout [String]) {
        var a0: String? = nil
        let r: Bool = CS.tryTake(&me, &a0, first: false)
    }

    static func call673(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call674(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call675(_ me: inout [String]) {
        me.removeAll()
    }

    static func call676(_ me: inout [String]) {
        me.removeAll()
    }

    static func call677(_ me: [String]) {
        let r: [String] = me
    }

    static func call678(_ me: [String]) {
        let r: [String] = Array(me.reversed())
    }

    static func call679() {
        let r = [String]()
    }

    static func call680(_ me: [String]) {
        let r: Int = me.count
    }

    static func call681(_ me: [String]) {
        let r: Int = me.count
    }

    static func call682(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call683(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call684(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call685(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call686(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call687(_ me: inout [String]) {
        me.removeAll()
    }

    static func call688() {
        let r: Date = Date()
    }

    static func call689() {
        let r: Date = Date()
    }

    static func call690() {
        let r: Date = Date()
    }

    static func call691() {
        let r: Date = Date()
    }

    static func call692() {
        let r: Date = Calendar.current.startOfDay(for: Date())
    }

    static func call693() {
        let r: Date = Date.distantPast
    }

    static func call694() {
        let r: Date = Date.distantFuture
    }

    static func call695(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r = CS.date(a0, a1, a2)
    }

    static func call696(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int, _ a4: Int, _ a5: Int) {
        let r = CS.date(a0, a1, a2, a3, a4, a5)
    }

    static func call697(_ me: Date) {
        let r: Int = Calendar.current.component(.year, from: me)
    }

    static func call698(_ me: Date) {
        let r: Int = Calendar.current.component(.month, from: me)
    }

    static func call699(_ me: Date) {
        let r: Int = Calendar.current.component(.day, from: me)
    }

    static func call700(_ me: Date) {
        let r: Int = Calendar.current.component(.hour, from: me)
    }

    static func call701(_ me: Date) {
        let r: Int = Calendar.current.component(.minute, from: me)
    }

    static func call702(_ me: Date) {
        let r: Int = Calendar.current.component(.second, from: me)
    }

    static func call703(_ me: Date) {
        let r: Int = Calendar.current.component(.nanosecond, from: me) / 1_000_000
    }

    static func call704(_ me: Date) {
        let r: Int = Calendar.current.ordinality(of: .day, in: .year, for: me) ?? 1
    }

    static func call705(_ me: Date) {
        let r: DayOfWeek = DayOfWeek(rawValue: Calendar.current.component(.weekday, from: me) - 1)!
    }

    static func call706(_ me: Date) {
        let r: Date = Calendar.current.startOfDay(for: me)
    }

    static func call707(_ me: Date) {
        let r: TimeSpan = CS.difference(me, Calendar.current.startOfDay(for: me))
    }

    static func call708(_ me: Date, _ a0: Double) {
        let r: Date = CS.addDays(me, a0)
    }

    static func call709(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 * 3600)
    }

    static func call710(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 * 60)
    }

    static func call711(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0)
    }

    static func call712(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 / 1000)
    }

    static func call713(_ me: Date, _ a0: Int) {
        let r: Date = Calendar.current.date(byAdding: .month, value: a0, to: me)!
    }

    static func call714(_ me: Date, _ a0: Int) {
        let r: Date = Calendar.current.date(byAdding: .year, value: a0, to: me)!
    }

    static func call715(_ me: Date, _ a0: TimeSpan) {
        let r: Date = me.addingTimeInterval(a0.totalSeconds)
    }

    static func call716(_ me: Date, _ a0: Date) {
        let r: TimeSpan = CS.difference(me, a0)
    }

    static func call717(_ me: Date, _ a0: Date) {
        let r: Int = CS.order(me, a0)
    }

    static func call718(_ me: Date, _ a0: Date) {
        let r: Bool = me == a0
    }

    static func call719(_ me: Date, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call720(_ me: Date, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call721(_ me: Date) {
        let r: String = CS.format(me, "d")
    }

    static func call722(_ me: Date) {
        let r: String = CS.format(me, "D")
    }

    static func call723(_ me: Date) {
        let r: String = CS.format(me, "t")
    }

    static func call724(_ me: Date) {
        let r: String = CS.format(me, "T")
    }

    static func call725(_ me: Date) {
        let r: Date = me
    }

    static func call726(_ me: Date) {
        let r: Date = me
    }

    static func call727(_ a0: String) throws {
        let r: Date = try CS.parseDate(a0)
    }

    static func call728(_ a0: String) throws {
        let r: Date = try CS.parseDate(a0)
    }

    static func call729(_ a0: String, _ a1: String) throws {
        let r: Date = try CS.parseDate(a0, a1)
    }

    static func call730(_ a0: String) {
        var a1: Date = Date.distantPast
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call731(_ a0: Int, _ a1: Int) {
        let r: Int = CS.daysInMonth(a0, a1)
    }

    static func call732(_ a0: Int) {
        let r: Bool = CS.daysInMonth(a0, 2) == 29
    }

    static func call733(_ me: Date) {
        let r: Int = Int(me.timeIntervalSince1970.rounded(.down))
    }

    static func call734(_ me: Date) {
        let r: Int = Int((me.timeIntervalSince1970 * 1000).rounded(.down))
    }

    static func call735(_ a0: Int) {
        let r: Date = Date(timeIntervalSince1970: Double(a0))
    }

    static func call736(_ a0: Int) {
        let r: Date = Date(timeIntervalSince1970: Double(a0) / 1000)
    }

    static func call737(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r = TimeSpan(Double(a0 * 3600 + a1 * 60 + a2))
    }

    static func call738(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        let r = TimeSpan(Double(a0 * 86400 + a1 * 3600 + a2 * 60 + a3))
    }

    static func call739() {
        let r: TimeSpan = TimeSpan(0)
    }

    static func call740(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 86400)
    }

    static func call741(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 86400)
    }

    static func call742(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 3600)
    }

    static func call743(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 3600)
    }

    static func call744(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 60)
    }

    static func call745(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 60)
    }

    static func call746(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0)
    }

    static func call747(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0))
    }

    static func call748(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 / 1000)
    }

    static func call749(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) / 1000)
    }

    static func call750(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) / 1000)
    }

    static func call751(_ me: TimeSpan) {
        let r: Int = me.days
    }

    static func call752(_ me: TimeSpan) {
        let r: Int = me.hours
    }

    static func call753(_ me: TimeSpan) {
        let r: Int = me.minutes
    }

    static func call754(_ me: TimeSpan) {
        let r: Int = me.seconds
    }

    static func call755(_ me: TimeSpan) {
        let r: Int = me.milliseconds
    }

    static func call756(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 86400
    }

    static func call757(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 3600
    }

    static func call758(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 60
    }

    static func call759(_ me: TimeSpan) {
        let r: Double = me.totalSeconds
    }

    static func call760(_ me: TimeSpan) {
        let r: Double = me.totalMilliseconds
    }

    static func call761(_ me: TimeSpan, _ a0: TimeSpan) {
        let r: TimeSpan = CS.addTimes([a0])
    }

    static func call762(_ me: TimeSpan, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call763() {
        let r: Double = Double.pi
    }

    static func call764() {
        let r: Double = M_E
    }

    static func call765(_ a0: Int16) {
        let r: Int16 = Swift.abs(a0)
    }

    static func call766(_ a0: Decimal) {
        let r: Decimal = Swift.abs(a0)
    }

    static func call767(_ a0: UInt8, _ a1: UInt8) {
        let r: UInt8 = Swift.max(a0, a1)
    }

    static func call768(_ a0: UInt8, _ a1: UInt8) {
        let r: UInt8 = Swift.min(a0, a1)
    }

    static func call769(_ a0: UInt8, _ a1: UInt8, _ a2: UInt8) {
        let r: UInt8 = Swift.min(Swift.max(a0, a1), a2)
    }

    static func call770(_ a0: Double, _ a1: Double) {
        let r: Double = pow(a0, a1)
    }

    static func call771(_ a0: Double) {
        let r: Double = a0.squareRoot()
    }

    static func call772(_ a0: Double) {
        let r: Double = cbrt(a0)
    }

    static func call773(_ a0: Double) {
        let r: Double = a0.rounded(.down)
    }

    static func call774(_ a0: Double) {
        let r: Double = a0.rounded(.up)
    }

    static func call775(_ a0: Double) {
        let r: Double = a0.rounded(.towardZero)
    }

    static func call776(_ a0: Decimal) {
        let r: Decimal = CS.floor(a0)
    }

    static func call777(_ a0: Decimal) {
        let r: Decimal = -CS.floor(-a0)
    }

    static func call778(_ a0: Decimal) {
        let r: Decimal = CS.truncate(a0)
    }

    static func call779(_ a0: Double) {
        let r: Double = a0.rounded(.toNearestOrEven)
    }

    static func call780(_ a0: Double, _ a1: Int) {
        let r: Double = CS.round(a0, a1)
    }

    static func call781(_ a0: Double, _ a1: MidpointRounding) {
        let r: Double = CS.round(a0, 0, a1)
    }

    static func call782(_ a0: Double, _ a1: Int, _ a2: MidpointRounding) {
        let r: Double = CS.round(a0, a1, a2)
    }

    static func call783(_ a0: Decimal) {
        let r: Decimal = CS.round(a0, 0)
    }

    static func call784(_ a0: Decimal, _ a1: Int) {
        let r: Decimal = CS.round(a0, a1)
    }

    static func call785(_ a0: Decimal, _ a1: Int, _ a2: MidpointRounding) {
        let r: Decimal = CS.round(a0, a1, a2)
    }

    static func call786(_ a0: Decimal) {
        let r: Int = CS.order(a0, 0)
    }

    static func call787(_ a0: Double) {
        let r: Double = sin(a0)
    }

    static func call788(_ a0: Double) {
        let r: Double = cos(a0)
    }

    static func call789(_ a0: Double) {
        let r: Double = tan(a0)
    }

    static func call790(_ a0: Double) {
        let r: Double = asin(a0)
    }

    static func call791(_ a0: Double) {
        let r: Double = acos(a0)
    }

    static func call792(_ a0: Double) {
        let r: Double = atan(a0)
    }

    static func call793(_ a0: Double, _ a1: Double) {
        let r: Double = atan2(a0, a1)
    }

    static func call794(_ a0: Double) {
        let r: Double = exp(a0)
    }

    static func call795(_ a0: Double) {
        let r: Double = log(a0)
    }

    static func call796(_ a0: Double, _ a1: Double) {
        let r: Double = log(a0) / log(a1)
    }

    static func call797(_ a0: Double) {
        let r: Double = log10(a0)
    }

    static func call798(_ a0: Double) {
        let r: Double = log2(a0)
    }

    static func call799() {
        let r = CSRandom()
    }

    static func call800(_ a0: Int) {
        let r = CSRandom(a0)
    }

    static func call801() {
        let r: CSRandom = CSRandom()
    }

    static func call802(_ me: CSRandom) {
        let r: Int = me.next(0, Int(Int32.max))
    }

    static func call803(_ me: CSRandom, _ a0: Int) {
        let r: Int = me.next(0, a0)
    }

    static func call804(_ me: CSRandom, _ a0: Int, _ a1: Int) {
        let r: Int = me.next(a0, a1)
    }

    static func call805(_ me: CSRandom) {
        let r: Double = me.nextDouble()
    }

    static func call806() {
        let r: UUID = UUID()
    }

    static func call807() {
        let r: UUID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    }

    static func call808(_ me: UUID) {
        let r: String = me.uuidString.lowercased()
    }

    static func call809(_ me: UUID, _ a0: String) {
        let r: String = CS.guid(me, a0)
    }

    static func call810(_ a0: String) throws {
        let r: UUID = try CS.parseGuid(a0)
    }

    static func call811(_ me: DayOfWeek) {
        let r: String = me.description
    }

    static func call812(_ me: DayOfWeek, _ a0: DayOfWeek) {
        let r: Bool = CS.hasFlag(me, a0)
    }

    static func call813(_ a0: String) throws {
        let r: DayOfWeek = try CS.parseEnum(a0, DayOfWeek.self)
    }

    static func call814(_ a0: String, _ a1: Bool) throws {
        let r: DayOfWeek = try CS.parseEnum(a0, DayOfWeek.self, ignoreCase: a1)
    }

    static func call815(_ a0: String) {
        var a1: DayOfWeek = DayOfWeek.sunday
        let r: Bool = CS.tryParseEnum(a0, &a1)
    }

    static func call816(_ a0: String, _ a1: Bool) {
        var a2: DayOfWeek = DayOfWeek.sunday
        let r: Bool = CS.tryParseEnum(a0, &a2, ignoreCase: a1)
    }

    static func call817() {
        let r: [DayOfWeek] = Array(DayOfWeek.allCases)
    }

    static func call818() {
        let r: [String] = DayOfWeek.allCases.map({ x in x.description })
    }

    static func call819(_ a0: DayOfWeek) {
        let r: Bool = DayOfWeek.allCases.contains(a0)
    }

    static func call820() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call821() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call822() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call823(_ a0: String) {
        let r = Locale(identifier: a0)
    }

    static func call824(_ a0: String) {
        let r: Locale = Locale(identifier: a0)
    }

    static func call825(_ a: Stopwatch) {
    }

    static func call826() {
        let r = Stopwatch()
    }

    static func call827() {
        let r: Stopwatch = Stopwatch.startNew()
    }

    static func call828(_ me: Stopwatch) {
        me.start()
    }

    static func call829(_ me: Stopwatch) {
        me.stop()
    }

    static func call830(_ me: Stopwatch) {
        me.reset()
    }

    static func call831(_ me: Stopwatch) {
        me.restart()
    }

    static func call832(_ me: Stopwatch) {
        let r: TimeSpan = me.elapsed
    }

    static func call833(_ me: Stopwatch) {
        let r: Int = Int(me.elapsed.totalMilliseconds)
    }

    static func call834(_ me: Stopwatch) {
        let r: Bool = me.isRunning
    }

    static func call835(_ a0: [UInt8]) {
        let r: [UInt8] = Array(SHA256.hash(data: a0))
    }

    static func call836(_ a0: [UInt8]) {
        let r: [UInt8] = Array(SHA512.hash(data: a0))
    }

    static func call837(_ a0: [UInt8]) {
        let r: [UInt8] = Array(Insecure.SHA1.hash(data: a0))
    }

    static func call838(_ a0: [UInt8]) {
        let r: [UInt8] = Array(Insecure.MD5.hash(data: a0))
    }

    static func call839() {
        let r = Exception()
    }

    static func call840(_ a0: String) {
        let r = Exception(a0)
    }

    static func call841(_ a0: String, _ a1: Exception) {
        let r = Exception(a0, a1)
    }

    static func call842(_ me: Exception) {
        let r: String = me.message
    }

    static func call843(_ me: Exception) {
        let r: Exception? = me.innerException
    }

    static func call844(_ me: Exception) {
        let r: String = ""
    }

    static func call845(_ me: Exception) {
        let r: String = me.description
    }

    static func call846(_ me: Exception) {
        let r: Exception = me.baseException
    }

    static func call847() {
        let r = EventArgs()
    }

    static func call848() {
        let r: EventArgs = EventArgs.empty
    }

    static func call849(_ a: ArgumentException) {
    }

    static func call850() {
        let r = ArgumentException()
    }

    static func call851(_ a0: String) {
        let r = ArgumentException(a0)
    }

    static func call852(_ a0: String, _ a1: String) {
        let r = ArgumentException(a0, a1)
    }

    static func call853(_ a: ArgumentNullException) {
    }

    static func call854(_ a0: String) {
        let r = ArgumentNullException(a0)
    }

    static func call855(_ a0: String, _ a1: String) {
        let r = ArgumentNullException(a0, a1)
    }

    static func call856(_ a0: Any?) throws {
        try CS.notNull(a0, "a0!")
    }

    static func call857(_ a: ArgumentOutOfRangeException) {
    }

    static func call858(_ a0: String) {
        let r = ArgumentOutOfRangeException(a0)
    }

    static func call859(_ a0: String, _ a1: String) {
        let r = ArgumentOutOfRangeException(a0, a1)
    }

    static func call860(_ a: InvalidOperationException) {
    }

    static func call861() {
        let r = InvalidOperationException()
    }

    static func call862(_ a0: String) {
        let r = InvalidOperationException(a0)
    }

    static func call863(_ a0: String, _ a1: Exception) {
        let r = InvalidOperationException(a0, a1)
    }

    static func call864(_ a: FormatException) {
    }

    static func call865() {
        let r = FormatException()
    }

    static func call866(_ a0: String) {
        let r = FormatException(a0)
    }

    static func call867(_ a: NotImplementedException) {
    }

    static func call868() {
        let r = NotImplementedException()
    }

    static func call869(_ a0: String) {
        let r = NotImplementedException(a0)
    }

    static func call870(_ a: NotSupportedException) {
    }

    static func call871() {
        let r = NotSupportedException()
    }

    static func call872(_ a0: String) {
        let r = NotSupportedException(a0)
    }

    static func call873(_ a: TimeoutException) {
    }

    static func call874() {
        let r = TimeoutException()
    }

    static func call875(_ a0: String) {
        let r = TimeoutException(a0)
    }

    static func call876(_ a: OperationCanceledException) {
    }

    static func call877() {
        let r = OperationCanceledException()
    }

    static func call878(_ a: UnauthorizedAccessException) {
    }

    static func call879(_ a0: String) {
        let r = UnauthorizedAccessException(a0)
    }

    static func call880(_ a: ApplicationException) {
    }

    static func call881(_ a0: String) {
        let r = ApplicationException(a0)
    }

    static func call882(_ a: IndexOutOfRangeException) {
    }

    static func call883() {
        let r = IndexOutOfRangeException()
    }

    static func call884(_ a0: String) {
        let r = IndexOutOfRangeException(a0)
    }

    static func call885(_ a: NullReferenceException) {
    }

    static func call886(_ a0: String) {
        let r = NullReferenceException(a0)
    }

    static func call887(_ a: DivideByZeroException) {
    }

    static func call888() {
        let r = DivideByZeroException()
    }

    static func call889(_ a0: String) {
        let r = DivideByZeroException(a0)
    }

    static func call890(_ a: OverflowException) {
    }

    static func call891(_ a0: String) {
        let r = OverflowException(a0)
    }

    static func call892(_ a: InvalidCastException) {
    }

    static func call893() {
        let r = InvalidCastException()
    }

    static func call894(_ a0: String, _ a1: Exception) {
        let r = InvalidCastException(a0, a1)
    }

    static func call895(_ a: CSOtherException) {
    }

    static func call896(_ a: CSOtherException) {
    }

    static func call897(_ a: CSOtherException) {
    }

    static func call898(_ a0: String) {
        let r = CSOtherException(a0)
    }

    static func call899(_ a0: String) {
        let r = CSOtherException(a0)
    }

    static func call900(_ a1: String) {
        let r = CSOtherException(a1)
    }

    static func call901(_ a1: String) {
        let r = CSOtherException(a1)
    }

    static func call902(_ a0: String) {
        let r = InvalidCastException(a0)
    }

    static func call903(_ a: Exception) {
    }

    static func call904(_ a: Exception) {
    }

    static func call905(_ a: ObjectDisposedException) {
    }

    static func call906(_ a0: String) {
        let r = ObjectDisposedException(a0)
    }

    static func call907(_ a: KeyNotFoundException) {
    }

    static func call908() {
        let r = KeyNotFoundException()
    }

    static func call909(_ a0: String) {
        let r = KeyNotFoundException(a0)
    }

    static func call910(_ a: OperationCanceledException) {
    }

    static func call911(_ a: IOException) {
    }

    static func call912(_ a0: String) {
        let r = IOException(a0)
    }

    static func call913(_ a0: String, _ a1: Exception) {
        let r = IOException(a0, a1)
    }

    static func call914(_ a: FileNotFoundException) {
    }

    static func call915(_ a0: String) {
        let r = FileNotFoundException(a0)
    }

    static func call916(_ a0: String) {
        let r = FileNotFoundException(a0)
    }

    static func call917(_ a: DirectoryNotFoundException) {
    }

    static func call918(_ a0: String) {
        let r = DirectoryNotFoundException(a0)
    }

    static func call919(_ a: InvalidDataException) {
    }

    static func call920(_ a0: String) {
        let r = InvalidDataException(a0)
    }

    static func call921(_ a: HttpRequestException) {
    }

    static func call922(_ a0: String) {
        let r = HttpRequestException(a0)
    }

    static func call923(_ me: HttpRequestException) {
        let r: HttpStatusCode? = me.statusCode
    }

    static func call924(_ a: JsonException) {
    }

    static func call925(_ a0: String) {
        let r = JsonException(a0)
    }

    static func call926(_ a0: String) throws {
        let r: String = try CS.readText(a0)
    }

    static func call927(_ a0: String, _ a1: String.Encoding) throws {
        let r: String = try CS.readText(a0, a1)
    }

    static func call928(_ a0: String) async throws {
        let r: String = try await CS.later({ try CS.readText(a0) })
    }

    static func call929(_ a0: String) throws {
        let r: [String] = try CS.readLines(a0)
    }

    static func call930(_ a0: String) throws {
        let r: [String] = try CS.readLines(a0)
    }

    static func call931(_ a0: String) async throws {
        let r: [String] = try await CS.later({ try CS.readLines(a0) })
    }

    static func call932(_ a0: String) throws {
        let r: [UInt8] = try CS.readBytes(a0)
    }

    static func call933(_ a0: String, _ a1: String) throws {
        try CS.writeText(a0, a1)
    }

    static func call934(_ a0: String, _ a1: String, _ a2: String.Encoding) throws {
        try CS.writeText(a0, a1, a2)
    }

    static func call935(_ a0: String, _ a1: String) async throws {
        try await CS.later({ try CS.writeText(a0, a1) })
    }

    static func call936(_ a0: String, _ a1: [String]) throws {
        try CS.writeLines(a0, a1)
    }

    static func call937(_ a0: String, _ a1: [String]) throws {
        try CS.writeLines(a0, a1)
    }

    static func call938(_ a0: String, _ a1: [UInt8]) throws {
        try CS.writeBytes(a0, a1)
    }

    static func call939(_ a0: String, _ a1: String) throws {
        try CS.appendText(a0, a1)
    }

    static func call940(_ a0: String, _ a1: [String]) throws {
        try CS.appendText(a0, a1.map({ x in x + "\n" }).joined())
    }

    static func call941(_ a0: String) {
        let r: Bool = CS.fileExists(a0)
    }

    static func call942(_ a0: String) throws {
        try CS.deleteFile(a0)
    }

    static func call943(_ a0: String, _ a1: String) throws {
        try CS.copyFile(a0, a1)
    }

    static func call944(_ a0: String, _ a1: String, _ a2: Bool) throws {
        try CS.copyFile(a0, a1, overwrite: a2)
    }

    static func call945(_ a0: String, _ a1: String) throws {
        try CS.moveFile(a0, a1)
    }

    static func call946(_ a0: String, _ a1: String, _ a2: Bool) throws {
        try CS.moveFile(a0, a1, overwrite: a2)
    }

    static func call947(_ a0: String) throws {
        let r: Date = try CS.fileDate(a0)
    }

    static func call948(_ a0: String) throws {
        let r: StreamReader = try StreamReader(a0)
    }

    static func call949(_ a0: String) throws {
        let r: StreamWriter = try StreamWriter(a0)
    }

    static func call950(_ a0: String) throws {
        let r: StreamWriter = try StreamWriter(a0, true)
    }

    static func call951(_ a0: String) {
        let r: Bool = CS.folderExists(a0)
    }

    static func call952(_ a0: String) throws {
        try CS.createFolder(a0)
    }

    static func call953(_ a0: String) throws {
        try CS.deleteFolder(a0, false)
    }

    static func call954(_ a0: String, _ a1: Bool) throws {
        try CS.deleteFolder(a0, a1)
    }

    static func call955(_ a0: String) throws {
        let r: [String] = try CS.files(a0)
    }

    static func call956(_ a0: String) throws {
        let r: [String] = try CS.files(a0)
    }

    static func call957(_ a0: String, _ a1: String) throws {
        let r: [String] = try CS.files(a0, a1)
    }

    static func call958(_ a0: String, _ a1: String) throws {
        let r: [String] = try CS.files(a0, a1)
    }

    static func call959(_ a0: String, _ a1: String, _ a2: Bool) throws {
        let r: [String] = try CS.files(a0, a1, deep: a2)
    }

    static func call960(_ a0: String, _ a1: String, _ a2: Bool) throws {
        let r: [String] = try CS.files(a0, a1, deep: a2)
    }

    static func call961(_ a0: String) throws {
        let r: [String] = try CS.folders(a0)
    }

    static func call962(_ a0: String) throws {
        let r: [String] = try CS.folders(a0)
    }

    static func call963() {
        let r: Bool = true
    }

    static func call964() {
        let r: Bool = false
    }

    static func call965(_ a: Bool) {
    }

    static func call966() {
        let r: String = FileManager.default.currentDirectoryPath
    }

    static func call967(_ a0: String, _ a1: String) {
        let r: String = CS.path([a0, a1])
    }

    static func call968(_ a0: String, _ a1: String, _ a2: String) {
        let r: String = CS.path([a0, a1, a2])
    }

    static func call969(_ a0: [String]) {
        let r: String = CS.path(a0)
    }

    static func call970(_ a0: String) {
        let r: String = (a0 as NSString).lastPathComponent
    }

    static func call971(_ a0: String) {
        let r: String = ((a0 as NSString).lastPathComponent as NSString).deletingPathExtension
    }

    static func call972(_ a0: String) {
        let r: String = CS.fileExtension(a0)
    }

    static func call973(_ a0: String) {
        let r: String = (a0 as NSString).deletingLastPathComponent
    }

    static func call974(_ a0: String, _ a1: String) {
        let r: String = CS.changeExtension(a0, a1)
    }

    static func call975(_ a0: String) {
        let r: String = URL(fileURLWithPath: a0).standardizedFileURL.path
    }

    static func call976() {
        let r: String = NSTemporaryDirectory()
    }

    static func call977() {
        let r: String = CS.tempFile()
    }

    static func call978() {
        let r: String = UUID().uuidString.prefix(8) + ".tmp"
    }

    static func call979(_ a0: String) {
        let r: Bool = a0.hasPrefix("/")
    }

    static func call980() {
        let r: Unicode.Scalar = ("/" as Unicode.Scalar)
    }

    static func call981() {
        let r: [Unicode.Scalar] = (["/", ":", "\0"] as [Unicode.Scalar])
    }

    static func call982(_ a: StreamReader) {
    }

    static func call983(_ a: StreamReader) {
    }

    static func call984(_ a0: String) throws {
        let r = try StreamReader(a0)
    }

    static func call985(_ me: StreamReader) {
        let r: String? = me.readLine()
    }

    static func call986(_ me: StreamReader) {
        let r: String = me.readToEnd()
    }

    static func call987(_ me: StreamReader) {
        let r: Bool = me.endOfStream
    }

    static func call988(_ me: StreamReader) {
        me.close()
    }

    static func call989(_ me: StreamReader) {
        me.close()
    }

    static func call990(_ me: StreamReader) {
        let r: String? = me.readLine()
    }

    static func call991(_ a: StreamWriter) {
    }

    static func call992(_ a: StreamWriter) {
    }

    static func call993(_ a0: String) throws {
        let r = try StreamWriter(a0)
    }

    static func call994(_ a0: String, _ a1: Bool) throws {
        let r = try StreamWriter(a0, a1)
    }

    static func call995(_ me: StreamWriter, _ a0: Unicode.Scalar) {
        me.write(String(a0))
    }

    static func call996(_ me: StreamWriter) {
        me.write("\n")
    }

    static func call997(_ me: StreamWriter, _ a0: Unicode.Scalar) {
        me.write(String(a0) + "\n")
    }

    static func call998(_ me: StreamWriter) {
        me.flush()
    }

    static func call999(_ me: StreamWriter) {
        me.flush()
    }

    static func call1000(_ me: StreamWriter) {
        me.close()
    }

    static func call1001(_ me: StreamWriter) {
        me.close()
    }

    static func call1002(_ me: StreamWriter) {
        me.close()
    }

    static func call1003() {
        let r: String = "\n"
    }

    static func call1004(_ a0: SpecialFolder) {
        let r: String = CS.folder(a0)
    }

    static func call1005() {
        let r: String = FileManager.default.currentDirectoryPath
    }

    static func call1006(_ me: Void) {
        let r: String = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
    }

    static func call1007() {
        let r: String = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
    }

    static func call1008() {
        let r: Void = ()
    }

    static func call1009(_ a: Void) {
    }

    static func call1010() {
        let r: Int = Int(ProcessInfo.processInfo.systemUptime * 1000)
    }

    static func call1011() {
        let r: Int = Int(ProcessInfo.processInfo.systemUptime * 1000)
    }

    static func call1012() {
        let r: Int = ProcessInfo.processInfo.processorCount
    }

    static func call1013(_ a: CSForm) {
    }

    static func call1014(_ a: CSControl) {
    }

    static func call1015(_ a: CSControl) {
    }

    static func call1016(_ a: CSControl) {
    }

    static func call1017(_ a: CSLabel) {
    }

    static func call1018(_ a: CSTextBox) {
    }

    static func call1019(_ a: CSTextBox) {
    }

    static func call1020(_ a: CSButton) {
    }

    static func call1021(_ a: CSButton) {
    }

    static func call1022(_ a: CSCheckBox) {
    }

    static func call1023(_ a: CSRadioButton) {
    }

    static func call1024(_ a: CSComboBox) {
    }

    static func call1025(_ a: CSListBox) {
    }

    static func call1026(_ a: CSListBox) {
    }

    static func call1027(_ a: CSNumeric) {
    }

    static func call1028(_ a: CSSlider) {
    }

    static func call1029(_ a: CSProgress) {
    }

    static func call1030(_ a: CSDatePicker) {
    }

    static func call1031(_ a: CSPanel) {
    }

    static func call1032(_ a: CSPanel) {
    }

    static func call1033(_ a: CSPanel) {
    }

    static func call1034(_ a: CSTimer) {
    }

    static func call1035(_ a: CSControls) {
    }

    static func call1036(_ a: CSListItems) {
    }

    static func call1037(_ a: CSListItems) {
    }

    static func call1038(_ a: KeyEventArgs) {
    }

    static func call1039(_ me: KeyEventArgs) {
        let r: Keys = me.keyCode
    }

    static func call1040(_ me: KeyEventArgs) {
        let r: Keys = me.keyCode
    }

    static func call1041(_ me: KeyEventArgs) {
        let r: Bool = me.handled
    }

    static func call1042(_ me: KeyEventArgs, _ v: Bool) {
        me.handled = v
    }

    static func call1043(_ me: KeyEventArgs) {
        let r: Bool = me.suppressKeyPress
    }

    static func call1044(_ me: KeyEventArgs, _ v: Bool) {
        me.suppressKeyPress = v
    }

    static func call1045(_ a: Keys) {
    }

    static func call1046(_ a: @escaping (Any?, KeyEventArgs) throws -> Void) {
    }

    static func call1047(_ me: CSListBox) {
        let r: String = me.displayMember
    }

    static func call1048(_ me: CSListBox, _ v: String) {
        me.displayMember = v
    }

    static func call1049(_ me: CSButton) {
        let r: DialogResult = me.dialogResult
    }

    static func call1050(_ me: CSButton, _ v: DialogResult) {
        me.dialogResult = v
    }

    static func call1051(_ a: DialogResult) {
    }

    static func call1052(_ a: MessageBoxButtons) {
    }

    static func call1053(_ a: MessageBoxIcon) {
    }

    static func call1054(_ a0: CSForm) {
        CSScreen.run(a0)
    }

    static func call1055() {
        CS.unused(nil)
    }

    static func call1056() {
        CS.unused(nil)
    }

    static func call1057() {
        CS.unused(nil)
    }

    static func call1058() {
        let r: Bool = true
    }

    static func call1059() {
        let r: String = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
    }

    static func call1060(_ a0: String) {
        CSScreen.message(a0)
    }

    static func call1061(_ a0: String, _ a1: String) {
        CSScreen.message(a0, a1)
    }

    static func call1062(_ a0: String, _ a1: String, _ a2: MessageBoxButtons) throws {
        try CSScreen.message(a0, a1, a2)
    }

    static func call1063(_ a0: String, _ a1: String, _ a2: MessageBoxButtons) throws {
        try CSScreen.message(a0, a1, a2)
    }

    static func call1064() {
        let r = CSControl()
    }

    static func call1065(_ me: CSControl) {
        let r: String = me.text
    }

    static func call1066(_ me: CSControl, _ v: String) {
        me.text = v
    }

    static func call1067(_ me: CSForm) {
        let r: String = me.text
    }

    static func call1068(_ me: CSForm, _ v: String) {
        me.text = v
    }

    static func call1069(_ me: CSControl) {
        let r: String = me.name
    }

    static func call1070(_ me: CSControl, _ v: String) {
        me.name = v
    }

    static func call1071(_ me: CSControl) {
        let r: Bool = me.visible
    }

    static func call1072(_ me: CSControl, _ v: Bool) {
        me.visible = v
    }

    static func call1073(_ me: CSControl) {
        let r: Bool = me.enabled
    }

    static func call1074(_ me: CSControl, _ v: Bool) {
        me.enabled = v
    }

    static func call1075(_ me: CSControl) {
        let r: Any? = me.tag
    }

    static func call1076(_ me: CSControl, _ v: Any?) {
        me.tag = v
    }

    static func call1077(_ me: CSControl) {
        let r: Int = me.top
    }

    static func call1078(_ me: CSControl, _ v: Int) {
        me.top = v
    }

    static func call1079(_ me: CSControl) {
        let r: Int = me.left
    }

    static func call1080(_ me: CSControl, _ v: Int) {
        me.left = v
    }

    static func call1081(_ me: CSControl) {
        let r: Int = me.width
    }

    static func call1082(_ me: CSControl, _ v: Int) {
        me.width = v
    }

    static func call1083(_ me: CSControl) {
        let r: Int = me.height
    }

    static func call1084(_ me: CSControl, _ v: Int) {
        me.height = v
    }

    static func call1085(_ me: CSControl) {
        let r: CSPoint = me.location
    }

    static func call1086(_ me: CSControl, _ v: CSPoint) {
        me.location = v
    }

    static func call1087(_ me: CSControl) {
        let r: CSSize = me.size
    }

    static func call1088(_ me: CSControl, _ v: CSSize) {
        me.size = v
    }

    static func call1089(_ me: CSForm) {
        let r: CSSize = me.size
    }

    static func call1090(_ me: CSForm, _ v: CSSize) {
        me.size = v
    }

    static func call1091(_ me: CSForm) {
        let r: CSSize = me.size
    }

    static func call1092(_ me: CSForm, _ v: CSSize) {
        me.size = v
    }

    static func call1093(_ me: CSControl) {
        let r: CSSize = me.size
    }

    static func call1094(_ me: CSControl, _ v: CSSize) {
        me.size = v
    }

    static func call1095(_ me: CSControl, _ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        me.setBounds(a0, a1, a2, a3)
    }

    static func call1096(_ me: CSControl) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call1097(_ me: CSControl, _ v: CSColor) {
        me.backColor = v
    }

    static func call1098(_ me: CSForm) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call1099(_ me: CSForm, _ v: CSColor) {
        me.backColor = v
    }

    static func call1100(_ me: CSButton) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call1101(_ me: CSButton, _ v: CSColor) {
        me.backColor = v
    }

    static func call1102(_ me: CSTextBox) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call1103(_ me: CSTextBox, _ v: CSColor) {
        me.backColor = v
    }

    static func call1104(_ me: CSControl) {
        let r: CSColor = me.foreColor ?? CSColor(0, 0, 0)
    }

    static func call1105(_ me: CSControl, _ v: CSColor) {
        me.foreColor = v
    }

    static func call1106(_ me: CSTextBox) {
        let r: CSColor = me.foreColor ?? CSColor(0, 0, 0)
    }

    static func call1107(_ me: CSTextBox, _ v: CSColor) {
        me.foreColor = v
    }

    static func call1108(_ me: CSControl) {
        let r: CSFont = me.font ?? CSFont("Segoe UI", 9)
    }

    static func call1109(_ me: CSControl, _ v: CSFont) {
        me.font = v
    }

    static func call1110(_ me: CSControl) {
        let r: CSControls = me.controls
    }

    static func call1111(_ me: CSControl) {
        me.show()
    }

    static func call1112(_ me: CSControl) {
        me.hide()
    }

    static func call1113(_ me: CSControl) {
        me.focus()
    }

    static func call1114(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1115(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1116(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1117(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1118(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1119(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1120(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1121(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1122(_ me: CSControl) {
        CS.unused(me)
    }

    static func call1123(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Anchor = default(global::System.Windows.Forms.AnchorStyles)
    }

    static func call1124(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Dock = default(global::System.Windows.Forms.DockStyle)
    }

    static func call1125(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call1126(_ me: CSLabel) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call1127(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call1128(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Margin = default(global::System.Windows.Forms.Padding)
    }

    static func call1129(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Padding = default(global::System.Windows.Forms.Padding)
    }

    static func call1130(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.TabIndex = default(int)
    }

    static func call1131(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.TabStop = default(bool)
    }

    static func call1132(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Cursor = default(global::System.Windows.Forms.Cursor)
    }

    static func call1133(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.UseVisualStyleBackColor = default(bool)
    }

    static func call1134(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.FlatStyle = default(global::System.Windows.Forms.FlatStyle)
    }

    static func call1135(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.TextAlign = default(global::System.Drawing.ContentAlignment)
    }

    static func call1136(_ me: CSLabel) {
        // Left out, it has no meaning on an iPhone: me.TextAlign = default(global::System.Drawing.ContentAlignment)
    }

    static func call1137(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.StartPosition = default(global::System.Windows.Forms.FormStartPosition)
    }

    static func call1138(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.FormBorderStyle = default(global::System.Windows.Forms.FormBorderStyle)
    }

    static func call1139(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MaximizeBox = default(bool)
    }

    static func call1140(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MinimizeBox = default(bool)
    }

    static func call1141(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MinimumSize = default(global::System.Drawing.Size)
    }

    static func call1142(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MaximumSize = default(global::System.Drawing.Size)
    }

    static func call1143(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.AcceptButton = default(global::System.Windows.Forms.IButtonControl)
    }

    static func call1144(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.CancelButton = default(global::System.Windows.Forms.IButtonControl)
    }

    static func call1145(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.KeyPreview = default(bool)
    }

    static func call1146(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.TopMost = default(bool)
    }

    static func call1147(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.ShowInTaskbar = default(bool)
    }

    static func call1148(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.WindowState = default(global::System.Windows.Forms.FormWindowState)
    }

    static func call1149(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.Icon = default(global::System.Drawing.Icon)
    }

    static func call1150(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScaleMode = default(global::System.Windows.Forms.AutoScaleMode)
    }

    static func call1151(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScaleDimensions = default(global::System.Drawing.SizeF)
    }

    static func call1152(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScroll = default(bool)
    }

    static func call1153(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.AutoScroll = default(bool)
    }

    static func call1154(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.BorderStyle = default(global::System.Windows.Forms.BorderStyle)
    }

    static func call1155(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.ScrollBars = default(global::System.Windows.Forms.ScrollBars)
    }

    static func call1156(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.WordWrap = default(bool)
    }

    static func call1157(_ me: CSComboBox) {
        // Left out, it has no meaning on an iPhone: me.DropDownStyle = default(global::System.Windows.Forms.ComboBoxStyle)
    }

    static func call1158(_ me: CSListBox) {
        // Left out, it has no meaning on an iPhone: me.FormattingEnabled = default(bool)
    }

    static func call1159(_ me: CSProgress) {
        // Left out, it has no meaning on an iPhone: me.MarqueeAnimationSpeed = default(int)
    }

    static func call1160(_ me: CSListBox) {
        // Left out, it has no meaning on an iPhone: me.IntegralHeight = default(bool)
    }

    static func call1161(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.UseWaitCursor = default(bool)
    }

    static func call1162(_ me: CSSlider) {
        // Left out, it has no meaning on an iPhone: me.TickFrequency = default(int)
    }

    static func call1163(_ me: CSDatePicker) {
        // Left out, it has no meaning on an iPhone: me.Format = default(global::System.Windows.Forms.DateTimePickerFormat)
    }

    static func call1164() {
        let r = CSForm()
    }

    static func call1165(_ me: CSForm) {
        me.show()
    }

    static func call1166(_ me: CSForm) {
        CSScreen.dialog(me)
    }

    static func call1167(_ me: CSForm) {
        CSScreen.close(me)
    }

    static func call1168(_ me: CSForm) {
        let r: DialogResult = me.dialogResult
    }

    static func call1169(_ me: CSForm, _ v: DialogResult) {
        me.dialogResult = v
    }

    static func call1170(_ me: CSControls, _ a0: CSControl) {
        me.add(a0)
    }

    static func call1171(_ me: CSControls, _ a0: [CSControl]) {
        me.addRange(a0)
    }

    static func call1172(_ me: CSControls, _ a0: CSControl) {
        me.remove(a0)
    }

    static func call1173(_ me: CSControls) {
        me.clear()
    }

    static func call1174(_ me: CSControls, _ a0: Int) {
        let r: CSControl = me[a0]
    }

    static func call1175() {
        let r = CSLabel()
    }

    static func call1176() {
        let r = CSButton()
    }

    static func call1177() {
        let r = CSPanel()
    }

    static func call1178() {
        let r = CSPanel()
    }

    static func call1179() {
        let r = CSPanel()
    }

    static func call1180() {
        let r = CSTextBox()
    }

    static func call1181(_ me: CSTextBox) {
        let r: Bool = me.multiline
    }

    static func call1182(_ me: CSTextBox, _ v: Bool) {
        me.multiline = v
    }

    static func call1183(_ me: CSTextBox) {
        let r: Bool = me.multiline
    }

    static func call1184(_ me: CSTextBox, _ v: Bool) {
        me.multiline = v
    }

    static func call1185(_ me: CSTextBox) {
        let r: Bool = me.readOnly
    }

    static func call1186(_ me: CSTextBox, _ v: Bool) {
        me.readOnly = v
    }

    static func call1187(_ me: CSTextBox) {
        let r: Unicode.Scalar = me.passwordChar
    }

    static func call1188(_ me: CSTextBox, _ v: Unicode.Scalar) {
        me.passwordChar = v
    }

    static func call1189(_ me: CSTextBox) {
        let r: Bool = me.password
    }

    static func call1190(_ me: CSTextBox, _ v: Bool) {
        me.password = v
    }

    static func call1191(_ me: CSTextBox) {
        let r: String = me.placeholder
    }

    static func call1192(_ me: CSTextBox, _ v: String) {
        me.placeholder = v
    }

    static func call1193(_ me: CSTextBox) {
        let r: Int = me.maxLength
    }

    static func call1194(_ me: CSTextBox, _ v: Int) {
        me.maxLength = v
    }

    static func call1195(_ me: CSTextBox) {
        me.clear()
    }

    static func call1196(_ me: CSTextBox, _ a0: String) {
        me.appendText(a0)
    }

    static func call1197(_ me: CSTextBox) {
        let r: [String] = CS.lines(me.text)
    }

    static func call1198(_ me: CSTextBox) {
        CS.unused(me)
    }

    static func call1199() {
        let r = CSCheckBox()
    }

    static func call1200(_ me: CSCheckBox) {
        let r: Bool = me.checked
    }

    static func call1201(_ me: CSCheckBox, _ v: Bool) {
        me.checked = v
    }

    static func call1202() {
        let r = CSRadioButton()
    }

    static func call1203(_ me: CSRadioButton) {
        let r: Bool = me.checked
    }

    static func call1204(_ me: CSRadioButton, _ v: Bool) {
        me.checked = v
    }

    static func call1205() {
        let r = CSComboBox()
    }

    static func call1206() {
        let r = CSListBox()
    }

    static func call1207(_ me: CSComboBox) {
        let r: CSListItems = me.items
    }

    static func call1208(_ me: CSListBox) {
        let r: CSListItems = me.items
    }

    static func call1209(_ me: CSComboBox) {
        let r: Int = me.selectedIndex
    }

    static func call1210(_ me: CSComboBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call1211(_ me: CSListBox) {
        let r: Int = me.selectedIndex
    }

    static func call1212(_ me: CSListBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call1213(_ me: CSListBox) {
        let r: Int = me.selectedIndex
    }

    static func call1214(_ me: CSListBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call1215(_ me: CSComboBox) {
        let r: Any? = me.selectedItem
    }

    static func call1216(_ me: CSComboBox, _ v: Any?) {
        me.selectedItem = v
    }

    static func call1217(_ me: CSListBox) {
        let r: Any? = me.selectedItem
    }

    static func call1218(_ me: CSListBox, _ v: Any?) {
        me.selectedItem = v
    }

    static func call1219(_ me: CSListItems, _ a0: Any?) {
        me.add(a0)
    }

    static func call1220(_ me: CSListItems, _ a0: Any?) {
        me.add(a0)
    }

    static func call1221(_ me: CSListItems, _ a0: [Any]) {
        me.addRange(a0)
    }

    static func call1222(_ me: CSListItems, _ a0: [Any]) {
        me.addRange(a0)
    }

    static func call1223(_ me: CSListItems) {
        me.clear()
    }

    static func call1224(_ me: CSListItems) {
        me.clear()
    }

    static func call1225(_ me: CSListItems, _ a0: Any?) {
        me.remove(a0)
    }

    static func call1226(_ me: CSListItems, _ a0: Any?) {
        me.remove(a0)
    }

    static func call1227(_ me: CSListItems, _ a0: Int) {
        me.removeAt(a0)
    }

    static func call1228(_ me: CSListItems, _ a0: Int) {
        me.removeAt(a0)
    }

    static func call1229(_ me: CSListItems) {
        let r: Int = me.count
    }

    static func call1230(_ me: CSListItems) {
        let r: Int = me.count
    }

    static func call1231(_ me: CSListItems, _ a0: Any?) {
        let r: Bool = me.contains(a0)
    }

    static func call1232(_ me: CSListItems, _ a0: Any?) {
        let r: Bool = me.contains(a0)
    }

    static func call1233(_ me: CSListItems, _ a0: Int) {
        let r: Any = me[a0]
    }

    static func call1234(_ me: CSListItems, _ a0: Int) {
        let r: Any = me[a0]
    }

    static func call1235() {
        let r = CSNumeric()
    }

    static func call1236(_ me: CSNumeric) {
        let r: Decimal = me.value
    }

    static func call1237(_ me: CSNumeric, _ v: Decimal) {
        me.value = v
    }

    static func call1238(_ me: CSNumeric) {
        let r: Decimal = me.minimum
    }

    static func call1239(_ me: CSNumeric, _ v: Decimal) {
        me.minimum = v
    }

    static func call1240(_ me: CSNumeric) {
        let r: Decimal = me.maximum
    }

    static func call1241(_ me: CSNumeric, _ v: Decimal) {
        me.maximum = v
    }

    static func call1242(_ me: CSNumeric) {
        let r: Decimal = me.increment
    }

    static func call1243(_ me: CSNumeric, _ v: Decimal) {
        me.increment = v
    }

    static func call1244() {
        let r = CSSlider()
    }

    static func call1245() {
        let r = CSProgress()
    }

    static func call1246(_ me: CSSlider) {
        let r: Int = me.value
    }

    static func call1247(_ me: CSSlider, _ v: Int) {
        me.value = v
    }

    static func call1248(_ me: CSProgress) {
        let r: Int = me.value
    }

    static func call1249(_ me: CSProgress, _ v: Int) {
        me.value = v
    }

    static func call1250(_ me: CSSlider) {
        let r: Int = me.minimum
    }

    static func call1251(_ me: CSSlider, _ v: Int) {
        me.minimum = v
    }

    static func call1252(_ me: CSProgress) {
        let r: Int = me.minimum
    }

    static func call1253(_ me: CSProgress, _ v: Int) {
        me.minimum = v
    }

    static func call1254(_ me: CSSlider) {
        let r: Int = me.maximum
    }

    static func call1255(_ me: CSSlider, _ v: Int) {
        me.maximum = v
    }

    static func call1256(_ me: CSProgress) {
        let r: Int = me.maximum
    }

    static func call1257(_ me: CSProgress, _ v: Int) {
        me.maximum = v
    }

    static func call1258(_ me: CSProgress) {
        let r: ProgressBarStyle = me.style
    }

    static func call1259(_ me: CSProgress, _ v: ProgressBarStyle) {
        me.style = v
    }

    static func call1260(_ a: ProgressBarStyle) {
    }

    static func call1261(_ me: CSProgress) {
        let r: Int = me.step
    }

    static func call1262(_ me: CSProgress, _ v: Int) {
        me.step = v
    }

    static func call1263(_ me: CSProgress) {
        me.performStep()
    }

    static func call1264() {
        let r = CSDatePicker()
    }

    static func call1265(_ me: CSDatePicker) {
        let r: Date = me.value
    }

    static func call1266(_ me: CSDatePicker, _ v: Date) {
        me.value = v
    }

    static func call1267() {
        let r = CSTimer()
    }

    static func call1268(_ me: CSTimer) {
        let r: Int = me.interval
    }

    static func call1269(_ me: CSTimer, _ v: Int) {
        me.interval = v
    }

    static func call1270(_ me: CSTimer) {
        let r: Bool = me.enabled
    }

    static func call1271(_ me: CSTimer, _ v: Bool) {
        me.enabled = v
    }

    static func call1272(_ me: CSTimer) {
        me.start()
    }

    static func call1273(_ me: CSTimer) {
        me.stop()
    }

    static func call1274(_ me: CSControl, _ h: @escaping EventHandler) {
        me.click.append(h)
    }

    static func call1275(_ me: CSControl, _ h: @escaping EventHandler) {
        me.doubleClick.append(h)
    }

    static func call1276(_ me: CSControl, _ h: @escaping EventHandler) {
        me.textChanged.append(h)
    }

    static func call1277(_ me: CSCheckBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1278(_ me: CSRadioButton, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1279(_ me: CSComboBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1280(_ me: CSListBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1281(_ me: CSNumeric, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1282(_ me: CSSlider, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1283(_ me: CSSlider, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1284(_ me: CSDatePicker, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call1285(_ me: CSForm, _ h: @escaping EventHandler) {
        me.load.append(h)
    }

    static func call1286(_ me: CSForm, _ h: @escaping EventHandler) {
        me.load.append(h)
    }

    static func call1287(_ me: CSTimer, _ h: @escaping EventHandler) {
        me.tick.append(h)
    }

    static func call1288(_ a0: String) {
        UIPasteboard.general.string = a0
    }

    static func call1289() {
        let r: String = UIPasteboard.general.string ?? ""
    }

    static func call1290(_ a: CSColor) {
    }

    static func call1291(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r: CSColor = CSColor(a0, a1, a2)
    }

    static func call1292(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        let r: CSColor = CSColor(a1, a2, a3, a0)
    }

    static func call1293(_ me: CSColor) {
        let r: UInt8 = UInt8(me.r)
    }

    static func call1294(_ me: CSColor) {
        let r: UInt8 = UInt8(me.g)
    }

    static func call1295(_ me: CSColor) {
        let r: UInt8 = UInt8(me.b)
    }

    static func call1296(_ me: CSColor) {
        let r: UInt8 = UInt8(me.a)
    }

    static func call1297() {
        let r: CSColor = CSColor(0, 0, 0)
    }

    static func call1298() {
        let r: CSColor = CSColor(255, 255, 255)
    }

    static func call1299() {
        let r: CSColor = CSColor(255, 0, 0)
    }

    static func call1300() {
        let r: CSColor = CSColor(0, 128, 0)
    }

    static func call1301() {
        let r: CSColor = CSColor(0, 0, 255)
    }

    static func call1302() {
        let r: CSColor = CSColor(255, 255, 0)
    }

    static func call1303() {
        let r: CSColor = CSColor(255, 165, 0)
    }

    static func call1304() {
        let r: CSColor = CSColor(128, 128, 128)
    }

    static func call1305() {
        let r: CSColor = CSColor(128, 128, 128)
    }

    static func call1306() {
        let r: CSColor = CSColor(211, 211, 211)
    }

    static func call1307() {
        let r: CSColor = CSColor(169, 169, 169)
    }

    static func call1308() {
        let r: CSColor = CSColor(173, 216, 230)
    }

    static func call1309() {
        let r: CSColor = CSColor(0, 0, 139)
    }

    static func call1310() {
        let r: CSColor = CSColor(144, 238, 144)
    }

    static func call1311() {
        let r: CSColor = CSColor(0, 100, 0)
    }

    static func call1312() {
        let r: CSColor = CSColor(139, 0, 0)
    }

    static func call1313() {
        let r: CSColor = CSColor(128, 0, 128)
    }

    static func call1314() {
        let r: CSColor = CSColor(255, 192, 203)
    }

    static func call1315() {
        let r: CSColor = CSColor(165, 42, 42)
    }

    static func call1316() {
        let r: CSColor = CSColor(255, 255, 255, 0)
    }

    static func call1317(_ a: CSPoint) {
    }

    static func call1318(_ a0: Int, _ a1: Int) {
        let r = CSPoint(a0, a1)
    }

    static func call1319(_ me: CSPoint) {
        let r: Int = me.x
    }

    static func call1320(_ me: CSPoint, _ v: Int) {
        var me = me
        me.x = v
    }

    static func call1321(_ me: CSPoint) {
        let r: Int = me.y
    }

    static func call1322(_ me: CSPoint, _ v: Int) {
        var me = me
        me.y = v
    }

    static func call1323(_ a: CSSize) {
    }

    static func call1324(_ a0: Int, _ a1: Int) {
        let r = CSSize(a0, a1)
    }

    static func call1325(_ me: CSSize) {
        let r: Int = me.width
    }

    static func call1326(_ me: CSSize, _ v: Int) {
        var me = me
        me.width = v
    }

    static func call1327(_ me: CSSize) {
        let r: Int = me.height
    }

    static func call1328(_ me: CSSize, _ v: Int) {
        var me = me
        me.height = v
    }

    static func call1329(_ a: CSFont) {
    }

    static func call1330(_ a0: String, _ a1: Float) {
        let r = CSFont(a0, a1)
    }

    static func call1331(_ a0: String, _ a1: Float, _ a2: FontStyle) {
        let r = CSFont(a0, a1, a2)
    }

    static func call1332(_ a: FontStyle) {
    }

    static func call1333(_ me: CSFont) {
        let r: Float = me.size
    }

    static func call1334(_ a: HttpClient) {
    }

    static func call1335() {
        let r = HttpClient()
    }

    static func call1336(_ me: HttpClient) {
        let r: TimeSpan = me.timeout
    }

    static func call1337(_ me: HttpClient, _ v: TimeSpan) {
        me.timeout = v
    }

    static func call1338(_ me: HttpClient) {
        let r: URL? = me.baseAddress
    }

    static func call1339(_ me: HttpClient, _ v: URL) {
        me.baseAddress = v
    }

    static func call1340(_ me: HttpClient) {
        let r: HttpHeaders = me.headers
    }

    static func call1341(_ me: HttpClient, _ a0: String) async throws {
        let r: String = try await me.getString(a0)
    }

    static func call1342(_ me: HttpClient, _ a0: URL) async throws {
        let r: String = try await me.getString(a0.absoluteString)
    }

    static func call1343(_ me: HttpClient, _ a0: String) async throws {
        let r: [UInt8] = try await me.getBytes(a0)
    }

    static func call1344(_ me: HttpClient, _ a0: String) async throws {
        let r: HttpResponseMessage = try await me.send("GET", a0, nil)
    }

    static func call1345(_ me: HttpClient, _ a0: URL) async throws {
        let r: HttpResponseMessage = try await me.send("GET", a0.absoluteString, nil)
    }

    static func call1346(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("POST", a0, a1)
    }

    static func call1347(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("PUT", a0, a1)
    }

    static func call1348(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("PATCH", a0, a1)
    }

    static func call1349(_ me: HttpClient, _ a0: String) async throws {
        let r: HttpResponseMessage = try await me.send("DELETE", a0, nil)
    }

    static func call1350(_ me: HttpClient, _ a0: HttpRequestMessage) async throws {
        let r: HttpResponseMessage = try await me.send(a0)
    }

    static func call1351(_ me: HttpClient) {
        me.close()
    }

    static func call1352(_ a: HttpResponseMessage) {
    }

    static func call1353(_ me: HttpResponseMessage) {
        let r: Bool = me.isSuccessStatusCode
    }

    static func call1354(_ me: HttpResponseMessage) {
        let r: HttpStatusCode = me.statusCode
    }

    static func call1355(_ me: HttpResponseMessage) {
        let r: String = me.reasonPhrase
    }

    static func call1356(_ me: HttpResponseMessage) {
        let r: HttpContent = me.content
    }

    static func call1357(_ me: HttpResponseMessage) {
        let r: HttpHeaders = me.headers
    }

    static func call1358(_ me: HttpResponseMessage) throws {
        try me.ensureSuccessStatusCode()
    }

    static func call1359(_ a: HttpContent) {
    }

    static func call1360(_ a: HttpContent) {
    }

    static func call1361(_ a: HttpContent) {
    }

    static func call1362(_ a: HttpContent) {
    }

    static func call1363(_ a0: String) {
        let r = HttpContent(a0)
    }

    static func call1364(_ a0: String) {
        let r = HttpContent(a0)
    }

    static func call1365(_ a0: String, _ a2: String) {
        let r = HttpContent(a0, type: a2)
    }

    static func call1366(_ a0: [UInt8]) {
        let r = HttpContent(bytes: a0)
    }

    static func call1367(_ a0: [(key: String, value: String)]) {
        let r = HttpContent(form: a0)
    }

    static func call1368(_ me: HttpContent) async throws {
        let r: String = try await me.readAsString()
    }

    static func call1369(_ me: HttpContent) async throws {
        let r: [UInt8] = try await me.readAsBytes()
    }

    static func call1370(_ a: String) {
    }

    static func call1371() {
        let r: String = "GET"
    }

    static func call1372() {
        let r: String = "POST"
    }

    static func call1373() {
        let r: String = "PUT"
    }

    static func call1374() {
        let r: String = "DELETE"
    }

    static func call1375() {
        let r: String = "HEAD"
    }

    static func call1376(_ a: HttpRequestMessage) {
    }

    static func call1377(_ a0: String, _ a1: String) {
        let r = HttpRequestMessage(a0, a1)
    }

    static func call1378(_ me: HttpRequestMessage) {
        let r: HttpContent? = me.content
    }

    static func call1379(_ me: HttpRequestMessage, _ v: HttpContent) {
        me.content = v
    }

    static func call1380(_ me: HttpRequestMessage) {
        let r: HttpHeaders = me.headers
    }

    static func call1381(_ a: HttpHeaders) {
    }

    static func call1382(_ a: HttpHeaders) {
    }

    static func call1383(_ a: HttpHeaders) {
    }

    static func call1384(_ a: HttpHeaders) {
    }

    static func call1385(_ me: HttpHeaders, _ a0: String, _ a1: String) {
        me.add(a0, a1)
    }

    static func call1386(_ me: HttpHeaders, _ a0: String, _ a1: String) {
        me.tryAdd(a0, a1)
    }

    static func call1387(_ me: HttpHeaders, _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call1388(_ me: HttpHeaders, _ a0: String) {
        me.remove(a0)
    }

    static func call1389(_ me: HttpHeaders) {
        me.clear()
    }

    static func call1390(_ me: HttpHeaders) {
        let r: AuthenticationHeaderValue? = me.authorization
    }

    static func call1391(_ me: HttpHeaders, _ v: AuthenticationHeaderValue) {
        me.authorization = v
    }

    static func call1392(_ a: AuthenticationHeaderValue) {
    }

    static func call1393(_ a0: String, _ a1: String) {
        let r = AuthenticationHeaderValue(a0, a1)
    }

    static func call1394(_ a: HttpStatusCode) {
    }

    static func call1395(_ a0: String) {
        let r: String = CS.urlEncode(a0).replacingOccurrences(of: "%20", with: "+")
    }

    static func call1396(_ a0: String) {
        let r: String = CS.urlDecode(a0.replacingOccurrences(of: "+", with: " "))
    }

    static func call1397(_ a0: String) {
        let r: String = CS.htmlEncode(a0)
    }

    static func call1398(_ a: NetworkCredential) {
    }

    static func call1399(_ a: NetworkCredential) {
    }

    static func call1400(_ a0: String, _ a1: String) {
        let r = NetworkCredential(a0, a1)
    }

    static func call1401(_ a0: String, _ a1: String, _ a2: String) {
        let r = NetworkCredential(a0, a1, a2)
    }

    static func call1402(_ me: NetworkCredential) {
        let r: String = me.userName
    }

    static func call1403(_ me: NetworkCredential, _ v: String) {
        me.userName = v
    }

    static func call1404(_ me: NetworkCredential) {
        let r: String = me.password
    }

    static func call1405(_ me: NetworkCredential, _ v: String) {
        me.password = v
    }

    static func call1406(_ me: NetworkCredential) {
        let r: String = me.domain
    }

    static func call1407(_ me: NetworkCredential, _ v: String) {
        me.domain = v
    }

    static func call1408(_ me: HttpWebRequest) {
        let r: NetworkCredential? = me.credentials
    }

    static func call1409(_ me: HttpWebRequest, _ v: NetworkCredential) {
        me.credentials = v
    }

    static func call1410(_ me: HttpWebRequest) {
        let r: NetworkCredential? = me.credentials
    }

    static func call1411(_ me: HttpWebRequest, _ v: NetworkCredential) {
        me.credentials = v
    }

    static func call1412(_ a0: String) throws {
        let r = try CS.url(a0)
    }

    static func call1413(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call1414(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call1415(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call1416(_ me: URL) {
        let r: String = me.host ?? ""
    }

    static func call1417(_ me: URL) {
        let r: String = me.scheme ?? ""
    }

    static func call1418(_ me: URL) {
        let r: String = me.path
    }

    static func call1419(_ me: URL) {
        let r: String = me.path
    }

    static func call1420(_ me: URL) {
        let r: Int = me.port ?? (me.scheme == "https" ? 443 : 80)
    }

    static func call1421(_ me: URL) {
        let r: String = CS.query(me)
    }

    static func call1422(_ a0: String) {
        let r: String = CS.urlEncode(a0)
    }

    static func call1423(_ a0: String) {
        let r: String = CS.urlDecode(a0)
    }

    static func call1424(_ a0: String) {
        let r: Bool = URL(string: a0) != nil
    }

    static func call1425(_ a0: String, _ a1: JsonSerializerOptions) throws {
        let r: String = try CS.toJson(a0, a1)
    }

    static func call1426(_ a0: String, _ a1: JsonSerializerOptions) throws {
        let r: String = try CS.fromJson(a0, String.self, a1)
    }

    static func call1427(_ a: JsonSerializerOptions) {
    }

    static func call1428() {
        let r = JsonSerializerOptions()
    }

    static func call1429(_ me: JsonSerializerOptions) {
        let r: Bool = me.writeIndented
    }

    static func call1430(_ me: JsonSerializerOptions, _ v: Bool) {
        me.writeIndented = v
    }

    static func call1431(_ me: JsonSerializerOptions) {
        let r: Bool = me.propertyNameCaseInsensitive
    }

    static func call1432(_ me: JsonSerializerOptions, _ v: Bool) {
        me.propertyNameCaseInsensitive = v
    }

    static func call1433(_ me: JsonSerializerOptions) {
        let r: Bool = me.camelCase
    }

    static func call1434(_ me: JsonSerializerOptions, _ v: Bool) {
        me.camelCase = v
    }

    static func call1435(_ a: Bool) {
    }

    static func call1436() {
        let r: Bool = true
    }

    static func call1437(_ a: CSJson) {
    }

    static func call1438(_ a0: String) throws {
        let r: CSJson = try CSJson.parse(a0)
    }

    static func call1439(_ me: CSJson) {
        let r: CSJson = me
    }

    static func call1440(_ me: CSJson) {
        CS.unused(me)
    }

    static func call1441(_ a: CSJson) {
    }

    static func call1442(_ me: CSJson, _ a0: String) throws {
        let r: CSJson = try me.getProperty(a0)
    }

    static func call1443(_ me: CSJson, _ a0: String) {
        var a1: CSJson = CSJson.null
        let r: Bool = me.tryGetProperty(a0, &a1)
    }

    static func call1444(_ me: CSJson) throws {
        let r: String? = try me.getString()
    }

    static func call1445(_ me: CSJson) throws {
        let r: Int = try me.getInt()
    }

    static func call1446(_ me: CSJson) throws {
        let r: Int = try me.getInt()
    }

    static func call1447(_ me: CSJson) throws {
        let r: Double = try me.getDouble()
    }

    static func call1448(_ me: CSJson) throws {
        let r: Decimal = try Decimal(me.getDouble())
    }

    static func call1449(_ me: CSJson) throws {
        let r: Bool = try me.getBoolean()
    }

    static func call1450(_ me: CSJson) throws {
        let r: Int = try me.enumerateArray().count
    }

    static func call1451(_ me: CSJson) throws {
        let r: [CSJson] = try me.enumerateArray()
    }

    static func call1452(_ me: CSJson) throws {
        let r: [CSJsonProperty] = try me.enumerateObject()
    }

    static func call1453(_ a: [CSJson]) {
    }

    static func call1454(_ a: [CSJsonProperty]) {
    }

    static func call1455(_ a: CSJsonProperty) {
    }

    static func call1456(_ me: CSJsonProperty) {
        let r: String = me.name
    }

    static func call1457(_ me: CSJsonProperty) {
        let r: CSJson = me.value
    }

    static func call1458(_ me: CSJson, _ a0: Int) throws {
        let r: CSJson = try me.enumerateArray()[a0]
    }

    static func call1459(_ me: CSJson) {
        let r: JsonValueKind = me.valueKind
    }

    static func call1460(_ a: JsonValueKind) {
    }

    static func call1461(_ me: CSJson) {
        let r: String = me.description
    }

    static func call1462(_ me: CSJson) {
        let r: String = me.description
    }

    static func call1463(_ a0: String) throws {
        let r: String = try CS.toJson(a0, nil)
    }

    static func call1464(_ a0: String, _ a1: Bool) throws {
        let r: String = try CS.toJson(a0, CS.with(JsonSerializerOptions(), { $0.writeIndented = a1 }))
    }

    static func call1465(_ a: Bool) {
    }

    static func call1466() {
        let r: Bool = true
    }

    static func call1467() {
        let r: Bool = false
    }

    static func call1468(_ a0: String) throws {
        let r: String = try CS.fromJson(a0, String.self, CS.with(JsonSerializerOptions(), { $0.propertyNameCaseInsensitive = true }))
    }

    static func call1469(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = CS.filter(a0, a1)
    }

    static func call1470(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [Int] = CS.select(a0, a1)
    }

    static func call1471(_ a0: [String], _ a1: @escaping (String) -> [Int]) {
        let r: [Int] = a0.flatMap(a1)
    }

    static func call1472(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1)
    }

    static func call1473(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1, descending: true)
    }

    static func call1474(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = a0.thenBy(a1)
    }

    static func call1475(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = a0.thenBy(a1, descending: true)
    }

    static func call1476(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [CSGroup<Int, String>] = CS.groupBy(a0, a1)
    }

    static func call1477(_ a0: [String], _ a1: @escaping (String) -> Int, _ a2: @escaping (String) -> String) {
        let r: [CSGroup<Int, String>] = CS.groupBy(a0, a1, a2)
    }

    static func call1478(_ me: CSGroup<Int, String>) {
        let r: Int = me.key
    }

    static func call1479(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call1480(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call1481(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call1482(_ a0: [String]) {
        let r: Set<String> = Set(a0)
    }

    static func call1483(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: [Int: String] = try CS.toDictionary(a0, a1, { x in x })
    }

    static func call1484(_ a0: [String], _ a1: @escaping (String) -> Int, _ a2: @escaping (String) -> String) throws {
        let r: [Int: String] = try CS.toDictionary(a0, a1, a2)
    }

    static func call1485(_ a0: [String]) throws {
        let r: String = try CS.first(a0)
    }

    static func call1486(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.first(a0, a1)
    }

    static func call1487(_ a0: [String]) {
        let r: String? = a0.first
    }

    static func call1488(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.first(where: a1)
    }

    static func call1489(_ a0: [String]) throws {
        let r: String = try CS.last(a0)
    }

    static func call1490(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.last(a0, a1)
    }

    static func call1491(_ a0: [String]) {
        let r: String? = a0.last
    }

    static func call1492(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.last(where: a1)
    }

    static func call1493(_ a0: [String]) throws {
        let r: String = try CS.single(a0)
    }

    static func call1494(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.single(a0.filter(a1))
    }

    static func call1495(_ a0: [String]) throws {
        let r: String? = try CS.singleOrNil(a0)
    }

    static func call1496(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String? = try CS.singleOrNil(a0.filter(a1))
    }

    static func call1497(_ a0: [String], _ a1: Int) {
        let r: String = a0[a1]
    }

    static func call1498(_ a0: [String], _ a1: Int) {
        let r: String? = CS.itemOrNil(a0, a1)
    }

    static func call1499(_ a0: [String]) {
        let r: Bool = !a0.isEmpty
    }

    static func call1500(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.contains(where: a1)
    }

    static func call1501(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.allSatisfy(a1)
    }

    static func call1502(_ a0: [String]) {
        let r: Int = a0.count
    }

    static func call1503(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Int = a0.filter(a1).count
    }

    static func call1504(_ a0: [String], _ a1: String, _ a2: StringComparison) {
        let r: Bool = a0.contains(where: { x in CS.compare(CS.str(x), CS.str(a1), a2) == 0 })
    }

    static func call1505(_ a0: [String], _ a1: String) {
        let r: Bool = a0.contains(a1)
    }

    static func call1506(_ a0: [Int]) {
        let r: Int = a0.reduce(0, +)
    }

    static func call1507(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: Int = CS.sum(a0, a1)
    }

    static func call1508(_ a0: [Int]) throws {
        let r: Double = try CS.average(a0, { x in x })
    }

    static func call1509(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Double = try CS.average(a0, a1)
    }

    static func call1510(_ a0: [Int]) throws {
        let r: Int = try CS.min(a0, { x in x })
    }

    static func call1511(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Int = try CS.min(a0, a1)
    }

    static func call1512(_ a0: [Int]) throws {
        let r: Int = try CS.max(a0, { x in x })
    }

    static func call1513(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Int = try CS.max(a0, a1)
    }

    static func call1514(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: String? = CS.orderBy(a0, a1).items.first
    }

    static func call1515(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: String? = CS.orderBy(a0, a1, descending: true).items.first
    }

    static func call1516(_ a0: [String], _ a1: @escaping (String, String) -> String) throws {
        let r: String = try CS.aggregate(a0, a1)
    }

    static func call1517(_ a0: [String], _ a1: String, _ a2: @escaping (String, String) -> String) {
        let r: String = a0.reduce(a1, a2)
    }

    static func call1518(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.prefix(Swift.max(0, a1)))
    }

    static func call1519(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.dropFirst(Swift.max(0, a1)))
    }

    static func call1520(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.suffix(Swift.max(0, a1)))
    }

    static func call1521(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.dropLast(Swift.max(0, a1)))
    }

    static func call1522(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = Array(a0.prefix(while: a1))
    }

    static func call1523(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = Array(a0.drop(while: a1))
    }

    static func call1524(_ a0: [String]) {
        let r: [String] = CS.distinct(a0, { x in x })
    }

    static func call1525(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [String] = CS.distinct(a0, a1)
    }

    static func call1526(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.distinct(a0 + a1, { x in x })
    }

    static func call1527(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.intersect(a0, a1)
    }

    static func call1528(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.except(a0, a1)
    }

    static func call1529(_ a0: [String], _ a1: [String]) {
        let r: [String] = a0 + a1
    }

    static func call1530(_ a0: [String], _ a1: String) {
        let r: [String] = a0 + [a1]
    }

    static func call1531(_ a0: [String], _ a1: String) {
        let r: [String] = [a1] + a0
    }

    static func call1532(_ a0: [String]) {
        let r: [String] = Array(a0.reversed())
    }

    static func call1533(_ a0: [String], _ a1: [String], _ a2: @escaping (String, String) -> Int) {
        let r: [Int] = zip(a0, a1).map(a2)
    }

    static func call1534(_ a0: [String], _ a1: [String]) {
        let r: Bool = Array(a0) == Array(a1)
    }

    static func call1535(_ a0: [String], _ a1: Int) {
        let r: [[String]] = CS.chunk(a0, a1)
    }

    static func call1536(_ a0: [String], _ a1: [String], _ a2: @escaping (String) -> Int, _ a3: @escaping (String) -> Int, _ a4: @escaping (String, String) -> Int) {
        let r: [Int] = CS.joinLists(a0, a1, a2, a3, a4)
    }

    static func call1537(_ a0: [Any]) {
        let r: [Int] = CS.ofType(a0, Int.self)
    }

    static func call1538(_ a0: [Any]) {
        let r: [Int] = CS.cast(a0, to: Int.self)
    }

    static func call1539(_ a0: [String], _ a1: String) {
        let r: [String] = CS.ifEmpty(a0, a1)
    }

    static func call1540(_ a0: Int, _ a1: Int) {
        let r: [Int] = Array(a0..<(a0 + a1))
    }

    static func call1541(_ a0: Int, _ a1: Int) {
        let r: [Int] = Array(repeating: a0, count: a1)
    }

    static func call1542() {
        let r = [Int]()
    }

    static func call1543(_ a: ClientWebSocket) {
    }

    static func call1544(_ a: ClientWebSocket) {
    }

    static func call1545() {
        let r = ClientWebSocket()
    }

    static func call1546(_ me: ClientWebSocket, _ a0: URL) async throws {
        try await me.connect(a0)
    }

    static func call1547(_ me: ClientWebSocket, _ a0: CSArraySegment<UInt8>) async throws {
        let r: WebSocketReceiveResult = try await me.receive(a0)
    }

    static func call1548(_ me: ClientWebSocket, _ a0: CSArraySegment<UInt8>) async throws {
        let r: WebSocketReceiveResult = try await me.receive(a0)
    }

    static func call1549(_ me: ClientWebSocket, _ a0: CSArraySegment<UInt8>, _ a1: WebSocketMessageType, _ a2: Bool) async throws {
        try await me.send(a0, a1, a2)
    }

    static func call1550(_ me: ClientWebSocket, _ a0: CSArraySegment<UInt8>, _ a1: WebSocketMessageType, _ a2: Bool) async throws {
        try await me.send(a0, a1, a2)
    }

    static func call1551(_ me: ClientWebSocket) async throws {
        try await me.close()
    }

    static func call1552(_ me: ClientWebSocket) async throws {
        try await me.close()
    }

    static func call1553(_ me: ClientWebSocket) async throws {
        try await me.close()
    }

    static func call1554(_ me: ClientWebSocket) {
        let r: WebSocketState = me.state
    }

    static func call1555(_ me: ClientWebSocket) {
        let r: WebSocketState = me.state
    }

    static func call1556(_ me: ClientWebSocket) {
        me.dispose()
    }

    static func call1557(_ me: ClientWebSocket) {
        me.dispose()
    }

    static func call1558(_ me: ClientWebSocket) {
        me.dispose()
    }

    static func call1559(_ a: WebSocketState) {
    }

    static func call1560(_ a: WebSocketMessageType) {
    }

    static func call1561(_ a: WebSocketReceiveResult) {
    }

    static func call1562(_ me: WebSocketReceiveResult) {
        let r: Int = me.count
    }

    static func call1563(_ me: WebSocketReceiveResult) {
        let r: WebSocketMessageType = me.messageType
    }

    static func call1564(_ me: WebSocketReceiveResult) {
        let r: Bool = me.endOfMessage
    }

    static func call1565(_ a: WebSocketException) {
    }

    static func call1566(_ a: CSArraySegment<String>) {
    }

    static func call1567(_ a0: [String]) {
        var a0 = a0
        let part = CSArraySegment(get: { a0 }, set: { v in a0 = v })
        let r = part
    }

    static func call1568(_ a0: [String], _ a1: Int, _ a2: Int) {
        var a0 = a0
        let part = CSArraySegment(get: { a0 }, set: { v in a0 = v }, a1, a2)
        let r = part
    }

    static func call1569(_ me: CSArraySegment<String>) {
        let r: Int = me.count
    }

    static func call1570(_ me: CSArraySegment<String>) {
        let r: Int = me.offset
    }

    static func call1571(_ me: CSArraySegment<String>) {
        let r: [String] = me.array
    }

    static func call1572(_ me: CSArraySegment<String>) {
        let r: [String] = me.items
    }

    static func call1573(_ a: CSPin) {
    }

    static func call1574(_ a0: Any?, _ a1: Int) {
        let r: CSPin = CSPin(a0!, a1)
    }

    static func call1575(_ a0: Any?) {
        let r: CSPin = CSPin(a0!)
    }

    static func call1576(_ me: CSPin) {
        let r: Int = me.address
    }

    static func call1577(_ me: CSPin) {
        me.free()
    }

    static func call1578(_ me: CSPin) {
        let r: Any = me.target
    }

    static func call1579(_ me: CSPin) {
        let r: Bool = me.isAllocated
    }

    static func call1580(_ a: Int) {
    }

    static func call1581() {
        let r: Int = 0
    }

    static func call1582() {
        let r: Int = 1
    }

    static func call1583() {
        let r: Int = 2
    }

    static func call1584() {
        let r: Int = 3
    }

    static func call1585(_ a0: Any.Type) {
        let r: Int = CS.sizeOf(a0)
    }

    static func call1586(_ a: Int) {
    }

    static func call1587() {
        let r: Int = 0
    }

    static func call1588() {
        let r: Int = 2
    }

    static func call1589() {
        let r: Int = 3
    }

    static func call1590(_ a: CSRegex) {
    }

    static func call1591(_ a: CSMatch) {
    }

    static func call1592(_ a: [CSMatch]) {
    }

    static func call1593(_ a: CSCapture) {
    }

    static func call1594(_ a: CSCapture) {
    }

    static func call1595(_ a: CSGroups) {
    }

    static func call1596(_ a: RegexOptions) {
    }

    static func call1597(_ a: @escaping (CSMatch) throws -> String) {
    }

    static func call1598(_ a0: String) throws {
        let r = try CSRegex(a0)
    }

    static func call1599(_ a0: String, _ a1: RegexOptions) throws {
        let r = try CSRegex(a0, a1)
    }

    static func call1600(_ a0: String, _ a1: String) throws {
        let r: Bool = try CSRegex(a1).isMatch(a0)
    }

    static func call1601(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: Bool = try CSRegex(a1, a2).isMatch(a0)
    }

    static func call1602(_ me: CSRegex, _ a0: String) {
        let r: Bool = me.isMatch(a0)
    }

    static func call1603(_ a0: String, _ a1: String) throws {
        let r: CSMatch = try CSRegex(a1).match(a0)
    }

    static func call1604(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: CSMatch = try CSRegex(a1, a2).match(a0)
    }

    static func call1605(_ me: CSRegex, _ a0: String) {
        let r: CSMatch = me.match(a0)
    }

    static func call1606(_ a0: String, _ a1: String) throws {
        let r: [CSMatch] = try CSRegex(a1).matches(a0)
    }

    static func call1607(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: [CSMatch] = try CSRegex(a1, a2).matches(a0)
    }

    static func call1608(_ me: CSRegex, _ a0: String) {
        let r: [CSMatch] = me.matches(a0)
    }

    static func call1609(_ a0: String, _ a1: String, _ a2: String) throws {
        let r: String = try CSRegex(a1).replace(a0, a2)
    }

    static func call1610(_ a0: String, _ a1: String, _ a2: String, _ a3: RegexOptions) throws {
        let r: String = try CSRegex(a1, a3).replace(a0, a2)
    }

    static func call1611(_ a0: String, _ a1: String, _ a2: @escaping (CSMatch) throws -> String) throws {
        let r: String = try CSRegex(a1).replace(a0, a2)
    }

    static func call1612(_ me: CSRegex, _ a0: String, _ a1: String) {
        let r: String = me.replace(a0, a1)
    }

    static func call1613(_ me: CSRegex, _ a0: String, _ a1: @escaping (CSMatch) throws -> String) throws {
        let r: String = try me.replace(a0, a1)
    }

    static func call1614(_ a0: String, _ a1: String) throws {
        let r: [String] = try CSRegex(a1).split(a0)
    }

    static func call1615(_ me: CSRegex, _ a0: String) {
        let r: [String] = me.split(a0)
    }

    static func call1616(_ a0: String) {
        let r: String = NSRegularExpression.escapedPattern(for: a0)
    }

    static func call1617(_ me: [CSMatch]) {
        let r: Int = me.count
    }

    static func call1618(_ me: [CSMatch], _ a0: Int) {
        let r: CSMatch = me[a0]
    }

    static func call1619(_ me: CSCapture) {
        let r: Bool = me.success
    }

    static func call1620(_ me: CSCapture) {
        let r: String = me.value
    }

    static func call1621(_ me: CSCapture) {
        let r: Int = me.index
    }

    static func call1622(_ me: CSCapture) {
        let r: Int = me.length
    }

    static func call1623(_ me: CSCapture) {
        let r: String = me.value
    }

    static func call1624(_ me: CSMatch) {
        let r: CSGroups = me.groups
    }

    static func call1625(_ me: CSGroups, _ a0: Int) {
        let r: CSCapture = me[a0]
    }

    static func call1626(_ me: CSGroups, _ a0: String) {
        let r: CSCapture = me[a0]
    }

    static func call1627(_ me: CSGroups) {
        let r: Int = me.count
    }

    static func call1628(_ me: String) {
        let r: Int = CS.length(me)
    }

    static func call1629(_ me: String, _ a0: Int) {
        let r: Unicode.Scalar = CS.at(me, a0)
    }

    static func call1630() {
        let r: String = ""
    }

    static func call1631(_ me: String) {
        let r: String = me.uppercased()
    }

    static func call1632(_ me: String) {
        let r: String = me.uppercased()
    }

    static func call1633(_ me: String) {
        let r: String = me.lowercased()
    }

    static func call1634(_ me: String) {
        let r: String = me.lowercased()
    }

    static func call1635(_ me: String) {
        let r: String = me.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func call1636(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0])
    }

    static func call1637(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0)
    }

    static func call1638(_ me: String) {
        let r: String = CS.trim(me, nil, end: false)
    }

    static func call1639(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0], end: false)
    }

    static func call1640(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0, end: false)
    }

    static func call1641(_ me: String) {
        let r: String = CS.trim(me, nil, start: false)
    }

    static func call1642(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0], start: false)
    }

    static func call1643(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0, start: false)
    }

    static func call1644(_ me: String, _ a0: Int) {
        let r: String = CS.substring(me, a0)
    }

    static func call1645(_ me: String, _ a0: Int, _ a1: Int) {
        let r: String = CS.substring(me, a0, a1)
    }

    static func call1646(_ me: String, _ a0: Int) {
        let r: String = CS.slice(me, 0, a0)
    }

    static func call1647(_ me: String, _ a0: Int, _ a1: Int) {
        let r: String = CS.remove(me, a0, a1)
    }

    static func call1648(_ me: String, _ a0: Int, _ a1: String) {
        let r: String = CS.insert(me, a0, a1)
    }

    static func call1649(_ me: String, _ a0: String) {
        let r: Bool = CS.contains(me, a0)
    }

    static func call1650(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.contains(a0)
    }

    static func call1651(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.indexOf(me, a0, comparison: a1) >= 0
    }

    static func call1652(_ me: String, _ a0: String) {
        let r: Bool = CS.startsWith(me, a0)
    }

    static func call1653(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.first == a0
    }

    static func call1654(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.startsWith(me, a0, a1)
    }

    static func call1655(_ me: String, _ a0: String) {
        let r: Bool = CS.endsWith(me, a0)
    }

    static func call1656(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.last == a0
    }

    static func call1657(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.endsWith(me, a0, a1)
    }

    static func call1658(_ me: String, _ a0: String) {
        let r: Int = CS.indexOf(me, a0)
    }

    static func call1659(_ me: String, _ a0: Unicode.Scalar) {
        let r: Int = CS.indexOf(me, String(a0))
    }

    static func call1660(_ me: String, _ a0: String, _ a1: Int) {
        let r: Int = CS.indexOf(me, a0, from: a1)
    }

    static func call1661(_ me: String, _ a0: Unicode.Scalar, _ a1: Int) {
        let r: Int = CS.indexOf(me, String(a0), from: a1)
    }

    static func call1662(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Int = CS.indexOf(me, a0, comparison: a1)
    }

    static func call1663(_ me: String, _ a0: String, _ a1: Int, _ a2: StringComparison) {
        let r: Int = CS.indexOf(me, a0, from: a1, comparison: a2)
    }

    static func call1664(_ me: String, _ a0: String) {
        let r: Int = CS.lastIndexOf(me, a0)
    }

    static func call1665(_ me: String, _ a0: Unicode.Scalar) {
        let r: Int = CS.lastIndexOf(me, String(a0))
    }

    static func call1666(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: Int = CS.indexOfAny(me, a0)
    }

    static func call1667(_ me: String, _ a0: String, _ a1: String) {
        let r: String = me.replacingOccurrences(of: a0, with: a1)
    }

    static func call1668(_ me: String, _ a0: Unicode.Scalar, _ a1: Unicode.Scalar) {
        let r: String = me.replacingOccurrences(of: String(a0), with: String(a1))
    }

    static func call1669(_ me: String, _ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: String = CS.replace(me, a0, a1, a2)
    }

    static func call1670(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: [String] = CS.split(me, a0)
    }

    static func call1671(_ me: String, _ a0: Unicode.Scalar, _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, [a0], options: a1)
    }

    static func call1672(_ me: String, _ a0: [Unicode.Scalar], _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, a0, options: a1)
    }

    static func call1673(_ me: String, _ a0: [Unicode.Scalar], _ a1: Int) {
        let r: [String] = CS.split(me, a0, count: a1)
    }

    static func call1674(_ me: String, _ a0: Unicode.Scalar, _ a1: Int, _ a2: StringSplitOptions) {
        let r: [String] = CS.split(me, [a0], count: a1, options: a2)
    }

    static func call1675(_ me: String, _ a0: String, _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, texts: [a0], options: a1)
    }

    static func call1676(_ me: String, _ a0: [String], _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, texts: a0, options: a1)
    }

    static func call1677(_ me: String) {
        let r: [Unicode.Scalar] = Array(me.unicodeScalars)
    }

    static func call1678(_ me: String, _ a0: Int) {
        let r: String = CS.padLeft(me, a0)
    }

    static func call1679(_ me: String, _ a0: Int, _ a1: Unicode.Scalar) {
        let r: String = CS.padLeft(me, a0, a1)
    }

    static func call1680(_ me: String, _ a0: Int) {
        let r: String = CS.padRight(me, a0)
    }

    static func call1681(_ me: String, _ a0: Int, _ a1: Unicode.Scalar) {
        let r: String = CS.padRight(me, a0, a1)
    }

    static func call1682(_ me: String) {
        let r: String = me
    }

    static func call1683(_ me: String, _ a0: String) {
        let r: Bool = me == a0
    }

    static func call1684(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.compare(me, a0, a1) == 0
    }

    static func call1685(_ a0: String, _ a1: String) {
        let r: Bool = a0 == a1
    }

    static func call1686(_ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: Bool = CS.compare(a0, a1, a2) == 0
    }

    static func call1687(_ me: String, _ a0: String) {
        let r: Int = CS.compare(me, a0, .currentCulture)
    }

    static func call1688(_ a0: String, _ a1: String) {
        let r: Int = CS.compare(a0, a1, .currentCulture)
    }

    static func call1689(_ a0: String, _ a1: String, _ a2: Bool) {
        let r: Int = CS.compare(a0, a1, a2 ? .currentCultureIgnoreCase : .currentCulture)
    }

    static func call1690(_ a0: String, _ a1: String, _ a2: Bool) {
        let r: Int = CS.compare(a0, a1, a2 ? .currentCultureIgnoreCase : .currentCulture)
    }

    static func call1691(_ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: Int = CS.compare(a0, a1, a2)
    }

    static func call1692(_ a0: String, _ a1: String) {
        let r: Int = CS.compare(a0, a1, .ordinal)
    }

    static func call1693(_ a0: String) {
        let r: Bool = CS.isNullOrEmpty(a0)
    }

    static func call1694(_ a0: String) {
        let r: Bool = CS.isNullOrWhiteSpace(a0)
    }

    static func call1695(_ a0: String, _ a1: [String]) {
        let r: String = a1.joined(separator: a0)
    }

    static func call1696(_ a0: String, _ a1: [Any]) {
        let r: String = CS.join(a0, a1)
    }

    static func call1697(_ a0: String, _ a1: [String]) {
        let r: String = CS.join(a0, a1)
    }

    static func call1698(_ a0: Unicode.Scalar, _ a1: [String]) {
        let r: String = a1.joined(separator: String(a0))
    }

    static func call1699(_ a0: Unicode.Scalar, _ a1: [Any]) {
        let r: String = CS.join(String(a0), a1)
    }

    static func call1700(_ a0: String, _ a1: String) {
        let r: String = CS.str(a0) + CS.str(a1)
    }

    static func call1701(_ a0: String, _ a1: String, _ a2: String) {
        let r: String = CS.str(a0) + CS.str(a1) + CS.str(a2)
    }

    static func call1702(_ a0: [String]) {
        let r: String = a0.joined()
    }

    static func call1703(_ a0: [String]) {
        let r: String = CS.join("", a0)
    }

    static func call1704(_ a0: [Any]) {
        let r: String = CS.join("", a0)
    }

    static func call1705(_ a0: String, _ a1: Any?) {
        let r: String = CS.formatText(a0, [a1])
    }

    static func call1706(_ a0: String, _ a1: Any?, _ a2: Any?) {
        let r: String = CS.formatText(a0, [a1, a2])
    }

    static func call1707(_ a0: String, _ a1: Any?, _ a2: Any?, _ a3: Any?) {
        let r: String = CS.formatText(a0, [a1, a2, a3])
    }

    static func call1708(_ a0: String, _ a1: [Any]) {
        let r: String = CS.formatText(a0, a1)
    }

    static func call1709(_ a1: String, _ a2: Any?) {
        let r: String = CS.formatText(a1, [a2])
    }

    static func call1710(_ a1: String, _ a2: [Any]) {
        let r: String = CS.formatText(a1, a2)
    }

    static func call1711(_ a0: Unicode.Scalar, _ a1: Int) {
        let r = String(repeating: String(a0), count: a1)
    }

    static func call1712(_ a0: [Unicode.Scalar]) {
        let r = CS.text(a0)
    }

    static func call1713(_ a0: [Unicode.Scalar], _ a1: Int, _ a2: Int) {
        let r = CS.text(Array(a0[a1..<a1 + a2]))
    }

    static func call1714(_ me: String) {
        let r: String = me.precomposedStringWithCanonicalMapping
    }

    static func call1715(_ me: Any?) {
        let r: String = CS.str(me)
    }

    static func call1716(_ me: Any?, _ a0: Any?) {
        let r: Bool = CS.same(me!, a0)
    }

    static func call1717(_ a0: Any?, _ a1: Any?) {
        let r: Bool = CS.same(a0, a1)
    }

    static func call1718(_ a0: Any?, _ a1: Any?) {
        let r: Bool = CS.same(a0, a1)
    }

    static func call1719(_ me: Any?) {
        let r: Int = CS.hash(me!)
    }

    static func call1720(_ me: Any?) {
        let r: Any.Type = CS.typeOf(me!)
    }

    static func call1721() {
        let r = NSObject()
    }

    static func call1722(_ me: Any.Type) {
        let r: String = String(describing: me)
    }

    static func call1723(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.numericType == .decimal
    }

    static func call1724(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.numericType == .decimal
    }

    static func call1725(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isAlphabetic
    }

    static func call1726(_ a0: Unicode.Scalar) {
        let r: Bool = CS.isLetterOrDigit(a0)
    }

    static func call1727(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isWhitespace
    }

    static func call1728(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isUppercase
    }

    static func call1729(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isLowercase
    }

    static func call1730(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.punctuationCharacters.contains(a0)
    }

    static func call1731(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.symbols.contains(a0)
    }

    static func call1732(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.controlCharacters.contains(a0)
    }

    static func call1733(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet(charactersIn: "0"..."9").contains(a0)
    }

    static func call1734(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.upper(a0)
    }

    static func call1735(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.upper(a0)
    }

    static func call1736(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.lower(a0)
    }

    static func call1737(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.lower(a0)
    }

    static func call1738(_ a0: Unicode.Scalar) {
        let r: Double = a0.properties.numericValue ?? -1
    }

    static func call1739(_ me: Unicode.Scalar) {
        let r: String = String(me)
    }

    static func call1740(_ a0: Unicode.Scalar) {
        let r: String = String(a0)
    }

    static func call1741(_ me: Unicode.Scalar, _ a0: Unicode.Scalar) {
        let r: Bool = me == a0
    }

    static func call1742(_ me: Unicode.Scalar, _ a0: Unicode.Scalar) {
        let r: Int = Int(me.value) - Int(a0.value)
    }

    static func call1743() {
        let r: Unicode.Scalar = ("\0" as Unicode.Scalar)
    }

    static func call1744(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1745(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1746(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1747(_ a0: String) throws {
        let r: Int16 = try Int16(CS.parseInt(a0))
    }

    static func call1748(_ a0: String) throws {
        let r: UInt8 = try UInt8(CS.parseInt(a0))
    }

    static func call1749(_ a0: String) throws {
        let r: UInt32 = try UInt32(CS.parseInt(a0))
    }

    static func call1750(_ a0: String) throws {
        let r: UInt64 = try UInt64(CS.parseInt(a0))
    }

    static func call1751(_ a0: String) throws {
        let r: Int8 = try Int8(CS.parseInt(a0))
    }

    static func call1752(_ a0: String) throws {
        let r: UInt16 = try UInt16(CS.parseInt(a0))
    }

    static func call1753(_ a0: String, _ a1: NumberStyles) throws {
        let r: Int = try CS.parseInt(a0, radix: a1.contains(.allowHexSpecifier) ? 16 : 10)
    }

    static func call1754(_ a0: String, _ a1: NumberStyles) throws {
        let r: Int = try CS.parseInt(a0, radix: a1.contains(.allowHexSpecifier) ? 16 : 10)
    }

    static func call1755(_ a0: String) {
        var a1: Int = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1756(_ a0: String) {
        var a1: Int = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1757(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1758(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1759(_ a0: String) throws {
        let r: Float = try Float(CS.parseDouble(a0))
    }

    static func call1760(_ a0: String) throws {
        let r: Float = try Float(CS.parseDouble(a0))
    }

    static func call1761(_ a0: String) {
        var a1: Double = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1762(_ a0: String) {
        var a3: Double = 0
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call1763(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1764(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1765(_ a0: String) {
        var a1: Decimal = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1766(_ a0: String) throws {
        let r: Bool = try CS.parseBool(a0)
    }

    static func call1767(_ a0: String) {
        var a1: Bool = false
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1768(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1769(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1770(_ me: Int16, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1771(_ me: UInt8, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1772(_ me: UInt32, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1773(_ me: UInt64, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1774(_ me: Double, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1775(_ me: Float, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1776(_ me: Decimal, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1777(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1778(_ me: Double, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1779(_ me: Decimal, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1780(_ me: Int) {
        let r: String = CS.str(me)
    }

    static func call1781(_ me: Double) {
        let r: String = CS.str(me)
    }

    static func call1782(_ me: Decimal) {
        let r: String = CS.str(me)
    }

    static func call1783(_ me: Int, _ a0: Int) {
        let r: Int = CS.order(me, a0)
    }

    static func call1784(_ me: Int, _ a0: Int) {
        let r: Int = CS.order(me, a0)
    }

    static func call1785(_ me: Double, _ a0: Double) {
        let r: Int = CS.order(me, a0)
    }

    static func call1786(_ me: Decimal, _ a0: Decimal) {
        let r: Int = CS.order(me, a0)
    }

    static func call1787(_ me: Float, _ a0: Float) {
        let r: Int = CS.order(me, a0)
    }

    static func call1788(_ me: Int, _ a0: Int) {
        let r: Bool = me == a0
    }

    static func call1789(_ me: Int, _ a0: Int) {
        let r: Bool = me == a0
    }

    static func call1790(_ me: Double, _ a0: Double) {
        let r: Bool = me == a0
    }

    static func call1791(_ me: Decimal, _ a0: Decimal) {
        let r: Bool = me == a0
    }

    static func call1792(_ me: Bool, _ a0: Bool) {
        let r: Bool = me == a0
    }

    static func call1793() {
        let r: Int = Int(Int32.max)
    }

    static func call1794() {
        let r: Int = Int(Int32.min)
    }

    static func call1795() {
        let r: Int = Int.max
    }

    static func call1796() {
        let r: Int = Int.min
    }

    static func call1797() {
        let r: UInt8 = UInt8.max
    }

    static func call1798() {
        let r: UInt32 = UInt32.max
    }

    static func call1799() {
        let r: UInt64 = UInt64.max
    }

    static func call1800() {
        let r: Int16 = Int16.max
    }

    static func call1801() {
        let r: Int16 = Int16.min
    }

    static func call1802() {
        let r: Double = Double.greatestFiniteMagnitude
    }

    static func call1803() {
        let r: Double = -Double.greatestFiniteMagnitude
    }

    static func call1804() {
        let r: Double = Double.leastNonzeroMagnitude
    }

    static func call1805() {
        let r: Double = Double.nan
    }

    static func call1806() {
        let r: Double = Double.infinity
    }

    static func call1807() {
        let r: Double = -Double.infinity
    }

    static func call1808(_ a0: Double) {
        let r: Bool = a0.isNaN
    }

    static func call1809(_ a0: Float) {
        let r: Bool = a0.isNaN
    }

    static func call1810(_ a0: Double) {
        let r: Bool = a0.isInfinite
    }

    static func call1811(_ a0: Double) {
        let r: Bool = a0.isFinite
    }

    static func call1812() {
        let r: Float = Float.greatestFiniteMagnitude
    }

    static func call1813() {
        let r: Float = -Float.greatestFiniteMagnitude
    }

    static func call1814() {
        let r: Decimal = (0 as Decimal)
    }

    static func call1815() {
        let r: Decimal = (1 as Decimal)
    }

    static func call1816(_ a0: Decimal) {
        let r: Decimal = CS.round(a0, 0)
    }

    static func call1817(_ a0: Decimal, _ a1: Int) {
        let r: Decimal = CS.round(a0, a1)
    }

    static func call1818(_ a0: Decimal) {
        let r: Decimal = CS.truncate(a0)
    }

    static func call1819(_ a0: Decimal) {
        let r: Decimal = CS.floor(a0)
    }

    static func call1820(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1821(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1822(_ a0: Double) {
        let r: Int = Int(a0.rounded(.toNearestOrEven))
    }

    static func call1823(_ a0: Unicode.Scalar) {
        let r: Int = Int(a0.value)
    }

    static func call1824(_ a0: Bool) {
        let r: Int = a0 ? 1 : 0
    }

    static func call1825(_ a0: Decimal) {
        let r: Int = CS.int(CS.round(a0, 0))
    }

    static func call1826(_ a0: Int) {
        let r: Int = a0
    }

    static func call1827(_ a0: Int) {
        let r: Int = a0
    }

    static func call1828(_ a0: String, _ a1: Int) throws {
        let r: Int = try CS.parseInt(a0, radix: a1)
    }

    static func call1829(_ a0: String, _ a1: Int) throws {
        let r: Int = try CS.parseInt(a0, radix: a1)
    }

    static func call1830(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1831(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1832(_ a0: Int) {
        let r: Double = Double(a0)
    }

    static func call1833(_ a0: Decimal) {
        let r: Double = CS.double(a0)
    }

    static func call1834(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1835(_ a0: Int) {
        let r: Decimal = Decimal(a0)
    }

    static func call1836(_ a0: Double) {
        let r: Decimal = Decimal(a0)
    }

    static func call1837(_ a0: String) throws {
        let r: Bool = try CS.parseBool(a0)
    }

    static func call1838(_ a0: Int) {
        let r: Bool = a0 != 0
    }

    static func call1839(_ a0: Int) {
        let r: Unicode.Scalar = CS.char(a0)
    }

    static func call1840(_ a0: String, _ a1: Int) throws {
        let r: UInt8 = try UInt8(CS.parseInt(a0, radix: a1))
    }

    static func call1841(_ a0: Int, _ a1: Int) {
        let r: String = String(a0, radix: a1)
    }

    static func call1842(_ a0: Any?) {
        let r: String = CS.str(a0)
    }

    static func call1843(_ a0: Int) {
        let r: String = CS.str(a0)
    }

    static func call1844(_ a0: Double) {
        let r: String = CS.str(a0)
    }

    static func call1845(_ a0: Any?) {
        let r: String = CS.str(a0)
    }

    static func call1846(_ a0: Int) {
        let r: String = CS.str(a0)
    }

    static func call1847(_ a0: Double) {
        let r: String = CS.str(a0)
    }

    static func call1848(_ a0: Bool) {
        let r: String = CS.str(a0)
    }

    static func call1849(_ a0: [UInt8]) {
        let r: String = Data(a0).base64EncodedString()
    }

    static func call1850(_ a0: String) throws {
        let r: [UInt8] = try CS.fromBase64(a0)
    }

    static func call1851(_ a0: [UInt8]) {
        let r: String = CS.hex(a0)
    }

    static func call1852(_ a0: String) throws {
        let r: [UInt8] = try CS.fromHex(a0)
    }

    static func call1853(_ a0: [UInt8]) {
        let r: String = CS.hex(a0, "-")
    }

    static func call1854() {
        let r = StringBuilder()
    }

    static func call1855() {
        let r = StringBuilder()
    }

    static func call1856(_ a0: String) {
        let r = StringBuilder(a0)
    }

    static func call1857(_ me: StringBuilder, _ a0: String) {
        let r: StringBuilder = me.append(a0)
    }

    static func call1858(_ me: StringBuilder, _ a0: Unicode.Scalar, _ a1: Int) {
        let r: StringBuilder = me.append(String(repeating: String(a0), count: a1))
    }

    static func call1859(_ me: StringBuilder, _ a0: String, _ a1: Int, _ a2: Int) {
        let r: StringBuilder = me.append(CS.substring(a0, a1, a2))
    }

    static func call1860(_ me: StringBuilder) {
        let r: StringBuilder = me.append("\n")
    }

    static func call1861(_ me: StringBuilder, _ a0: String) {
        let r: StringBuilder = me.append(a0 + "\n")
    }

    static func call1862(_ me: StringBuilder, _ a0: String, _ a1: Any?) {
        let r: StringBuilder = me.append(CS.formatText(a0, [a1]))
    }

    static func call1863(_ me: StringBuilder, _ a0: String, _ a1: Any?, _ a2: Any?) {
        let r: StringBuilder = me.append(CS.formatText(a0, [a1, a2]))
    }

    static func call1864(_ me: StringBuilder, _ a0: String, _ a1: [Any]) {
        let r: StringBuilder = me.append(CS.formatText(a0, a1))
    }

    static func call1865(_ me: StringBuilder, _ a0: Int, _ a1: String) {
        let r: StringBuilder = me.insert(a0, a1)
    }

    static func call1866(_ me: StringBuilder, _ a0: Int, _ a1: Int) {
        let r: StringBuilder = me.remove(a0, a1)
    }

    static func call1867(_ me: StringBuilder, _ a0: String, _ a1: String) {
        let r: StringBuilder = me.replace(a0, a1)
    }

    static func call1868(_ me: StringBuilder, _ a0: Unicode.Scalar, _ a1: Unicode.Scalar) {
        let r: StringBuilder = me.replace(String(a0), String(a1))
    }

    static func call1869(_ me: StringBuilder) {
        let r: StringBuilder = me.clear()
    }

    static func call1870(_ me: StringBuilder) {
        let r: String = me.text
    }

    static func call1871(_ me: StringBuilder, _ a0: Int, _ a1: Int) {
        let r: String = CS.substring(me.text, a0, a1)
    }

    static func call1872(_ me: StringBuilder) {
        let r: Int = me.length
    }

    static func call1873(_ me: StringBuilder, _ v: Int) {
        me.length = v
    }

    static func call1874(_ me: StringBuilder, _ a0: Int) {
        let r: Unicode.Scalar = CS.at(me.text, a0)
    }

    static func call1875() {
        let r: String.Encoding = String.Encoding.utf8
    }

    static func call1876() {
        let r: String.Encoding = String.Encoding.utf8
    }

    static func call1877() {
        let r: String.Encoding = String.Encoding.ascii
    }

    static func call1878() {
        let r: String.Encoding = String.Encoding.utf16LittleEndian
    }

    static func call1879() {
        let r: String.Encoding = String.Encoding.isoLatin1
    }

    static func call1880(_ me: String.Encoding, _ a0: String) {
        let r = [UInt8](a0.data(using: me, allowLossyConversion: true) ?? Data())
    }

    static func call1881(_ me: String.Encoding, _ a0: [UInt8]) {
        let r: String = CS.decode(a0, me)
    }

    static func call1882(_ me: String.Encoding, _ a0: [UInt8], _ a1: Int, _ a2: Int) {
        let r: String = CS.decode(Array(a0[a1..<a1 + a2]), me)
    }

    static func call1883(_ me: String.Encoding, _ a0: String) {
        let r: Int = a0.lengthOfBytes(using: me)
    }

    static func call1884() {
        let r = String.Encoding.utf8
    }

    static func call1885() {
        let r = String.Encoding.utf8
    }

    static func call1886(_ a: String.Encoding) {
    }

    static func call1887() {
        print()
    }

    static func call1888(_ a0: Bool) {
        print(CS.str(a0))
    }

    static func call1889(_ a0: [Unicode.Scalar]) {
        print(CS.text(a0))
    }

    static func call1890(_ a0: String, _ a1: Any?) {
        print(CS.formatText(a0, [a1]))
    }

    static func call1891(_ a0: String, _ a1: Any?, _ a2: Any?) {
        print(CS.formatText(a0, [a1, a2]))
    }

    static func call1892(_ a0: String, _ a1: Any?, _ a2: Any?, _ a3: Any?) {
        print(CS.formatText(a0, [a1, a2, a3]))
    }

    static func call1893(_ a0: String, _ a1: [Any]) {
        print(CS.formatText(a0, a1))
    }

    static func call1894(_ a0: Bool) {
        print(CS.str(a0), terminator: "")
    }

    static func call1895(_ a0: String, _ a1: Any?) {
        print(CS.formatText(a0, [a1]), terminator: "")
    }

    static func call1896(_ a0: String, _ a1: Any?, _ a2: Any?) {
        print(CS.formatText(a0, [a1, a2]), terminator: "")
    }

    static func call1897(_ a0: String, _ a1: [Any]) {
        print(CS.formatText(a0, a1), terminator: "")
    }

    static func call1898() {
        let r: String? = CS.inputLine()
    }

    static func call1899() {
        let r: ConsoleKeyInfo = CS.inputKey()
    }

    static func call1900(_ me: ConsoleKeyInfo) {
        let r: Unicode.Scalar = me.keyChar
    }

    static func call1901() {
        print("\u{1B}[2J", terminator: "")
    }

    static func call1902() {
        CS.unused(nil)
    }

    static func call1903(_ a0: String) {
        print(a0)
    }

    static func call1904(_ a0: Any?) {
        print(CS.str(a0))
    }

    static func call1905(_ a0: String) {
        print(a0)
    }

    static func call1906(_ a0: Bool) {
        CS.check(a0, nil)
    }

    static func call1907(_ a0: Bool, _ a1: String) {
        CS.check(a0, a1)
    }

    static func call1908(_ a: Int) {
    }

    static func call1909(_ a: Int) {
    }

    static func call1910(_ a: Int16) {
    }

    static func call1911(_ a: UInt8) {
    }

    static func call1912(_ a: Int8) {
    }

    static func call1913(_ a: UInt16) {
    }

    static func call1914(_ a: UInt32) {
    }

    static func call1915(_ a: UInt64) {
    }

    static func call1916(_ a: Double) {
    }

    static func call1917(_ a: Float) {
    }

    static func call1918(_ a: Decimal) {
    }

    static func call1919(_ a: Bool) {
    }

    static func call1920(_ a: Unicode.Scalar) {
    }

    static func call1921(_ a: String) {
    }

    static func call1922(_ a: Any?) {
    }

    static func call1923(_ a: Date) {
    }

    static func call1924(_ a: Date) {
    }

    static func call1925(_ a: TimeSpan) {
    }

    static func call1926(_ a: DayOfWeek) {
    }

    static func call1927(_ a: UUID) {
    }

    static func call1928(_ a: URL) {
    }

    static func call1929(_ a: CSRandom) {
    }

    static func call1930(_ a: Any.Type) {
    }

    static func call1931(_ a: Exception) {
    }

    static func call1932(_ a: EventArgs) {
    }

    static func call1933(_ a: @escaping EventHandler) {
    }

    static func call1934(_ a: IDisposable) {
    }

    static func call1935(_ a: StringComparison) {
    }

    static func call1936(_ a: StringSplitOptions) {
    }

    static func call1937(_ a: MidpointRounding) {
    }

    static func call1938(_ a: SpecialFolder) {
    }

    static func call1939(_ a: ConsoleKeyInfo) {
    }

    static func call1940(_ a: ConsoleColor) {
    }

    static func call1941(_ a: Locale) {
    }

    static func call1942(_ a: Locale) {
    }

    static func call1943(_ a: Locale) {
    }

    static func call1944(_ a: Locale) {
    }

    static func call1945(_ a: NumberStyles) {
    }

    static func call1946(_ a: StringBuilder) {
    }

    static func call1947(_ a: String.Encoding) {
    }

    static func call1948(_ a: [String]) {
    }

    static func call1949(_ a: [String]) {
    }

    static func call1950(_ a: [String]) {
    }

    static func call1951(_ a: [String]) {
    }

    static func call1952(_ a: [String]) {
    }

    static func call1953(_ a: [String]) {
    }

    static func call1954(_ a: CSIterator) {
    }

    static func call1955(_ me: CSIterator) {
        let r: String = me.current as! String
    }

    static func call1956(_ a: [Int: String]) {
    }

    static func call1957(_ a: [Int: String]) {
    }

    static func call1958(_ a: [Int: String]) {
    }

    static func call1959(_ a: Set<String>) {
    }

    static func call1960(_ a: Set<String>) {
    }

    static func call1961(_ a: (key: Int, value: String)) {
    }

    static func call1962(_ a: [String]) {
    }

    static func call1963(_ a: [String]) {
    }

    static func call1964(_ a: [String]) {
    }

    static func call1965(_ a: [String]) {
    }

    static func call1966(_ a: [String]) {
    }

    static func call1967(_ a: CSOrdered<String>) {
    }

    static func call1968(_ a: CSGroup<Int, String>) {
    }

    static func call1969(_ a: RegistryKey) {
    }

    static func call1970(_ a: RegistryValueKind) {
    }

    static func call1971() {
        let r: RegistryValueKind = RegistryValueKind.dWord
    }

    static func call1972() {
        let r: RegistryValueKind = RegistryValueKind.qWord
    }

    static func call1973() {
        let r: RegistryValueKind = RegistryValueKind.multiString
    }

    static func call1974() {
        let r: RegistryValueKind = RegistryValueKind.expandString
    }

    static func call1975() {
        let r: RegistryKey = RegistryKey.currentUser
    }

    static func call1976() {
        let r: RegistryKey = RegistryKey.localMachine
    }

    static func call1977() {
        let r: RegistryKey = RegistryKey.classesRoot
    }

    static func call1978() {
        let r: RegistryKey = RegistryKey.users
    }

    static func call1979() {
        let r: RegistryKey = RegistryKey.currentConfig
    }

    static func call1980(_ me: RegistryKey, _ a0: String) {
        let r: RegistryKey? = me.openSubKey(a0)
    }

    static func call1981(_ me: RegistryKey, _ a0: String, _ a1: Bool) {
        let r: RegistryKey? = me.openSubKey(a0, a1)
    }

    static func call1982(_ me: RegistryKey, _ a0: String) {
        let r: RegistryKey = me.createSubKey(a0)
    }

    static func call1983(_ me: RegistryKey, _ a0: String) {
        let r: RegistryKey = me.createSubKey(a0)
    }

    static func call1984(_ me: RegistryKey) {
        let r: [String] = me.getSubKeyNames()
    }

    static func call1985(_ me: RegistryKey) {
        let r: [String] = me.getValueNames()
    }

    static func call1986(_ me: RegistryKey, _ a0: String) {
        let r: Any? = me.getValue(a0)
    }

    static func call1987(_ me: RegistryKey, _ a0: String, _ a1: Any?) {
        let r: Any? = me.getValue(a0, a1)
    }

    static func call1988(_ me: RegistryKey, _ a0: String, _ a1: Any?) throws {
        try me.setValue(a0, a1)
    }

    static func call1989(_ me: RegistryKey, _ a0: String, _ a1: Any?, _ a2: RegistryValueKind) throws {
        try me.setValue(a0, a1, a2)
    }

    static func call1990(_ me: RegistryKey, _ a0: String) throws {
        let r: RegistryValueKind = try me.getValueKind(a0)
    }

    static func call1991(_ me: RegistryKey, _ a0: String) throws {
        try me.deleteValue(a0)
    }

    static func call1992(_ me: RegistryKey, _ a0: String, _ a1: Bool) throws {
        try me.deleteValue(a0, a1)
    }

    static func call1993(_ me: RegistryKey, _ a0: String) throws {
        try me.deleteSubKey(a0)
    }

    static func call1994(_ me: RegistryKey, _ a0: String, _ a1: Bool) throws {
        try me.deleteSubKey(a0, a1)
    }

    static func call1995(_ me: RegistryKey, _ a0: String) throws {
        try me.deleteSubKeyTree(a0)
    }

    static func call1996(_ me: RegistryKey, _ a0: String, _ a1: Bool) throws {
        try me.deleteSubKeyTree(a0, a1)
    }

    static func call1997(_ me: RegistryKey) {
        let r: String = me.name
    }

    static func call1998(_ me: RegistryKey) {
        let r: Int = me.subKeyCount
    }

    static func call1999(_ me: RegistryKey) {
        let r: Int = me.valueCount
    }

    static func call2000(_ me: RegistryKey) {
        me.close()
    }

    static func call2001(_ me: RegistryKey) {
        me.close()
    }

    static func call2002(_ me: RegistryKey) {
        me.flush()
    }

    static func call2003(_ a: CSProcess) {
    }

    static func call2004(_ a: ProcessStartInfo) {
    }

    static func call2005(_ a: ProcessWindowStyle) {
    }

    static func call2006(_ a: ProcessModule) {
    }

    static func call2007(_ a: FileVersionInfo) {
    }

    static func call2008(_ a: DataReceivedEventArgs) {
    }

    static func call2009(_ a: @escaping (Any?, DataReceivedEventArgs) throws -> Void) {
    }

    static func call2010() {
        let r = CSProcess()
    }

    static func call2011() {
        let r = ProcessStartInfo()
    }

    static func call2012(_ a0: String) {
        let r = ProcessStartInfo(a0)
    }

    static func call2013(_ a0: String, _ a1: String) {
        let r = ProcessStartInfo(a0, a1)
    }

    static func call2014(_ a0: ProcessStartInfo) throws {
        try CSProcess.start(a0)
    }

    static func call2015(_ a0: String) throws {
        try CSProcess.start(a0)
    }

    static func call2016(_ a0: String, _ a1: String) throws {
        try CSProcess.start(a0, a1)
    }

    static func call2017(_ me: CSProcess) throws {
        try me.start()
    }

    static func call2018() {
        let r: CSProcess = CSProcess.current
    }

    static func call2019() {
        let r: [CSProcess] = CSProcess.getProcesses()
    }

    static func call2020(_ a0: String) {
        let r: [CSProcess] = CSProcess.getProcessesByName(a0)
    }

    static func call2021(_ a0: Int) throws {
        let r: CSProcess = try CSProcess.getProcessById(a0)
    }

    static func call2022(_ me: CSProcess) {
        let r: ProcessStartInfo = me.startInfo
    }

    static func call2023(_ me: CSProcess, _ v: ProcessStartInfo) {
        me.startInfo = v
    }

    static func call2024(_ me: CSProcess) {
        let r: Int = me.id
    }

    static func call2025(_ me: CSProcess) {
        let r: String = me.processName
    }

    static func call2026(_ me: CSProcess) {
        let r: Int = me.exitCode
    }

    static func call2027(_ me: CSProcess) {
        let r: Bool = me.hasExited
    }

    static func call2028(_ me: CSProcess) {
        let r: Date = me.startTime
    }

    static func call2029(_ me: CSProcess) {
        let r: Bool = me.enableRaisingEvents
    }

    static func call2030(_ me: CSProcess, _ v: Bool) {
        me.enableRaisingEvents = v
    }

    static func call2031(_ me: CSProcess) {
        let r: StreamReader = me.standardOutput
    }

    static func call2032(_ me: CSProcess) {
        let r: StreamReader = me.standardError
    }

    static func call2033(_ me: CSProcess) {
        let r: StreamWriter = me.standardInput
    }

    static func call2034(_ me: CSProcess) {
        me.waitForExit()
    }

    static func call2035(_ me: CSProcess, _ a0: Int) {
        me.waitForExit(a0)
    }

    static func call2036(_ me: CSProcess) async {
        await me.waitForExit()
    }

    static func call2037(_ me: CSProcess) throws {
        try me.kill()
    }

    static func call2038(_ me: CSProcess) throws {
        try me.kill()
    }

    static func call2039(_ me: CSProcess) {
        me.close()
    }

    static func call2040(_ me: CSProcess) {
        me.refresh()
    }

    static func call2041(_ me: CSProcess) throws {
        try me.beginOutputReadLine()
    }

    static func call2042(_ me: CSProcess) throws {
        try me.beginErrorReadLine()
    }

    static func call2043(_ me: CSProcess) {
        let r: Bool = me.responding
    }

    static func call2044(_ me: CSProcess) {
        let r: String = me.mainWindowTitle
    }

    static func call2045(_ me: CSProcess) {
        let r: ProcessModule = me.mainModule
    }

    static func call2046(_ me: CSProcess) {
        let r: Int = me.workingSet64
    }

    static func call2047(_ me: CSProcess) {
        let r: Int = me.privateMemorySize64
    }

    static func call2048(_ me: CSProcess) {
        let r: Int = me.pagedMemorySize64
    }

    static func call2049(_ me: CSProcess) {
        let r: Int = me.virtualMemorySize64
    }

    static func call2050(_ me: CSProcess) {
        let r: Int = me.nonpagedSystemMemorySize64
    }

    static func call2051(_ me: CSProcess) {
        let r: Int = me.handleCount
    }

    static func call2052(_ me: CSProcess) {
        let r: TimeSpan = me.totalProcessorTime
    }

    static func call2053(_ me: CSProcess, _ h: @escaping (Any?, DataReceivedEventArgs) throws -> Void) {
        me.outputDataReceived.append(h)
    }

    static func call2054(_ me: CSProcess, _ h: @escaping (Any?, DataReceivedEventArgs) throws -> Void) {
        me.errorDataReceived.append(h)
    }

    static func call2055(_ me: CSProcess, _ h: @escaping EventHandler) {
        me.exited.append(h)
    }

    static func call2056(_ me: ProcessModule) {
        let r: String = me.fileName
    }

    static func call2057(_ me: ProcessModule) {
        let r: String = me.moduleName
    }

    static func call2058(_ me: ProcessModule) {
        let r: FileVersionInfo = me.fileVersionInfo
    }

    static func call2059(_ a0: String) {
        let r: FileVersionInfo = FileVersionInfo.getVersionInfo(a0)
    }

    static func call2060(_ me: FileVersionInfo) {
        let r: String = me.companyName
    }

    static func call2061(_ me: FileVersionInfo) {
        let r: String = me.fileDescription
    }

    static func call2062(_ me: FileVersionInfo) {
        let r: String = me.fileVersion
    }

    static func call2063(_ me: FileVersionInfo) {
        let r: String = me.productName
    }

    static func call2064(_ me: FileVersionInfo) {
        let r: String = me.productVersion
    }

    static func call2065(_ me: FileVersionInfo) {
        let r: String = me.fileName
    }

    static func call2066(_ me: DataReceivedEventArgs) {
        let r: String? = me.data
    }

    static func call2067(_ me: ProcessStartInfo) {
        let r: String = me.fileName
    }

    static func call2068(_ me: ProcessStartInfo, _ v: String) {
        me.fileName = v
    }

    static func call2069(_ me: ProcessStartInfo) {
        let r: String = me.arguments
    }

    static func call2070(_ me: ProcessStartInfo, _ v: String) {
        me.arguments = v
    }

    static func call2071(_ me: ProcessStartInfo) {
        var me = me
        let r: [String] = me.argumentList
    }

    static func call2072(_ me: ProcessStartInfo) {
        let r: String = me.workingDirectory
    }

    static func call2073(_ me: ProcessStartInfo, _ v: String) {
        me.workingDirectory = v
    }

    static func call2074(_ me: ProcessStartInfo) {
        let r: String = me.verb
    }

    static func call2075(_ me: ProcessStartInfo, _ v: String) {
        me.verb = v
    }

    static func call2076(_ me: ProcessStartInfo) {
        let r: Bool = me.useShellExecute
    }

    static func call2077(_ me: ProcessStartInfo, _ v: Bool) {
        me.useShellExecute = v
    }

    static func call2078(_ me: ProcessStartInfo) {
        let r: Bool = me.createNoWindow
    }

    static func call2079(_ me: ProcessStartInfo, _ v: Bool) {
        me.createNoWindow = v
    }

    static func call2080(_ me: ProcessStartInfo) {
        let r: Bool = me.redirectStandardOutput
    }

    static func call2081(_ me: ProcessStartInfo, _ v: Bool) {
        me.redirectStandardOutput = v
    }

    static func call2082(_ me: ProcessStartInfo) {
        let r: Bool = me.redirectStandardError
    }

    static func call2083(_ me: ProcessStartInfo, _ v: Bool) {
        me.redirectStandardError = v
    }

    static func call2084(_ me: ProcessStartInfo) {
        let r: Bool = me.redirectStandardInput
    }

    static func call2085(_ me: ProcessStartInfo, _ v: Bool) {
        me.redirectStandardInput = v
    }

    static func call2086(_ me: ProcessStartInfo) {
        let r: String.Encoding? = me.standardOutputEncoding
    }

    static func call2087(_ me: ProcessStartInfo, _ v: String.Encoding) {
        me.standardOutputEncoding = v
    }

    static func call2088(_ me: ProcessStartInfo) {
        let r: String.Encoding? = me.standardErrorEncoding
    }

    static func call2089(_ me: ProcessStartInfo, _ v: String.Encoding) {
        me.standardErrorEncoding = v
    }

    static func call2090(_ me: ProcessStartInfo) {
        let r: ProcessWindowStyle = me.windowStyle
    }

    static func call2091(_ me: ProcessStartInfo, _ v: ProcessWindowStyle) {
        me.windowStyle = v
    }

    static func call2092(_ me: ProcessStartInfo) {
        let r: Bool = me.errorDialog
    }

    static func call2093(_ me: ProcessStartInfo, _ v: Bool) {
        me.errorDialog = v
    }

    static func call2094(_ me: ProcessStartInfo) {
        let r: Bool = me.loadUserProfile
    }

    static func call2095(_ me: ProcessStartInfo, _ v: Bool) {
        me.loadUserProfile = v
    }

    static func call2096(_ me: ProcessStartInfo) {
        let r: String = me.userName
    }

    static func call2097(_ me: ProcessStartInfo, _ v: String) {
        me.userName = v
    }

    static func call2098(_ a: ManagementObjectSearcher) {
    }

    static func call2099(_ a: [ManagementObject]) {
    }

    static func call2100(_ a: ManagementObject) {
    }

    static func call2101(_ a: ManagementObject) {
    }

    static func call2102(_ a: String) {
    }

    static func call2103(_ a: [PropertyData]) {
    }

    static func call2104(_ a: PropertyData) {
    }

    static func call2105(_ a: CimType) {
    }

    static func call2106() {
        let r: CimType = CimType.dateTime
    }

    static func call2107() {
        let r: CimType = CimType.string
    }

    static func call2108(_ a0: String) {
        let r = ManagementObjectSearcher(a0)
    }

    static func call2109(_ a0: String, _ a1: String) {
        let r = ManagementObjectSearcher(a0, a1)
    }

    static func call2110(_ me: ManagementObjectSearcher) {
        let r: [ManagementObject] = me.get()
    }

    static func call2111(_ me: ManagementObject) {
        let r: [PropertyData] = me.properties
    }

    static func call2112(_ me: ManagementObject, _ a0: String) {
        let r: Any? = me[a0]
    }

    static func call2113(_ me: ManagementObject) {
        let r: String = me.className
    }

    static func call2114(_ me: String) {
        let r: String = me
    }

    static func call2115(_ me: ManagementObject) {
        let r: String = me.path
    }

    static func call2116(_ me: String) {
        let r: String = me
    }

    static func call2117(_ me: ManagementObject) {
        me.dispose()
    }

    static func call2118(_ me: PropertyData) {
        let r: String = me.name
    }

    static func call2119(_ me: PropertyData) {
        let r: Any? = me.value
    }

    static func call2120(_ me: PropertyData) {
        let r: CimType = me.type
    }

    static func call2121(_ a0: String) throws {
        let r: Date = try ManagementDateTimeConverter.toDateTime(a0)
    }

    static func call2122(_ a0: String) throws {
        let r: TimeSpan = try ManagementDateTimeConverter.toTimeSpan(a0)
    }

    static func call2123(_ a: BlockingCollection<String>) {
    }

    static func call2124() {
        let r = BlockingCollection<String>()
    }

    static func call2125(_ me: BlockingCollection<String>, _ a0: String) throws {
        try me.add(a0)
    }

    static func call2126(_ me: BlockingCollection<String>) {
        me.completeAdding()
    }

    static func call2127(_ me: BlockingCollection<String>) {
        let r: String = me.take()!
    }

    static func call2128(_ me: BlockingCollection<String>) {
        var a0: String? = nil
        let r: Bool = me.tryTake(&a0)
    }

    static func call2129(_ me: BlockingCollection<String>) {
        let r: Any = me.getConsumingEnumerable()
    }

    static func call2130(_ me: BlockingCollection<String>) {
        let r: Int = me.count
    }

    static func call2131(_ me: BlockingCollection<String>) {
        let r: Bool = me.isCompleted
    }

    static func call2132(_ me: BlockingCollection<String>) {
        let r: Bool = me.isAddingCompleted
    }

    static func call2133(_ me: BlockingCollection<String>) {
        me.dispose()
    }

    static func call2134(_ a0: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: 1)
    }

    static func call2135(_ a0: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: 1)
    }

    static func call2136(_ a0: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: -1)
    }

    static func call2137(_ a0: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: -1)
    }

    static func call2138(_ a0: Int, _ a1: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: a1)
    }

    static func call2139(_ a0: Int, _ a1: Int) {
        var a0 = a0
        let r: Int = CS.interlocked(&a0, add: a1)
    }

    static func call2140(_ a0: Int, _ a1: Int) {
        var a0 = a0
        let r: Int = CS.exchange(&a0, a1)
    }

    static func call2141(_ a0: Int, _ a1: Int) {
        var a0 = a0
        let r: Int = CS.exchange(&a0, a1)
    }

    static func call2142(_ a0: Int, _ a1: Int, _ a2: Int) {
        var a0 = a0
        let r: Int = CS.compareExchange(&a0, a1, a2)
    }

    static func call2143(_ a0: Int, _ a1: Int, _ a2: Int) {
        var a0 = a0
        let r: Int = CS.compareExchange(&a0, a1, a2)
    }

    static func call2144(_ a: Int) {
    }

    static func call2145() {
        let r: Int = 0
    }

    static func call2146() {
        let r: Int = 0
    }

    static func call2147() {
        let r: Int = 0
    }

    static func call2148(_ me: Thread, _ a0: Int) {
        CS.unused(a0)
    }

    static func call2149(_ me: Thread) {
        CS.unused(me)
    }

    static func call2150(_ a: TaskCompletionSource<Void>) {
    }

    static func call2151() {
        let r = TaskCompletionSource<Void>()
    }

    static func call2152(_ me: TaskCompletionSource<Void>) throws {
        try me.setResult(())
    }

    static func call2153(_ me: TaskCompletionSource<Void>) {
        let r: Bool = me.trySetResult(())
    }

    static func call2154(_ me: TaskCompletionSource<Void>, _ a0: Exception) throws {
        try me.setException(a0)
    }

    static func call2155(_ me: TaskCompletionSource<Void>, _ a0: Exception) {
        let r: Bool = me.trySetException(a0)
    }

    static func call2156(_ me: TaskCompletionSource<Void>) throws {
        try me.setCanceled()
    }

    static func call2157(_ me: TaskCompletionSource<Void>) {
        let r: Bool = me.trySetCanceled()
    }

    static func call2158(_ me: TaskCompletionSource<Void>) {
        let r: Task<Void, Error> = me.task
    }

    static func call2159(_ me: Task<Int, Error>) throws {
        let r: Int = try CS.wait(me)
    }

    static func call2160(_ me: Task<Void, Error>) throws {
        try CS.wait(me)
    }

    static func call2161(_ me: Task<Void, Error>, _ a0: Int) throws {
        try CS.wait(me, a0)
    }

    static func call2162(_ a: CSFormattable) {
    }

    static func call2163(_ me: CSFormattable, _ a0: String) {
        let r: String = CS.formatted(me, a0)
    }

    static func call2164(_ a: CSEnumValue) {
    }

    static func call2165() {
        let r: ConsoleColor = CS.consoleColor
    }

    static func call2166(_ v: ConsoleColor) {
        CS.consoleColor = v
    }

    static func call2167() {
        let r: ConsoleColor = CS.consoleBackground
    }

    static func call2168(_ v: ConsoleColor) {
        CS.consoleBackground = v
    }

    static func call2169(_ a: IPAddress) {
    }

    static func call2170(_ a0: String) throws {
        let r: IPAddress = try IPAddress.parse(a0)
    }

    static func call2171(_ a0: String) {
        var a1: IPAddress? = nil
        let r: Bool = IPAddress.tryParse(a0, &a1)
    }

    static func call2172() {
        let r: IPAddress = IPAddress.loopback
    }

    static func call2173() {
        let r: IPAddress = IPAddress.any
    }

    static func call2174() {
        let r: IPAddress = IPAddress.ipv6Loopback
    }

    static func call2175(_ me: IPAddress) {
        let r: String = me.description
    }

    static func call2176(_ a: DataTable) {
    }

    static func call2177(_ a: DataRow) {
    }

    static func call2178(_ a: DataColumn) {
    }

    static func call2179(_ a: [DataColumn]) {
    }

    static func call2180(_ a: [DataRow]) {
    }

    static func call2181() {
        let r = DataTable()
    }

    static func call2182(_ a0: String) {
        let r = DataTable(a0)
    }

    static func call2183(_ me: DataTable) {
        let r: [DataColumn] = me.columns
    }

    static func call2184(_ me: DataTable) {
        let r: [DataRow] = me.rows
    }

    static func call2185(_ me: DataTable) {
        let r: String = me.tableName
    }

    static func call2186(_ me: DataTable, _ v: String) {
        me.tableName = v
    }

    static func call2187(_ me: DataTable) {
        let r: DataRow = me.newRow()
    }

    static func call2188(_ me: DataRow) {
        let r: DataTable = me.table
    }

    static func call2189(_ me: DataRow, _ a0: String) {
        let r: Any? = me[a0]
    }

    static func call2190(_ me: DataRow, _ a0: String, _ v: Any?) {
        me[a0] = v
    }

    static func call2191(_ me: [DataColumn], _ a0: String) {
        let r: Bool = me.contains(where: { c in c.columnName.lowercased() == a0.lowercased() })
    }

    static func call2192(_ me: [DataRow]) {
        let r: Int = me.count
    }

    static func call2193(_ me: DataColumn) {
        let r: String = me.columnName
    }

    static func call2194(_ a: Int) {
    }

    static func call2195(_ a: Int) {
    }

    static func call2196() {
        let r: Int = 0
    }

    static func call2197() {
        let r: Int = 0
    }

    static func call2198(_ a0: XmlNode) throws {
        let r: Any = try CSXaml.load(a0)
    }

    static func call2199(_ a0: String) throws {
        let r: Any = try CSXaml.load(a0)
    }

    static func call2200(_ a: XmlNode) {
    }

    static func call2201(_ a: XmlNode) {
    }

    static func call2202(_ a0: XmlNode) {
        let r = a0
    }

    static func call2203(_ a: CSBrushConverter) {
    }

    static func call2204(_ a: CSBrushConverter) {
    }

    static func call2205() {
        let r = CSBrushConverter()
    }

    static func call2206() {
        let r = CSBrushConverter()
    }

    static func call2207(_ a0: String) throws {
        let r: Any = try CSBrush.parse(a0)
    }

    static func call2208(_ a: CSBrush) {
    }

    static func call2209(_ a: CSBrush) {
    }

    static func call2210(_ a: CSBrush) {
    }

    static func call2211(_ a0: CSBrush) {
        let r = a0
    }

    static func call2212(_ a: CSXamlNode) {
    }

    static func call2213(_ a: CSVisualBrush) {
    }

    static func call2214(_ a0: CSXamlNode) {
        let r = CSVisualBrush(a0)
    }

    static func call2215(_ a: CSDrawingVisual) {
    }

    static func call2216() {
        let r = CSDrawingVisual()
    }

    static func call2217(_ me: CSDrawingVisual) {
        let r: CSDrawingContext = me.renderOpen()
    }

    static func call2218(_ a: CSDrawingContext) {
    }

    static func call2219(_ me: CSDrawingContext, _ a0: CSBrush, _ a2: CGRect) {
        me.drawRectangle(a0, a2)
    }

    static func call2220(_ me: CSDrawingContext) {
        me.close()
    }

    static func call2221(_ a: Int) {
    }

    static func call2222() {
        let r: Int = 0
    }

    static func call2223() {
        let r: Int = 0
    }

    static func call2224() {
        let r: Int = 0
    }

    static func call2225() {
        let r: Int = 0
    }

    static func call2226(_ a: CSBitmap) {
    }

    static func call2227(_ a: CSBitmap) {
    }

    static func call2228(_ a: CSBitmap) {
    }

    static func call2229(_ a0: Int, _ a1: Int) {
        let r = CSBitmap(a0, a1)
    }

    static func call2230(_ me: CSBitmap, _ a0: CSXamlNode) throws {
        try me.render(a0)
    }

    static func call2231(_ a0: CSBitmap) {
        let r: CSBitmap = a0
    }

    static func call2232(_ a: CSPngEncoder) {
    }

    static func call2233(_ a: CSPngEncoder) {
    }

    static func call2234() {
        let r = CSPngEncoder()
    }

    static func call2235(_ me: CSPngEncoder) {
        let r: Any = me.frames
    }

    static func call2236(_ me: CSPngEncoder, _ a0: CSStream) throws {
        try me.save(a0)
    }

    static func call2237(_ a: CSBrushConverter) {
    }

    static func call2238(_ me: CSBrushConverter, _ a0: Any?) throws {
        let r: Any = try me.convertFrom(a0!)
    }

    static func call2239(_ me: CSBrushConverter, _ a0: String) throws {
        let r: Any = try me.convertFromString(a0)
    }

    static func call2240(_ a: CGPoint) {
    }

    static func call2241(_ a0: Double, _ a1: Double) {
        let r = CGPoint(x: a0, y: a1)
    }

    static func call2242(_ me: CGPoint) {
        let r: Double = Double(me.x)
    }

    static func call2243(_ me: CGPoint) {
        let r: Double = Double(me.y)
    }

    static func call2244(_ a: CGRect) {
    }

    static func call2245(_ a0: Double, _ a1: Double, _ a2: Double, _ a3: Double) {
        let r = CGRect(x: a0, y: a1, width: a2, height: a3)
    }

    static func call2246(_ a: String) {
    }

    static func call2247() {
        let r: String = "None"
    }

    static func call2248() {
        let r: String = "Arrow"
    }

    static func call2249() {
        let r: String = "Hand"
    }

    static func call2250() {
        let r: String = "Wait"
    }

    static func call2251(_ a: CSXamlNode) {
    }

    static func call2252(_ a: CSXamlNode) {
    }

    static func call2253(_ a: CSXamlNode) {
    }

    static func call2254(_ a: CSXamlNode) {
    }

    static func call2255(_ a: CSXamlNode) {
    }

    static func call2256(_ a: CSXamlNode) {
    }

    static func call2257(_ a: CSXamlNode) {
    }

    static func call2258(_ a: CSXamlNode) {
    }

    static func call2259(_ a: CSXamlNode) {
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    static func delay(_ milliseconds: Int, _ token: CancellationToken) async throws {
        let end = Date().addingTimeInterval(Double(milliseconds) / 1000)
        while Date() < end {
            try token.throwIfCancellationRequested()
            try await Task.sleep(nanoseconds: UInt64(Swift.max(0, Swift.min(0.05, end.timeIntervalSinceNow)) * 1_000_000_000))
        }
        try token.throwIfCancellationRequested()
    }

    static func whenAll<T>(_ tasks: [Task<T, Error>]) async throws -> [T] {
        var results = [T]()
        for task in tasks { results.append(try await task.value) }
        return results
    }
    static func whenAll(_ tasks: [Task<Void, Error>]) async throws { for task in tasks { try await task.value } }

    static func quiet(_ work: @escaping () throws -> Void) -> () -> Void { return { try! work() } }

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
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

    static func place<T>(_ list: [T], _ item: Any?) -> Int { return list.firstIndex { CS.same($0, item) } ?? -1 }

    static func copyItems<T>(_ from: [T], _ start: Int, _ to: inout [T], _ place: Int, _ count: Int) throws {
        if start < 0 || place < 0 || count < 0 || start + count > from.count || place + count > to.count { throw ArgumentException("Source array or destination array was not long enough. Check the index and length.") }
        to.replaceSubrange(place..<(place + count), with: from[start..<(start + count)])
    }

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

    /// Type checks while the app runs: IsInstanceOfType, IsAssignableFrom, IsValueType, IsArray, IsEnum.
    static func isInstance(_ v: Any?, _ t: Any.Type) -> Bool {
        guard let v = CS.plain(v) else { return false }
        func check<T>(_: T.Type) -> Bool { return v is T }
        return _openExistential(t, do: check)
    }
    static func isAssignable(_ a: Any.Type, to b: Any.Type) -> Bool {
        func outer<B>(_: B.Type) -> Bool {
            func inner<A>(_: A.Type) -> Bool { return A.self is B.Type }
            return _openExistential(a, do: inner)
        }
        return a == b || _openExistential(b, do: outer)
    }
    static func isArrayType(_ t: Any.Type) -> Bool { return t is CSArrayType.Type }
    static func isEnumType(_ t: Any.Type) -> Bool { return t is CSEnumValue.Type }
    static func elementType(_ t: Any.Type) -> Any.Type? { return (t as? CSArrayType.Type)?.csElement }
    static func wrappedType(_ t: Any.Type) -> Any.Type? { return (t as? CSOptionalType.Type)?.csWrapped }

    /// Enum.Parse(typeof(X), text): X must be an enum of the program, or one of the helpers.
    static func parseEnumType(_ t: Any.Type, _ text: String, _ ignoreCase: Bool = true) throws -> Any {
        guard let e = t as? CSEnumValue.Type else { throw ArgumentException("Type provided must be an Enum.") }
        return try e.csParse(text)
    }

    static func isPrimitive(_ type: Any.Type) -> Bool {
        let all: [Any.Type] = [Bool.self, Unicode.Scalar.self, Int.self, Int8.self, Int16.self, UInt8.self, UInt16.self, UInt32.self, UInt64.self, Double.self, Float.self]
        return all.contains { $0 == type }
    }

    static func order<T: Comparable>(_ a: T, _ b: T) -> Int { return a < b ? -1 : a == b ? 0 : 1 }

    static func oneChar(_ text: String) throws -> Unicode.Scalar {
        guard let c = text.unicodeScalars.first, text.unicodeScalars.count == 1 else { throw FormatException("String must be exactly one character long.") }
        return c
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

    static func realNumber(_ value: Any?) throws -> Double {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Double { return d }
        if let f = v as? Float { return Double(f) }
        if let d = v as? Decimal { return CS.double(d) }
        if let s = v as? String { return try CS.parseDouble(s) }
        return Double(try CS.wholeNumber(v))
    }

    static func exactNumber(_ value: Any?) throws -> Decimal {
        guard let v = CS.plain(value) else { return 0 }
        if let d = v as? Decimal { return d }
        if let s = v as? String { return try CS.parseDecimal(s) }
        if v is Double || v is Float { return Decimal(string: "\(v)") ?? 0 }
        return Decimal(try CS.wholeNumber(v))
    }

    static func char(_ code: Int) -> Unicode.Scalar { return Unicode.Scalar(UInt32(truncatingIfNeeded: code)) ?? "\u{FFFD}" }

    static func parseDecimal(_ text: String) throws -> Decimal {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard CS.toDouble(t) != nil, let n = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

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

    static func lastIndexOfAny(_ s: String, _ chars: [Unicode.Scalar]) -> Int { return Array(s.unicodeScalars).lastIndex(where: { chars.contains($0) }) ?? -1 }

    static func environment(_ name: String) -> String? { return getenv(name).map { String(cString: $0) } }

    static func setEnvironment(_ name: String, _ value: String?) { if let v = value, v != "" { setenv(name, v, 1) } else { unsetenv(name) } }

    static func allEnvironment() -> Hashtable {
        let all = Hashtable()
        for (k, v) in ProcessInfo.processInfo.environment.sorted(by: { $0.key < $1.key }) { all.put(k, v) }
        return all
    }

    static func expandEnvironment(_ text: String) -> String {
        let parts = text.components(separatedBy: "%")
        var out = parts[0], i = 1
        while i < parts.count {
            if i + 1 < parts.count, let v = CS.environment(parts[i]) { out += v + parts[i + 1]; i += 2 } else { out += "%" + parts[i]; i += 1 }
        }
        return out
    }

    static func systemVersion() -> CSVersion {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return CSVersion(v.majorVersion, v.minorVersion, v.patchVersion, 0)
    }

    static func consoleWriter() -> StreamWriter { return StreamWriter(put: { print($0, terminator: "") }, save: { }, done: { }) }

    // ---- JSON without a class ----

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

    static func rethrow(_ error: Error) throws { throw error }

    /// What is left in a stream, as text.
    static func rest(_ stream: CSStream, _ encoding: String.Encoding = .utf8) throws -> String {
        let all = MemoryStream()
        try stream.copy(to: all)
        let text = CS.decode(all.bytes, encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(String.UnicodeScalarView(text.unicodeScalars.dropFirst())) : text
    }

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    static func streamWriter(_ stream: CSStream, _ encoding: String.Encoding = .utf8) -> StreamWriter {
        return StreamWriter(put: { try! stream.put([UInt8]($0.data(using: encoding, allowLossyConversion: true) ?? Data())) }, save: { stream.flush() }, done: { stream.close() })
    }

    // ---- files and folders as objects ----

    static func lines(_ text: String) -> [String] {
        var all = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
        if all.last == "" { all.removeLast() }
        return all
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
    }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        // chrome.exe and msedge.exe are there in every app: starting one opens the in-app browser.
        let exe = (p.replacingOccurrences(of: "\\", with: "/") as NSString).lastPathComponent.lowercased()
        if ["chrome.exe", "msedge.exe"].contains(exe) { return true }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
    }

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

    static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

    static func moveFolder(_ from: String, _ to: String) throws {
        if !CS.folderExists(from) && !CS.fileExists(from) { throw DirectoryNotFoundException("Could not find a part of the path '" + from + "'.") }
        if CS.folderExists(to) || CS.fileExists(to) { throw IOException("Cannot create '" + to + "' because a file or directory with the same name already exists.") }
        do { try FileManager.default.moveItem(atPath: from, toPath: to) } catch { throw IOException(error.localizedDescription) }
    }

    static func unused(_ value: Any?) { }

    static func htmlDecode(_ text: String) -> String {
        let names: [String: String] = [
            "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": "\u{A0}", "copy": "\u{A9}", "reg": "\u{AE}", "trade": "\u{2122}", "euro": "\u{20AC}", "pound": "\u{A3}", "cent": "\u{A2}", "deg": "\u{B0}",
            "middot": "\u{B7}", "bull": "\u{2022}", "hellip": "\u{2026}", "ndash": "\u{2013}", "mdash": "\u{2014}", "lsquo": "\u{2018}", "rsquo": "\u{2019}", "ldquo": "\u{201C}", "rdquo": "\u{201D}", "laquo": "\u{AB}", "raquo": "\u{BB}",
            "times": "\u{D7}", "eacute": "\u{E9}", "egrave": "\u{E8}", "agrave": "\u{E0}", "ccedil": "\u{E7}", "ouml": "\u{F6}", "uuml": "\u{FC}", "auml": "\u{E4}", "ntilde": "\u{F1}", "szlig": "\u{DF}"]
        var out = "", rest = Substring(text)
        while let start = rest.firstIndex(of: "&") {
            out += String(rest[..<start])
            rest = rest[rest.index(after: start)...]
            guard let end = rest.prefix(12).firstIndex(of: ";") else { out += "&"; continue }
            let name = String(rest[..<end])
            var found = names[name]
            if name.hasPrefix("#") {
                let code = name.lowercased().hasPrefix("#x") ? UInt32(name.dropFirst(2), radix: 16) : UInt32(name.dropFirst())
                found = code.flatMap { Unicode.Scalar($0) }.map { String(Character($0)) }
            }
            guard let f = found else { out += "&"; continue }
            out += f
            rest = rest[rest.index(after: end)...]
        }
        return out + String(rest)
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

    static func parseQuery(_ text: String) -> NameValueCollection {
        let all = NameValueCollection()
        func plain(_ s: String) -> String { return CS.urlDecode(s.replacingOccurrences(of: "+", with: " ")) }
        for part in (text.hasPrefix("?") ? String(text.dropFirst()) : text).components(separatedBy: "&") where part != "" {
            if let i = part.firstIndex(of: "=") { all.add(plain(String(part[..<i])), plain(String(part[part.index(after: i)...]))) } else { all.add("", plain(part)) }
        }
        return all
    }

    static func urlEncode(_ text: String) -> String {
        return text.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")) ?? text
    }

    static func urlDecode(_ text: String) -> String { return text.removingPercentEncoding ?? text }

    static func htmlEncode(_ text: String) -> String {
        return [("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;")].reduce(text) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }

    /// Dictionaries, arrays and plain values, like JavaScriptSerializer.DeserializeObject.
    static func jsonObject(_ text: String) throws -> Any? {
        func plain(_ v: Any) -> Any? {
            if v is NSNull { return nil }
            if let s = v as? String { return s }
            if let d = v as? [String: Any] { return d.mapValues { plain($0) as Any } }
            if let a = v as? [Any] { return a.map { plain($0) as Any } }
            guard let n = v as? NSNumber else { return nil }
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return n.boolValue }
            if CFNumberIsFloatType(n) { return n.decimalValue }
            return n.intValue
        }
        do { return plain(try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])) } catch { throw ArgumentException("Invalid JSON primitive: " + String(text.prefix(30)) + ".") }
    }

    static func toJson<T: Encodable>(_ value: T, _ options: JsonSerializerOptions?) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = options?.writeIndented == true ? [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes] : [.sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .custom { d, e in var c = e.singleValueContainer(); try c.encode(CS.format(d, "s")) }
        if options?.camelCase == true { encoder.keyEncodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: false) } }
        do { return String(decoding: try encoder.encode(value), as: UTF8.self) } catch { throw JsonException("The object could not be written as JSON: \(error)") }
    }

    static func fromJson<T: Decodable>(_ text: String, _ type: T.Type, _ options: JsonSerializerOptions?) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { d in try CS.parseDate(try d.singleValueContainer().decode(String.self)) }
        // The keys in the Swift type have the C# names, which usually start with a capital.
        if options?.camelCase == true || options?.propertyNameCaseInsensitive == true { decoder.keyDecodingStrategy = .custom { CSJsonKey($0.last!.stringValue, upper: true) } }
        do { return try decoder.decode(type, from: Data(text.utf8)) } catch { throw JsonException("The JSON value could not be converted to \(type): \(error)") }
    }

    /// For "new Person { Name = ... }".
    static func with<T>(_ value: T, _ change: (inout T) throws -> Void) rethrows -> T {
        var copy = value
        try change(&copy)
        return copy
    }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func randomBytes(_ count: Int) -> [UInt8] {
        // The random numbers of iOS itself, which are safe for keys.
        var source = SystemRandomNumberGenerator()
        return (0..<count).map { _ in UInt8.random(in: 0...255, using: &source) }
    }

    static func length(_ s: String) -> Int { return s.unicodeScalars.count }
    static func length<T>(_ grid: CSGrid<T>, _ dimension: Int) -> Int { return dimension == 0 ? grid.rows : grid.columns }
    static func length<T>(_ array: [T], _ dimension: Int) -> Int { return array.count }

    static func sort<T: Comparable>(_ list: inout [T]) { list.sort() }
    static func sort(_ list: inout [String]) { list.sort { CS.compare($0, $1, .currentCulture) < 0 } }
    static func sort<T>(_ list: inout [T], by compare: (T, T) throws -> Int) rethrows { try list.sort { try compare($0, $1) < 0 } }

    static func remove(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, 0, start) + CS.substring(s, start + count) }
    @discardableResult static func remove<T: Equatable>(_ list: inout [T], _ item: T) -> Bool {
        guard let i = list.firstIndex(of: item) else { return false }
        list.remove(at: i)
        return true
    }

    @discardableResult static func removeAll<T>(_ list: inout [T], where test: (T) throws -> Bool) rethrows -> Int {
        let before = list.count
        try list.removeAll(where: test)
        return before - list.count
    }

    static func add<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) throws {
        if dictionary[key] != nil { throw ArgumentException("An item with the same key has already been added. Key: " + CS.str(key)) }
        dictionary[key] = value
    }

    @discardableResult static func tryAdd<K, V>(_ dictionary: inout [K: V], _ key: K, _ value: V) -> Bool {
        if dictionary[key] != nil { return false }
        dictionary[key] = value
        return true
    }

    static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V) -> Bool {
        guard let v = dictionary[key] else { return false }
        value = v
        return true
    }
    static func tryGet<K, V>(_ dictionary: [K: V], _ key: K, _ value: inout V?) -> Bool {
        value = dictionary[key]
        return value != nil
    }

    @discardableResult static func removeWhere<T>(_ set: inout Set<T>, _ test: (T) throws -> Bool) rethrows -> Int {
        let before = set.count
        set = try set.filter { try !test($0) }
        return before - set.count
    }

    static func tryTake<T>(_ list: inout [T], _ item: inout T, first: Bool) -> Bool {
        if list.isEmpty { return false }
        item = first ? list.removeFirst() : list.removeLast()
        return true
    }
    static func tryTake<T>(_ list: inout [T], _ item: inout T?, first: Bool) -> Bool {
        item = list.isEmpty ? nil : first ? list.removeFirst() : list.removeLast()
        return item != nil
    }

    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }

    static func difference(_ a: Date, _ b: Date) -> TimeSpan {
        // C# does not count the hour that summer time skips.
        let (za, zb) = (TimeZone.current.secondsFromGMT(for: a), TimeZone.current.secondsFromGMT(for: b))
        return TimeSpan(a.timeIntervalSince(b) + Double(za - zb))
    }

    static func addDays(_ d: Date, _ days: Double) -> Date {
        let whole = days.rounded(.towardZero)
        return Calendar.current.date(byAdding: .day, value: Int(whole), to: d)!.addingTimeInterval((days - whole) * 86400)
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

    static func daysInMonth(_ year: Int, _ month: Int) -> Int { return Calendar.current.range(of: .day, in: .month, for: CS.date(year, month, 1))!.count }

    static func addTimes(_ times: [TimeSpan]) -> TimeSpan { return TimeSpan(times.reduce(0) { $0 + $1.totalSeconds }) }

    static func floor(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, .down) }

    static func truncate(_ d: Decimal) -> Decimal { return CS.rounded(d, 0, d < 0 ? .up : .down) }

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

    static func guid(_ u: UUID, _ format: String) -> String {
        let t = u.uuidString.lowercased()
        switch format.lowercased() {
        case "n": return t.replacingOccurrences(of: "-", with: "")
        case "b": return "{" + t + "}"
        case "p": return "(" + t + ")"
        default: return t
        }
    }

    static func parseGuid(_ text: String) throws -> UUID {
        var t = text.trimmingCharacters(in: CharacterSet(charactersIn: " {}()"))
        if t.count == 32 {
            let c = Array(t)
            t = [c[0..<8], c[8..<12], c[12..<16], c[16..<20], c[20..<32]].map { String($0) }.joined(separator: "-")
        }
        guard let u = UUID(uuidString: t) else { throw FormatException("Unrecognized Guid format.") }
        return u
    }

    static func hasFlag<T: RawRepresentable>(_ value: T, _ flag: T) -> Bool where T.RawValue == Int { return value.rawValue & flag.rawValue == flag.rawValue }

    static func parseEnum<T: CSEnum>(_ text: String, _ type: T.Type, ignoreCase: Bool = false) throws -> T {
        let name = text.trimmingCharacters(in: .whitespaces)
        if let n = Int(name), let value = T(rawValue: n) { return value }
        for value in T.allCases where value.description == name || ignoreCase && value.description.lowercased() == name.lowercased() { return value }
        throw ArgumentException("Requested value '" + name + "' was not found.")
    }

    static func tryParseEnum<T: CSEnum>(_ text: String?, _ value: inout T, ignoreCase: Bool = false) -> Bool {
        guard let t = text, let v = try? CS.parseEnum(t, T.self, ignoreCase: ignoreCase) else { return false }
        value = v
        return true
    }
    static func tryParseEnum<T: CSEnum>(_ text: String?, _ value: inout T?, ignoreCase: Bool = false) -> Bool {
        value = nil
        guard let t = text, let v = try? CS.parseEnum(t, T.self, ignoreCase: ignoreCase) else { return false }
        value = v
        return true
    }

    static func notNull(_ value: Any?, _ name: String) throws {
        if CS.plain(value) == nil { throw ArgumentNullException(name) }
    }

    static func later<T>(_ work: @escaping () throws -> T) async throws -> T { return try await Task.detached { try work() }.value }

    static func readLines(_ path: String) throws -> [String] { return CS.lines(try CS.readText(path)) }

    static func writeLines(_ path: String, _ lines: [String]) throws { try CS.writeText(path, lines.map { $0 + "\n" }.joined()) }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func appendText(_ path: String, _ text: String) throws {
        try CS.writeText(path, (CS.fileExists(path) ? try CS.readText(path) : "") + text)
    }

    static func deleteFile(_ path: String) throws {
        if !CS.fileExists(path) { return }
        do { try FileManager.default.removeItem(atPath: path) } catch { throw CS.fileError(path, error) }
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

    static func fileDate(_ path: String) throws -> Date {
        do { return try FileManager.default.attributesOfItem(atPath: path)[.modificationDate] as? Date ?? Date.distantPast } catch { throw CS.fileError(path, error) }
    }

    static func folderExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && folder.boolValue
    }

    static func createFolder(_ path: String) throws {
        do { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) } catch { throw IOException(error.localizedDescription) }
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

    static func folders(_ folder: String) throws -> [String] {
        if !CS.folderExists(folder) { throw DirectoryNotFoundException("Could not find a part of the path '" + folder + "'.") }
        return try FileManager.default.contentsOfDirectory(atPath: folder).sorted().map { (folder as NSString).appendingPathComponent($0) }.filter { CS.folderExists($0) }
    }

    static func path(_ parts: [String]) -> String {
        return parts.reduce("") { all, part in part.hasPrefix("/") || all == "" ? part : part == "" ? all : all.hasSuffix("/") ? all + part : all + "/" + part }
    }

    static func changeExtension(_ path: String, _ new: String) -> String {
        return (path as NSString).deletingPathExtension + (new == "" || new.hasPrefix(".") ? new : "." + new)
    }

    static func tempFile() -> String {
        let path = NSTemporaryDirectory() + UUID().uuidString + ".tmp"
        _ = FileManager.default.createFile(atPath: path, contents: nil)
        return path
    }

    static func folder(_ f: SpecialFolder) -> String {
        let place: FileManager.SearchPathDirectory = f == .applicationData || f == .commonApplicationData ? .applicationSupportDirectory : f == .localApplicationData ? .cachesDirectory : .documentDirectory
        let path = NSSearchPathForDirectoriesInDomains(place, .userDomainMask, true)[0]
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return path
    }

    static func query(_ u: URL) -> String { return u.query.map { "?" + $0 } ?? "" }

    /// Where, also with the place of each item: list.Where((x, i) => ...).
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element) throws -> Bool) rethrows -> [S.Element] { return try list.filter(f) }
    static func filter<S: Sequence>(_ list: S, _ f: (S.Element, Int) throws -> Bool) rethrows -> [S.Element] { return try list.enumerated().filter { try f($0.element, $0.offset) }.map { $0.element } }

    static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
    static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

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

    static func toDictionary<T, K: Hashable, V>(_ list: [T], _ key: (T) throws -> K, _ value: (T) throws -> V) throws -> [K: V] {
        var all = [K: V]()
        for item in list { try CS.add(&all, try key(item), try value(item)) }
        return all
    }

    static func first<T>(_ list: [T]) throws -> T {
        guard let x = list.first else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }
    static func first<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
        guard let x = try list.first(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
        return x
    }

    static func last<T>(_ list: [T]) throws -> T {
        guard let x = list.last else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }
    static func last<T>(_ list: [T], _ test: (T) throws -> Bool) throws -> T {
        guard let x = try list.last(where: test) else { throw InvalidOperationException("Sequence contains no matching element") }
        return x
    }

    static func single<T>(_ list: [T]) throws -> T {
        if list.count != 1 { throw InvalidOperationException(list.isEmpty ? "Sequence contains no elements" : "Sequence contains more than one element") }
        return list[0]
    }

    static func singleOrNil<T>(_ list: [T]) throws -> T? { return list.isEmpty ? nil : try CS.single(list) }

    static func itemOrNil<T>(_ list: [T], _ i: Int) -> T? { return list.indices.contains(i) ? list[i] : nil }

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

    static func sum<T, N: Numeric>(_ list: [T], _ f: (T) throws -> N) rethrows -> N { return try list.reduce(0) { $0 + (try f($1)) } }

    static func average<T>(_ list: [T], _ f: (T) throws -> Int) throws -> Double { return try CS.average(list, { Double(try f($0)) }) }
    static func average<T>(_ list: [T], _ f: (T) throws -> Double) throws -> Double {
        if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
        return try CS.sum(list, f) / Double(list.count)
    }
    static func average<T>(_ list: [T], _ f: (T) throws -> Decimal) throws -> Decimal {
        if list.isEmpty { throw InvalidOperationException("Sequence contains no elements") }
        return try CS.sum(list, f) / Decimal(list.count)
    }

    static func min<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
        guard let x = try list.map(f).min(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }

    static func max<T, K: Comparable>(_ list: [T], _ f: (T) throws -> K) throws -> K {
        guard let x = try list.map(f).max(by: { CS.less($0, $1) }) else { throw InvalidOperationException("Sequence contains no elements") }
        return x
    }

    static func aggregate<T>(_ list: [T], _ f: (T, T) throws -> T) throws -> T { return try list.dropFirst().reduce(try CS.first(list), f) }

    static func distinct<T, K: Hashable>(_ list: [T], _ key: (T) throws -> K) rethrows -> [T] {
        var seen = Set<K>()
        return try list.filter { seen.insert(try key($0)).inserted }
    }

    static func intersect<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
        let other = Set(b)
        return CS.distinct(a, { $0 }).filter { other.contains($0) }
    }

    static func except<T: Hashable>(_ a: [T], _ b: [T]) -> [T] {
        let other = Set(b)
        return CS.distinct(a, { $0 }).filter { !other.contains($0) }
    }

    static func chunk<T>(_ list: [T], _ size: Int) -> [[T]] { return stride(from: 0, to: list.count, by: size).map { Array(list[$0..<Swift.min($0 + size, list.count)]) } }

    static func joinLists<A, B, K: Hashable, R>(_ a: [A], _ b: [B], _ keyA: (A) throws -> K, _ keyB: (B) throws -> K, _ result: (A, B) throws -> R) rethrows -> [R] {
        let groups = try Dictionary(grouping: b, by: keyB)
        return try a.flatMap { x in try (groups[try keyA(x)] ?? []).map { try result(x, $0) } }
    }

    static func ofType<T, R>(_ list: [T], _ type: R.Type) -> [R] { return list.compactMap { $0 as? R } }

    static func cast<T, R>(_ list: [T], to type: R.Type) -> [R] { return list.map { $0 as! R } }

    static func ifEmpty<T>(_ list: [T], _ item: T) -> [T] { return list.isEmpty ? [item] : list }

    /// Marshal.SizeOf(typeof(T)): the size of the Swift type, which can differ from the C# struct.
    static func sizeOf(_ t: Any.Type) -> Int {
        func size<T>(_: T.Type) -> Int { return MemoryLayout<T>.size }
        return _openExistential(t, do: size)
    }

    static func at(_ s: String, _ i: Int) -> Unicode.Scalar { return s.unicodeScalars[s.unicodeScalars.index(s.unicodeScalars.startIndex, offsetBy: i)] }

    static func trim(_ s: String, _ chars: [Unicode.Scalar]?, start: Bool = true, end: Bool = true) -> String {
        var u = Substring(s).unicodeScalars
        func out(_ c: Unicode.Scalar) -> Bool { return chars == nil || chars!.isEmpty ? c.properties.isWhitespace : chars!.contains(c) }
        while start, let c = u.first, out(c) { u.removeFirst() }
        while end, let c = u.last, out(c) { u.removeLast() }
        return String(u)
    }

    static func substring(_ s: String, _ start: Int) -> String { return CS.slice(s, start, CS.length(s)) }
    static func substring(_ s: String, _ start: Int, _ count: Int) -> String { return CS.slice(s, start, start + count) }

    /// From one position up to another, without the last one.
    static func slice(_ s: String, _ from: Int, _ to: Int) -> String {
        let u = s.unicodeScalars
        precondition(from >= 0 && to >= from, "Position out of range")
        let a = u.index(u.startIndex, offsetBy: from)
        return String(u[a..<u.index(a, offsetBy: to - from)])
    }

    static func insert(_ s: String, _ at: Int, _ new: String) -> String { return CS.slice(s, 0, at) + new + CS.substring(s, at) }

    static func contains(_ s: String, _ what: String) -> Bool { return CS.indexOf(s, what) >= 0 }

    static func indexOf(_ s: String, _ what: String, from: Int = 0, comparison: StringComparison = .ordinal) -> Int {
        let fold = CS.ignoresCase(comparison)
        return CS.find(Array(s.unicodeScalars).map { fold ? CS.upper($0) : $0 }, Array(what.unicodeScalars).map { fold ? CS.upper($0) : $0 }, from: from)
    }

    static func startsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let n = CS.length(what)
        return CS.length(s) >= n && CS.compare(CS.slice(s, 0, n), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func endsWith(_ s: String, _ what: String, _ comparison: StringComparison = .ordinal) -> Bool {
        let (n, all) = (CS.length(what), CS.length(s))
        return all >= n && CS.compare(CS.slice(s, all - n, all), what, CS.ignoresCase(comparison) ? .ordinalIgnoreCase : .ordinal) == 0
    }

    static func lastIndexOf(_ s: String, _ what: String) -> Int { return CS.find(Array(s.unicodeScalars), Array(what.unicodeScalars), from: 0, backwards: true) }

    static func indexOfAny(_ s: String, _ chars: [Unicode.Scalar]) -> Int { return Array(s.unicodeScalars).firstIndex(where: { chars.contains($0) }) ?? -1 }

    static func replace(_ s: String, _ old: String, _ new: String, _ comparison: StringComparison) -> String {
        return s.replacingOccurrences(of: old, with: new, options: CS.ignoresCase(comparison) ? [.caseInsensitive, .literal] : .literal)
    }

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

    static func padLeft(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) + s }

    static func padRight(_ s: String, _ width: Int, _ with: Unicode.Scalar = " ") -> String { return s + String(repeating: String(with), count: Swift.max(0, width - CS.length(s))) }

    static func isNullOrEmpty(_ s: String?) -> Bool { return s?.isEmpty ?? true }

    static func isNullOrWhiteSpace(_ s: String?) -> Bool { return s?.unicodeScalars.allSatisfy { $0.properties.isWhitespace } ?? true }

    static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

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

    static func text(_ scalars: [Unicode.Scalar]) -> String {
        var s = String.UnicodeScalarView()
        s.append(contentsOf: scalars)
        return String(s)
    }

    /// object.Equals: equal values, or the same object.
    static func same(_ a: Any?, _ b: Any?) -> Bool {
        guard let x = CS.plain(a) else { return CS.plain(b) == nil }
        guard let y = CS.plain(b), type(of: x) == type(of: y) else { return false }
        if let h = x as? AnyHashable, let k = y as? AnyHashable { return h == k }
        return type(of: x) is AnyClass && (x as AnyObject) === (y as AnyObject)
    }

    static func hash(_ value: Any?) -> Int {
        guard let v = CS.plain(value) else { return 0 }
        if let h = v as? AnyHashable { return Int(Int32(truncatingIfNeeded: h.hashValue)) }
        return Int(Int32(truncatingIfNeeded: ObjectIdentifier(v as AnyObject).hashValue))
    }

    /// object.GetType(): the type of what the value holds, not of the optional around it.
    static func typeOf(_ v: Any?) -> Any.Type {
        guard let x = CS.plain(v) else { return Any.self }
        return type(of: x)
    }

    static func isLetterOrDigit(_ c: Unicode.Scalar) -> Bool { return c.properties.isAlphabetic || c.properties.numericType == .decimal }

    static func upper(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.uppercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

    static func lower(_ c: Unicode.Scalar) -> Unicode.Scalar { let u = c.properties.lowercaseMapping.unicodeScalars; return u.count == 1 ? u.first! : c }

    static func parseInt(_ text: String, radix: Int = 10) throws -> Int {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if radix == 16 && t.lowercased().hasPrefix("0x") { t = String(t.dropFirst(2)) }
        guard let n = Int(t, radix: radix) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseDouble(_ text: String) throws -> Double {
        guard let n = CS.toDouble(text) else { throw FormatException("The input string '" + text + "' was not in a correct format.") }
        return n
    }

    static func parseBool(_ text: String) throws -> Bool {
        switch text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "true": return true
        case "false": return false
        default: throw FormatException("String '" + text + "' was not recognized as a valid Boolean.")
        }
    }

    static func int(_ d: Decimal) -> Int { return NSDecimalNumber(decimal: CS.truncate(d)).intValue }

    static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

    static func fromBase64(_ text: String) throws -> [UInt8] {
        guard let d = Data(base64Encoded: text, options: .ignoreUnknownCharacters) else { throw FormatException("The input is not a valid Base-64 string.") }
        return [UInt8](d)
    }

    static func hex(_ bytes: [UInt8], _ separator: String = "") -> String { return bytes.map { String(format: "%02X", $0) }.joined(separator: separator) }

    static func fromHex(_ text: String) throws -> [UInt8] {
        let digits = Array(text)
        var bytes = [UInt8]()
        for i in stride(from: 0, to: digits.count, by: 2) {
            guard i + 1 < digits.count, let b = UInt8(String(digits[i...i + 1]), radix: 16) else { throw FormatException("The input is not a valid hex string.") }
            bytes.append(b)
        }
        return bytes
    }

    static func decode(_ bytes: [UInt8], _ encoding: String.Encoding) -> String {
        return encoding == .utf8 ? String(decoding: bytes, as: UTF8.self) : String(data: Data(bytes), encoding: encoding) ?? String(decoding: bytes, as: UTF8.self)
    }

    /// What the user types. In an iPhone project App.swift has its own readLine, with a box on the screen.
    static func inputLine() -> String? { return readLine() }

    static func inputKey() -> ConsoleKeyInfo { return ConsoleKeyInfo(keyChar: CS.inputLine()?.unicodeScalars.first ?? "\r") }

    static func check(_ ok: Bool, _ text: String? = nil) { assert(ok, text ?? "") }

    /// Interlocked: one lock for all of them, so that two threads never change the number at the same time.
    static let interlockLock = NSLock()
    @discardableResult static func interlocked<T: Numeric>(_ n: inout T, add: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; n += add; return n }
    @discardableResult static func exchange<T>(_ n: inout T, _ value: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; n = value; return old }
    @discardableResult static func compareExchange<T: Equatable>(_ n: inout T, _ value: T, _ comparand: T) -> T { interlockLock.lock(); defer { interlockLock.unlock() }; let old = n; if n == comparand { n = value }; return old }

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

    /// IFormattable.ToString(format, provider).
    static func formatted(_ value: Any, _ format: String?) -> String { return format == nil || format == "" ? CS.str(value) : CS.format(value, format!) }

    /// Console.ForegroundColor and BackgroundColor: kept, but the text in the app has no colors.
    static var consoleColor = ConsoleColor.gray
    static var consoleBackground = ConsoleColor.black

    /// The value without any optionals around it.
    static func plain(_ value: Any?) -> Any? {
        guard let v = value else { return nil }
        let mirror = Mirror(reflecting: v)
        if mirror.displayStyle != .optional { return v }
        return mirror.children.first.flatMap { CS.plain($0.value) }
    }

    static func copyChange() -> Exception { return NotSupportedException("This collection is a copy in Swift, so changing it here would be lost. Use an ArrayList or a Hashtable.") }

    /// The order C# uses: text by the rules of the language, other things by size.
    static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
        if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
        return a < b
    }

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
    }

    static func pbkdf2(_ password: [UInt8], _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName, _ count: Int) throws -> [UInt8] {
        let kind = hash == .sha1 ? kCCPRFHmacAlgSHA1 : hash == .sha256 ? kCCPRFHmacAlgSHA256 : hash == .sha384 ? kCCPRFHmacAlgSHA384 : kCCPRFHmacAlgSHA512
        var out = [UInt8](repeating: 0, count: count)
        let status = CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), password.map { Int8(bitPattern: $0) }, password.count, salt, salt.count, CCPseudoRandomAlgorithm(kind), UInt32(rounds), &out, count)
        if Int(status) != Int(kCCSuccess) { throw CryptographicException("Making the key failed with code \(status).") }
        return out
    }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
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

    static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var (from, to) = (d, Decimal())
        NSDecimalRound(&to, &from, digits, mode)
        return to
    }

    static func find(_ s: [Unicode.Scalar], _ what: [Unicode.Scalar], from: Int, backwards: Bool = false) -> Int {
        let last = s.count - what.count
        if from < 0 || from > last { return -1 }
        let places = backwards ? Array((from...last).reversed()) : Array(from...last)
        for i in places where what.indices.allSatisfy({ s[i + $0] == what[$0] }) { return i }
        return -1
    }

    /// The number after the comma in $"{x,10}".
    static func align(_ s: String, _ width: Int) -> String { return width < 0 ? CS.padRight(s, -width) : CS.padLeft(s, width) }

    /// 1.5e-10 as 0.00000000015
    static func unpowered(_ text: String) -> String {
        let parts = text.lowercased().components(separatedBy: "e")
        return parts.count == 1 ? text : CS.shifted(parts[0], Int(parts[1]) ?? 0)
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

struct CancellationToken: Sendable {
    private let source: CancellationTokenSource?
    init(_ source: CancellationTokenSource? = nil) { self.source = source }
    var isCancellationRequested: Bool { return source?.isCancellationRequested ?? false }
    func throwIfCancellationRequested() throws { if isCancellationRequested { throw OperationCanceledException() } }
}

class CancellationTokenSource: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    init() { }
    init(milliseconds: Int) { cancelAfter(milliseconds) }
    var isCancellationRequested: Bool { lock.lock(); defer { lock.unlock() }; return stopped }
    var token: CancellationToken { return CancellationToken(self) }
    func cancel() { lock.lock(); stopped = true; lock.unlock() }
    func cancelAfter(_ milliseconds: Int) { DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(milliseconds)) { self.cancel() } }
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

struct DictionaryEntry {
    let key: Any, value: Any?
    init(_ key: Any, _ value: Any?) { self.key = key; self.value = CS.plain(value) }
}

/// IEnumerable: anything foreach can go through.
protocol CSItems { var csItems: [Any?] { get } }
extension Array: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Set: CSItems { var csItems: [Any?] { return map { CS.plain($0) } } }
extension Dictionary: CSItems { var csItems: [Any?] { return map { DictionaryEntry($0.key, $0.value) } } }
extension String: CSItems { var csItems: [Any?] { return unicodeScalars.map { $0 as Any? } } }

/// ICollection: a collection that knows its size.
protocol CSCollection: CSItems { var csCount: Int { get } }
extension Array: CSCollection { var csCount: Int { return count } }
extension Set: CSCollection { var csCount: Int { return count } }
extension Dictionary: CSCollection { var csCount: Int { return count } }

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

/// IEnumerator: goes through items by hand.
class CSIterator {
    private let items: [Any?]
    private var at = -1
    init(_ from: CSItems) { items = from.csItems }
    func moveNext() -> Bool { at = Swift.min(at + 1, items.count); return at < items.count }
    var current: Any? { return items.indices.contains(at) ? items[at] : nil }
    func reset() { at = -1 }
}

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

class OrderedDictionary: Hashtable {
    func at(_ i: Int) -> Any? { return csValues[i] }
    func setAt(_ i: Int, _ value: Any?) { put(csKeys[i], value) }
    func insert(_ i: Int, _ key: Any?, _ value: Any?) throws { try addNew(key, value); order.insert(order.removeLast(), at: i) }
    func removeAt(_ i: Int) { drop(csKeys[i]) }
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

/// The empty value of a database.
final class DBNull: CustomStringConvertible {
    static let value = DBNull()
    var description: String { return "" }
}

/// For exceptions that only belong to Windows.
class CSOtherException: Exception, @unchecked Sendable { }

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

class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int, _ aliases: [String: [String]] = [:]) {
        groups = CSGroups(result, text, count, aliases)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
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

class MemoryStream: CSStream {
    private(set) var bytes: [UInt8]
    init(_ bytes: [UInt8] = []) { self.bytes = bytes }
    override var length: Int { return bytes.count }
    override func take(_ count: Int) -> [UInt8] {
        if position >= bytes.count { return [] }
        let part = Array(bytes[position..<Swift.min(bytes.count, position + count)])
        position += part.count
        return part
    }
    override func put(_ new: [UInt8]) {
        if position > bytes.count { bytes += [UInt8](repeating: 0, count: position - bytes.count) }
        bytes.replaceSubrange(position..<Swift.min(bytes.count, position + new.count), with: new)
        position += new.count
    }
    override func setLength(_ count: Int) {
        bytes = count <= bytes.count ? Array(bytes[..<count]) : bytes + [UInt8](repeating: 0, count: count - bytes.count)
        position = Swift.min(position, count)
    }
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

enum SeekOrigin { case begin, current, end }

enum FileMode { case createNew, create, open, openOrCreate, truncate, append }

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

class HttpWebRequest {
    let address: URL
    var method = "GET"
    var timeout = 100_000
    let headers = NameValueCollection()
    var credentials: NetworkCredential?
    private var body: MemoryStream?
    init(_ address: URL) { self.address = address }
    func requestStream() -> CSStream { let b = body ?? MemoryStream(); body = b; return b }
    /// Sends it and waits for the answer.
    func response() throws -> HttpWebResponse {
        var request = URLRequest(url: address)
        request.httpMethod = method
        if timeout > 0 { request.timeoutInterval = Double(timeout) / 1000 }
        if let b = body { request.httpBody = Data(b.bytes) }
        for name in headers.allKeys { request.setValue(headers[name], forHTTPHeaderField: name) }
        if let c = credentials, request.value(forHTTPHeaderField: "Authorization") == nil {
            request.setValue("Basic " + Data((c.userName + ":" + c.password).utf8).base64EncodedString(), forHTTPHeaderField: "Authorization")
        }
        let ready = DispatchSemaphore(value: 0)
        var data: Data?, answer: URLResponse?, problem: Error?
        URLSession.shared.dataTask(with: request) { d, a, p in
            data = d; answer = a; problem = p
            ready.signal()
        }.resume()
        ready.wait()
        if let e = problem { throw WebException((e as? URLError)?.code == .timedOut ? "The operation has timed out" : e.localizedDescription, nil) }
        guard let web = answer as? HTTPURLResponse else { throw WebException("The server gave no answer.", nil) }
        let result = HttpWebResponse(web, [UInt8](data ?? Data()))
        if web.statusCode >= 400 { throw WebException("The remote server returned an error: (\(web.statusCode)) \(result.statusDescription).", result) }
        return result
    }
}

class HttpWebResponse {
    let statusCode: HttpStatusCode, address: URL, headers = NameValueCollection()
    private let bytes: [UInt8]
    init(_ answer: HTTPURLResponse, _ bytes: [UInt8]) {
        statusCode = HttpStatusCode(answer.statusCode)
        address = answer.url!
        self.bytes = bytes
        for (name, value) in answer.allHeaderFields { headers.add("\(name)", "\(value)") }
    }
    var statusDescription: String { return statusCode.rawValue == 200 ? "OK" : HTTPURLResponse.localizedString(forStatusCode: statusCode.rawValue).capitalized }
    var contentType: String { return headers["Content-Type"] ?? "" }
    var contentLength: Int { return bytes.count }
    func stream() -> CSStream { return MemoryStream(bytes) }
    func close() { }
}

class WebException: InvalidOperationException, @unchecked Sendable {
    let response: HttpWebResponse?
    init(_ message: String, _ response: HttpWebResponse?) { self.response = response; super.init(message, nil) }
}

// ---- XML ----

struct HttpStatusCode: RawRepresentable, Hashable, CustomStringConvertible {
    let rawValue: Int
    init(rawValue: Int) { self.rawValue = rawValue }
    init(_ code: Int) { rawValue = code }
    static let ok = HttpStatusCode(200), created = HttpStatusCode(201), accepted = HttpStatusCode(202), noContent = HttpStatusCode(204)
    static let movedPermanently = HttpStatusCode(301), found = HttpStatusCode(302), notModified = HttpStatusCode(304)
    static let badRequest = HttpStatusCode(400), unauthorized = HttpStatusCode(401), forbidden = HttpStatusCode(403), notFound = HttpStatusCode(404)
    static let methodNotAllowed = HttpStatusCode(405), requestTimeout = HttpStatusCode(408), conflict = HttpStatusCode(409), tooManyRequests = HttpStatusCode(429)
    static let internalServerError = HttpStatusCode(500), badGateway = HttpStatusCode(502), serviceUnavailable = HttpStatusCode(503), gatewayTimeout = HttpStatusCode(504)
    var description: String {
        if rawValue == 200 { return "OK" }
        return HTTPURLResponse.localizedString(forStatusCode: rawValue).capitalized.replacingOccurrences(of: " ", with: "")
    }
}

// ---- JSON ----

class JsonSerializerOptions {
    var writeIndented = false
    var propertyNameCaseInsensitive = false
    var camelCase = false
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

class XmlText: XmlNode { override var outerXml: String { return escaped(value ?? "") } }

class XmlCDataSection: XmlNode { override var outerXml: String { return "<![CDATA[" + (value ?? "") + "]]>" } }

class XmlAttribute: XmlNode { override var outerXml: String { return name + "=\"" + escaped(value ?? "").replacingOccurrences(of: "\"", with: "&quot;") + "\"" } }

class XmlException: Exception, @unchecked Sendable { }

/// MD5, SHA256 and others as an object.
class HashAlgorithm {
    private let work: ([UInt8]) -> [UInt8]
    init(_ work: @escaping ([UInt8]) -> [UInt8]) { self.work = work }
    static func md5() -> HashAlgorithm { return HashAlgorithm { Array(Insecure.MD5.hash(data: $0)) } }
    static func sha1() -> HashAlgorithm { return HashAlgorithm { Array(Insecure.SHA1.hash(data: $0)) } }
    static func sha256() -> HashAlgorithm { return HashAlgorithm { Array(SHA256.hash(data: $0)) } }
    static func sha512() -> HashAlgorithm { return HashAlgorithm { Array(SHA512.hash(data: $0)) } }
    static func hmac256(_ key: [UInt8]) -> HashAlgorithm { return HashAlgorithm { Array(HMAC<SHA256>.authenticationCode(for: $0, using: SymmetricKey(data: key))) } }
    func computeHash(_ bytes: [UInt8]) -> [UInt8] { return work(bytes) }
    func computeHash(_ bytes: [UInt8], _ offset: Int, _ count: Int) -> [UInt8] { return work(Array(bytes[offset..<(offset + count)])) }
    func computeHash(_ stream: CSStream) throws -> [UInt8] {
        let all = MemoryStream()
        try stream.copy(to: all)
        return work(all.bytes)
    }
}

class Aes {
    var key = CS.randomBytes(32), iv = CS.randomBytes(16), mode = CipherMode.cbc, padding = PaddingMode.pkcs7
    var keySize: Int { get { return key.count * 8 } set { key = CS.randomBytes(newValue / 8) } }
    func encryptor(_ key: [UInt8]? = nil, _ iv: [UInt8]? = nil) -> CSCipher { return CSCipher(true, key ?? self.key, iv ?? self.iv, mode, padding) }
    func decryptor(_ key: [UInt8]? = nil, _ iv: [UInt8]? = nil) -> CSCipher { return CSCipher(false, key ?? self.key, iv ?? self.iv, mode, padding) }
}

/// Makes a key from a password.
class Rfc2898DeriveBytes {
    private let password: [UInt8], salt: [UInt8], rounds: Int, hash: HashAlgorithmName
    private var used = 0
    init(_ password: [UInt8], _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName = .sha1) {
        self.password = password; self.salt = salt; self.rounds = rounds; self.hash = hash
    }
    convenience init(_ password: String, _ salt: [UInt8], _ rounds: Int, _ hash: HashAlgorithmName = .sha1) { self.init(Array(password.utf8), salt, rounds, hash) }
    /// The next bytes: calling it twice does not give the same ones.
    func getBytes(_ count: Int) throws -> [UInt8] {
        used += count
        return Array(try CS.pbkdf2(password, salt, rounds, hash, used).suffix(count))
    }
}

/// RandomNumberGenerator
class CSRandomBytes {
    func fill(_ bytes: inout [UInt8]) { bytes = CS.randomBytes(bytes.count) }
}

class CryptographicException: Exception, @unchecked Sendable { }

/// ICryptoTransform for AES, with the encryption of iOS itself.
class CSCipher {
    private let encrypt: Bool, key: [UInt8], iv: [UInt8], mode: CipherMode, padding: PaddingMode
    init(_ encrypt: Bool, _ key: [UInt8], _ iv: [UInt8], _ mode: CipherMode, _ padding: PaddingMode) {
        self.encrypt = encrypt; self.key = key; self.iv = iv; self.mode = mode; self.padding = padding
    }
    func transformFinalBlock(_ bytes: [UInt8], _ offset: Int, _ count: Int) throws -> [UInt8] {
        guard mode == .cbc || mode == .ecb, padding == .pkcs7 || padding == .none else { throw NotSupportedException("Only CBC and ECB with PKCS7 or no padding are converted.") }
        guard [16, 24, 32].contains(key.count), mode == .ecb || iv.count == 16 else { throw CryptographicException("Specified key or initialization vector is not a valid size for this algorithm.") }
        var data = Array(bytes[offset..<(offset + count)])
        if encrypt && padding == .pkcs7 { let n = 16 - data.count % 16; data += [UInt8](repeating: UInt8(n), count: n) }
        if data.count % 16 != 0 { throw CryptographicException("The input data is not a complete block.") }
        if data.isEmpty { return [] }
        let size = data.count
        var out = [UInt8](repeating: 0, count: size), written = 0
        let status = CCCrypt(CCOperation(encrypt ? kCCEncrypt : kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(mode == .ecb ? kCCOptionECBMode : 0), key, key.count, iv, data, size, &out, size, &written)
        if Int(status) != Int(kCCSuccess) { throw CryptographicException("The encryption failed with code \(status).") }
        if encrypt || padding == .none { return out }
        guard let n = out.last, n >= 1, n <= 16, out.suffix(Int(n)).allSatisfy({ $0 == n }) else { throw CryptographicException("Padding is invalid and cannot be removed.") }
        return Array(out.dropLast(Int(n)))
    }
}

enum CipherMode { case cbc, ecb, ofb, cfb, cts }

enum PaddingMode { case none, pkcs7, zeros, ansix923, iso10126 }

enum HashAlgorithmName { case sha1, sha256, sha384, sha512 }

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

typealias EventHandler = (Any?, EventArgs) throws -> Void

enum DayOfWeek: Int, CSEnum {
    case sunday, monday, tuesday, wednesday, thursday, friday, saturday
    var description: String { return ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][rawValue] }
}

enum MidpointRounding { case toEven, awayFromZero, toZero, toNegativeInfinity, toPositiveInfinity }

/// Random numbers; the same seed always gives the same row of numbers.
class CSRandom {
    private var state: UInt64
    init() { state = UInt64.random(in: 1...UInt64.max) }
    init(_ seed: Int) { state = UInt64(bitPattern: Int64(seed)) &* 0x9E3779B97F4A7C15 | 1 }
    private func step() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    func next(_ from: Int, _ to: Int) -> Int { return to <= from ? from : from + Int(step() % UInt64(to - from)) }
    func nextDouble() -> Double { return Double(step() >> 11) / 9007199254740992 }
}

class Stopwatch {
    private var saved = 0.0
    private var since: Double?
    private var now: Double { return ProcessInfo.processInfo.systemUptime }
    var isRunning: Bool { return since != nil }
    var elapsed: TimeSpan { return TimeSpan(saved + (since.map { now - $0 } ?? 0)) }
    func start() { if since == nil { since = now } }
    func stop() { saved = elapsed.totalSeconds; since = nil }
    func reset() { saved = 0; since = nil }
    func restart() { saved = 0; since = now }
    static func startNew() -> Stopwatch { let s = Stopwatch(); s.start(); return s }
}

// ---- files ----

class EventArgs {
    init() { }
    static var empty: EventArgs { return EventArgs() }
}

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

class ArgumentNullException: ArgumentException, @unchecked Sendable {
    init(_ name: String) { super.init("Value cannot be null.", name) }
    init(_ name: String, _ message: String) { super.init(message, name) }
}

class ArgumentOutOfRangeException: ArgumentException, @unchecked Sendable {
    init(_ name: String) { super.init("Specified argument was out of the range of valid values.", name) }
    init(_ name: String, _ message: String) { super.init(message, name) }
}

class InvalidOperationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Operation is not valid due to the current state of the object." }
}

class FormatException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "One of the identified items was in an invalid format." }
}

class NotImplementedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The method or operation is not implemented." }
}

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

class TimeoutException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation has timed out." }
}

class OperationCanceledException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The operation was canceled." }
}

class UnauthorizedAccessException: Exception, @unchecked Sendable { }

class ApplicationException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Error in the application." }
}

class IndexOutOfRangeException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Index was outside the bounds of the array." }
}

class NullReferenceException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Object reference not set to an instance of an object." }
}

class DivideByZeroException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Attempted to divide by zero." }
}

class OverflowException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Arithmetic operation resulted in an overflow." }
}

class InvalidCastException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified cast is not valid." }
}

class ObjectDisposedException: InvalidOperationException, @unchecked Sendable {
    init(_ name: String) { super.init("Cannot access a disposed object.\nObject name: '" + name + "'.", nil) }
}

class KeyNotFoundException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "The given key was not present in the dictionary." }
}

class IOException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "I/O error occurred." }
}

class FileNotFoundException: IOException, @unchecked Sendable {
    override var standardMessage: String { return "Unable to find the specified file." }
}

class DirectoryNotFoundException: IOException, @unchecked Sendable { }

class InvalidDataException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Found invalid data while decoding." }
}

class HttpRequestException: Exception, @unchecked Sendable {
    var statusCode: HttpStatusCode?
}

class JsonException: Exception, @unchecked Sendable { }

enum SpecialFolder { case desktop, desktopDirectory, myDocuments, personal, applicationData, localApplicationData, commonApplicationData, myPictures, myMusic, myVideos, userProfile }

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

class CSLabel: CSControl { }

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

class CSButton: CSControl {
    /// When it is not None, a click closes the form with this result.
    var dialogResult = DialogResult.none
    func pressed() {
        tapped()
        if dialogResult != .none, let f = form { f.dialogResult = dialogResult; CSScreen.close(f) }
    }
}

class CSCheckBox: CSControl {
    var checked = false { didSet { if checked != oldValue { redraw(); fire(changed) } } }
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

class CSComboBox: CSListBox { }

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

class CSNumeric: CSControl {
    var minimum: Decimal = 0 { didSet { redraw() } }
    var maximum: Decimal = 100 { didSet { redraw() } }
    var increment: Decimal = 1
    var value: Decimal = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

class CSSlider: CSProgress {
    override init() { super.init(); maximum = 10 }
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

class CSPanel: CSControl { }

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

enum Keys: Int, CSEnum {
    case none = 0, back = 8, tab = 9, enter = 13, escape = 27, space = 32, left = 37, up = 38, right = 39, down = 40, delete = 46
    var description: String {
        switch self { case .none: return "None"; case .back: return "Back"; case .tab: return "Tab"; case .enter: return "Enter"; case .escape: return "Escape"; case .space: return "Space"; case .left: return "Left"; case .up: return "Up"; case .right: return "Right"; case .down: return "Down"; case .delete: return "Delete" }
    }
}

enum DialogResult { case none, ok, cancel, abort, retry, ignore, yes, no, tryAgain, `continue` }

enum MessageBoxButtons { case ok, okCancel, abortRetryIgnore, yesNoCancel, yesNo, retryCancel, cancelTryContinue }

enum MessageBoxIcon { case none, hand, stop, error, question, exclamation, warning, asterisk, information }

struct CSPoint: Hashable {
    var x: Int, y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}
extension CSPoint: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSPoint(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
}

struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
}
extension CSSize: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? { return a.count == 2 ? CSSize(try CSReflect.int(a[0]), try CSReflect.int(a[1])) : nil }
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
/// New-Object System.Drawing.Font "Segoe UI", 9.5 [, style]
extension CSFont: CSMakeable {
    static func csMake(_ a: [Any?]) throws -> Any? {
        guard a.count >= 2 else { return nil }
        let style = a.count > 2 ? ((CS.plain(a[2]) as? FontStyle) ?? []) : []
        return CSFont(CS.str(a[0]), Float(try CSReflect.double(a[1])), style)
    }
}

enum ProgressBarStyle { case blocks, continuous, marquee }

struct FontStyle: OptionSet {
    let rawValue: Int
    static let regular: FontStyle = []
    static let bold = FontStyle(rawValue: 1)
    static let italic = FontStyle(rawValue: 2)
    static let underline = FontStyle(rawValue: 4)
    static let strikeout = FontStyle(rawValue: 8)
}

class HttpClient {
    var timeout = TimeSpan(100)
    var baseAddress: URL?
    let headers = HttpHeaders()
    func close() { }
    func getString(_ address: String) async throws -> String { return try await checked(address).readAsString() }
    func getBytes(_ address: String) async throws -> [UInt8] { return try await checked(address).readAsBytes() }
    private func checked(_ address: String) async throws -> HttpContent {
        let answer = try await send("GET", address, nil)
        try answer.ensureSuccessStatusCode()
        return answer.content
    }
    func send(_ method: String, _ address: String, _ content: HttpContent?) async throws -> HttpResponseMessage {
        let request = HttpRequestMessage(method, address)
        request.content = content
        return try await send(request)
    }
    func send(_ message: HttpRequestMessage) async throws -> HttpResponseMessage {
        guard let url = URL(string: message.address, relativeTo: baseAddress), url.host != nil else { throw InvalidOperationException("An invalid request URI was provided.") }
        var request = URLRequest(url: url)
        request.httpMethod = message.method
        request.timeoutInterval = timeout.totalSeconds
        if let c = message.content { request.httpBody = Data(c.bytes); request.setValue(c.type, forHTTPHeaderField: "Content-Type") }
        for (name, value) in headers.all + message.headers.all { request.setValue(value, forHTTPHeaderField: name) }
        do {
            let (data, answer) = try await URLSession.shared.data(for: request)
            return HttpResponseMessage(data, answer as! HTTPURLResponse)
        } catch let e as URLError where e.code == .timedOut || e.code == .cancelled {
            throw OperationCanceledException("The request was canceled due to the configured HttpClient.Timeout of " + CS.str(timeout.totalSeconds) + " seconds elapsing.")
        } catch { throw HttpRequestException(error.localizedDescription) }
    }
}

class HttpHeaders {
    private(set) var all = [(String, String)]()
    func add(_ name: String, _ value: String) { all.append((name, value)) }
    @discardableResult func tryAdd(_ name: String, _ value: String) -> Bool { add(name, value); return true }
    func contains(_ name: String) -> Bool { return all.contains { $0.0.lowercased() == name.lowercased() } }
    @discardableResult func remove(_ name: String) -> Bool { let found = contains(name); all.removeAll { $0.0.lowercased() == name.lowercased() }; return found }
    func clear() { all = [] }
    var authorization: AuthenticationHeaderValue? {
        didSet { _ = remove("Authorization"); if let a = authorization { add("Authorization", a.description) } }
    }
}

class HttpResponseMessage {
    let content: HttpContent, statusCode: HttpStatusCode, headers = HttpHeaders()
    init(_ data: Data, _ answer: HTTPURLResponse) {
        content = HttpContent(bytes: [UInt8](data))
        statusCode = HttpStatusCode(answer.statusCode)
        for (name, value) in answer.allHeaderFields { headers.add("\(name)", "\(value)") }
    }
    var isSuccessStatusCode: Bool { return (200...299).contains(statusCode.rawValue) }
    var reasonPhrase: String { return HTTPURLResponse.localizedString(forStatusCode: statusCode.rawValue).capitalized }
    @discardableResult func ensureSuccessStatusCode() throws -> HttpResponseMessage {
        if isSuccessStatusCode { return self }
        let e = HttpRequestException("Response status code does not indicate success: \(statusCode.rawValue) (\(reasonPhrase)).")
        e.statusCode = statusCode
        throw e
    }
}

class HttpContent {
    let bytes: [UInt8], type: String
    init(_ text: String, type: String = "text/plain") { bytes = Array(text.utf8); self.type = type + "; charset=utf-8" }
    init(bytes: [UInt8]) { self.bytes = bytes; type = "application/octet-stream" }
    init<S: Sequence>(form: S) where S.Element == (key: String, value: String) {
        bytes = Array(form.map { CS.urlEncode($0.key) + "=" + CS.urlEncode($0.value) }.joined(separator: "&").utf8)
        type = "application/x-www-form-urlencoded"
    }
    func readAsString() async throws -> String { return String(decoding: bytes, as: UTF8.self) }
    func readAsBytes() async throws -> [UInt8] { return bytes }
}

class HttpRequestMessage {
    let method: String, address: String
    var content: HttpContent?
    let headers = HttpHeaders()
    init(_ method: String, _ address: String) { (self.method, self.address) = (method, address) }
}

class AuthenticationHeaderValue: CustomStringConvertible {
    let scheme: String, parameter: String?
    init(_ scheme: String, _ parameter: String?) { (self.scheme, self.parameter) = (scheme, parameter) }
    var description: String { return scheme + (parameter.map { " " + $0 } ?? "") }
}

/// A user name and password, sent with Basic authentication.
class NetworkCredential {
    var userName: String, password: String, domain: String
    init(_ userName: String? = nil, _ password: String? = nil, _ domain: String? = nil) { self.userName = userName ?? ""; self.password = password ?? ""; self.domain = domain ?? "" }
}

/// Any JSON value, for JsonDocument and for objects without a class.
indirect enum CSJson: Codable, CustomStringConvertible {
    case null, bool(Bool), number(Double), text(String), array([CSJson]), fields([(key: String, value: CSJson)])

    /// For new { Name = "x" }: a JSON object from any values.
    static func object(_ pairs: [(String, Any?)]) -> CSJson { return .fields(pairs.map { (key: $0.0, value: CSJson.from($0.1)) }) }
    static func from(_ value: Any?) -> CSJson {
        guard let v = CS.plain(value) else { return .null }
        switch v {
        case let j as CSJson: return j
        case let b as Bool: return .bool(b)
        case let s as String: return .text(s)
        case let d as Double: return .number(d)
        case let f as Float: return .number(Double(f))
        case let d as Decimal: return .number(CS.double(d))
        case let i as any BinaryInteger: return .number(Double(i))
        case let e as any CSEnum: return .number(Double(e.rawValue))
        case let d as Date: return .text(CS.format(d, "s"))
        case let list as [Any?]: return .array(list.map { CSJson.from($0) })
        case let d as [String: Any?]: return .fields(d.sorted { $0.key < $1.key }.map { (key: $0.key, value: CSJson.from($0.value)) })
        case let e as any Encodable: return (try? CSJson.parse(try CS.toJson(e, nil))) ?? .null
        default: return .text(CS.str(v))
        }
    }
    static func parse(_ text: String) throws -> CSJson { return try CS.fromJson(text, CSJson.self, nil) }

    init(from decoder: Decoder) throws {
        if let c = try? decoder.container(keyedBy: CSJsonKey.self) {
            self = .fields(try c.allKeys.sorted { $0.stringValue < $1.stringValue }.map { (key: $0.stringValue, value: try c.decode(CSJson.self, forKey: $0)) })
            return
        }
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let b = try? c.decode(Bool.self) { self = .bool(b) }
        else if let n = try? c.decode(Double.self) { self = .number(n) }
        else if let s = try? c.decode(String.self) { self = .text(s) }
        else { self = .array(try c.decode([CSJson].self)) }
    }
    func encode(to encoder: Encoder) throws {
        if case .fields(let f) = self {
            var c = encoder.container(keyedBy: CSJsonKey.self)
            for (key, value) in f { try c.encode(value, forKey: CSJsonKey(stringValue: key)!) }
            return
        }
        var c = encoder.singleValueContainer()
        switch self {
        case .bool(let b): try c.encode(b)
        case .number(let n): if let i = Int(exactly: n) { try c.encode(i) } else { try c.encode(n) }
        case .text(let s): try c.encode(s)
        case .array(let a): try c.encode(a)
        default: try c.encodeNil()
        }
    }

    var valueKind: JsonValueKind {
        switch self {
        case .null: return .null
        case .bool(let b): return b ? .true : .false
        case .number: return .number
        case .text: return .string
        case .array: return .array
        case .fields: return .object
        }
    }
    private func wrong(_ wanted: String) -> Exception { return InvalidOperationException("The requested operation requires an element of type '" + wanted + "', but the target element has type '" + valueKind.description + "'.") }
    func property(_ name: String) -> CSJson? { if case .fields(let f) = self { return f.first { $0.key == name }?.value }; return nil }
    func getProperty(_ name: String) throws -> CSJson {
        guard case .fields = self else { throw wrong("Object") }
        guard let v = property(name) else { throw KeyNotFoundException("The given key '" + name + "' was not present in the dictionary.") }
        return v
    }
    func tryGetProperty(_ name: String, _ value: inout CSJson) -> Bool {
        guard let v = property(name) else { return false }
        value = v
        return true
    }
    func getString() throws -> String? {
        if case .null = self { return nil }
        if case .text(let s) = self { return s }
        throw wrong("String")
    }
    func getDouble() throws -> Double { if case .number(let n) = self { return n }; throw wrong("Number") }
    func getInt() throws -> Int {
        guard let i = Int(exactly: try getDouble()) else { throw FormatException("The number is not a whole number.") }
        return i
    }
    func getBoolean() throws -> Bool { if case .bool(let b) = self { return b }; throw wrong("Boolean") }
    func enumerateArray() throws -> [CSJson] { if case .array(let a) = self { return a }; throw wrong("Array") }
    func enumerateObject() throws -> [CSJsonProperty] { if case .fields(let f) = self { return f.map { CSJsonProperty(name: $0.key, value: $0.value) } }; throw wrong("Object") }
    var description: String {
        if case .text(let s) = self { return s }
        if case .null = self { return "" }
        if case .bool(let b) = self { return b ? "True" : "False" }
        return (try? CS.toJson(self, nil)) ?? ""
    }
}

// ---- tasks ----

struct CSJsonProperty {
    let name: String, value: CSJson
}

enum JsonValueKind: CustomStringConvertible {
    case undefined, object, array, string, number, `true`, `false`, null
    var description: String {
        switch self {
        case .undefined: return "Undefined"
        case .object: return "Object"
        case .array: return "Array"
        case .string: return "String"
        case .number: return "Number"
        case .true: return "True"
        case .false: return "False"
        case .null: return "Null"
        }
    }
}

struct CSGroup<K, T> {
    let key: K
    var items: [T]
}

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

final class WebSocketReceiveResult {
    let count: Int
    let messageType: WebSocketMessageType
    let endOfMessage: Bool
    init(_ count: Int, _ messageType: WebSocketMessageType, _ endOfMessage: Bool) { (self.count, self.messageType, self.endOfMessage) = (count, messageType, endOfMessage) }
}

enum WebSocketMessageType: Int, CSEnum {
    case text, binary, close
    var description: String {
        switch self { case .text: return "Text"; case .binary: return "Binary"; case .close: return "Close" }
    }
}

enum WebSocketState: Int, CSEnum {
    case none, connecting, open, closeSent, closeReceived, closed, aborted
    var description: String {
        switch self { case .none: return "None"; case .connecting: return "Connecting"; case .open: return "Open"; case .closeSent: return "CloseSent"; case .closeReceived: return "CloseReceived"; case .closed: return "Closed"; case .aborted: return "Aborted" }
    }
}

class WebSocketException: Exception, @unchecked Sendable { }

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

struct StringSplitOptions: OptionSet {
    let rawValue: Int
    static let none: StringSplitOptions = []
    static let removeEmptyEntries = StringSplitOptions(rawValue: 1)
    static let trimEntries = StringSplitOptions(rawValue: 2)
}

struct NumberStyles: OptionSet {
    let rawValue: Int
    static let none: NumberStyles = []
    static let allowHexSpecifier = NumberStyles(rawValue: 512)
    static let hexNumber = NumberStyles(rawValue: 515)
    static let integer = NumberStyles(rawValue: 7)
    static let number = NumberStyles(rawValue: 111)
    static let float = NumberStyles(rawValue: 167)
    static let any = NumberStyles(rawValue: 511)
}

struct ConsoleKeyInfo {
    let keyChar: Unicode.Scalar
}

protocol IDisposable: AnyObject { func dispose() throws }

enum ConsoleColor: Int, CSEnum {
    case black, darkBlue, darkGreen, darkCyan, darkRed, darkMagenta, darkYellow, gray, darkGray, blue, green, cyan, red, magenta, yellow, white
    var description: String {
        switch self { case .black: return "Black"; case .darkBlue: return "DarkBlue"; case .darkGreen: return "DarkGreen"; case .darkCyan: return "DarkCyan"; case .darkRed: return "DarkRed"; case .darkMagenta: return "DarkMagenta"; case .darkYellow: return "DarkYellow"; case .gray: return "Gray"; case .darkGray: return "DarkGray"; case .blue: return "Blue"; case .green: return "Green"; case .cyan: return "Cyan"; case .red: return "Red"; case .magenta: return "Magenta"; case .yellow: return "Yellow"; case .white: return "White" }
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

enum RegistryValueKind: Int, CSEnum {
    case none = -1, unknown = 0, string = 1, expandString = 2, binary = 3, dWord = 4, multiString = 7, qWord = 11
    var description: String {
        switch self { case .none: return "None"; case .unknown: return "Unknown"; case .string: return "String"; case .expandString: return "ExpandString"; case .binary: return "Binary"; case .dWord: return "DWord"; case .multiString: return "MultiString"; case .qWord: return "QWord" }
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

final class ProcessStartInfo {
    var fileName = "", arguments = "", workingDirectory = "", verb = "", userName = ""
    var useShellExecute = false, createNoWindow = false, redirectStandardOutput = false, redirectStandardError = false, redirectStandardInput = false, errorDialog = false, loadUserProfile = false
    var standardOutputEncoding: String.Encoding? = nil, standardErrorEncoding: String.Encoding? = nil, standardInputEncoding: String.Encoding? = nil
    var windowStyle = ProcessWindowStyle.normal
    var argumentList = [String]()
    var environment = [String: String]()
    init(_ fileName: String = "", _ arguments: String = "") { self.fileName = fileName; self.arguments = arguments }
}

enum ProcessWindowStyle { case normal, hidden, minimized, maximized }

final class ProcessModule {
    let fileName: String, moduleName: String
    init(_ fileName: String) { self.fileName = fileName; moduleName = (fileName as NSString).lastPathComponent }
    var fileVersionInfo: FileVersionInfo { return FileVersionInfo(fileName) }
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

class DataReceivedEventArgs: EventArgs {
    let data: String?
    init(_ data: String?) { self.data = data }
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

/// A task that something else finishes, with SetResult or SetException.
final class TaskCompletionSource<T>: @unchecked Sendable {
    private var result: Result<T, Error>?
    private var waiting = [CheckedContinuation<T, Error>]()
    private let lock = NSLock()
    init() { }
    private func finish(_ r: Result<T, Error>) -> Bool {
        lock.lock()
        if result != nil { lock.unlock(); return false }
        result = r
        let all = waiting; waiting = []
        lock.unlock()
        for w in all { w.resume(with: r) }
        return true
    }
    func setResult(_ value: T) throws { if !finish(.success(value)) { throw InvalidOperationException("The task was already finished.") } }
    func setException(_ error: Error) throws { if !finish(.failure(error)) { throw InvalidOperationException("The task was already finished.") } }
    func setCanceled() throws { try setException(OperationCanceledException()) }
    @discardableResult func trySetResult(_ value: T) -> Bool { return finish(.success(value)) }
    @discardableResult func trySetException(_ error: Error) -> Bool { return finish(.failure(error)) }
    @discardableResult func trySetCanceled() -> Bool { return finish(.failure(OperationCanceledException())) }
    var value: T { get async throws {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<T, Error>) in
            lock.lock()
            if let r = result { lock.unlock(); c.resume(with: r) } else { waiting.append(c); lock.unlock() }
        }
    } }
    var task: Task<T, Error> { return Task { try await self.value } }
}

// ---- small types ----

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

/// Any enum of the program, as System.Enum in C#: it can be made from its name or its number.
protocol CSEnumValue {
    static func csParse(_ v: Any) throws -> Any
    var csNumber: Int { get }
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

/// A small table of rows and named columns. There is no database behind it.
final class DataTable {
    var tableName = ""
    var columns = [DataColumn]()
    var rows = [DataRow]()
    init(_ name: String = "") { tableName = name }
    func newRow() -> DataRow { return DataRow(self) }
}

final class DataRow: CSDynamic {
    let table: DataTable
    private var values = [String: Any]()
    init(_ table: DataTable) { self.table = table }
    subscript(_ name: String) -> Any? {
        get { return values[name.lowercased()] }
        set { values[name.lowercased()] = newValue ?? DBNull.value }
    }
    func csGet(_ n: String) -> Any?? { return table.columns.contains { $0.columnName.lowercased() == n } ? .some(values[n]) : nil }
    var csNames: [String] { return table.columns.map { $0.columnName } }
}

final class DataColumn {
    let columnName: String
    init(_ columnName: String) { self.columnName = columnName }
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

/// new VisualBrush(element): paints with what an element shows.
final class CSVisualBrush {
    let visual: Any?
    init(_ visual: Any?) { self.visual = visual }
}

/// A DrawingVisual. It keeps what was drawn on it, to make a bitmap of it.
final class CSDrawingVisual {
    var source: Any?
    var rect = CGRect.zero
    func renderOpen() -> CSDrawingContext { return CSDrawingContext(self) }
}

final class CSDrawingContext {
    let visual: CSDrawingVisual
    init(_ visual: CSDrawingVisual) { self.visual = visual }
    func drawRectangle(_ brush: Any?, _ rect: CGRect) {
        visual.source = (brush as? CSVisualBrush)?.visual ?? brush
        visual.rect = rect
    }
    func close() { }
}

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

/// PngBitmapEncoder: writes the first frame as a PNG file.
final class CSPngEncoder {
    let frames = CSFrames()
    func save(_ stream: CSStream) throws {
        guard let first = frames.all.first else { throw InvalidOperationException("Cannot save an encoder without frames.") }
        let bytes = try first.png()
        try stream.write(bytes, 0, bytes.count)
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

/// Text to sort by, with its own rules.
struct CSTextKey: Comparable {
    let text: String, how: StringComparison
    init(_ text: String, _ how: StringComparison) { self.text = text; self.how = how }
    static func == (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) == 0 }
    static func < (a: CSTextKey, b: CSTextKey) -> Bool { return CS.compare(a.text, b.text, a.how) < 0 }
}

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

/// Lets code see what an optional type holds: Int? -> Int.
protocol CSOptionalType { static var csWrapped: Any.Type { get } }
extension Optional: CSOptionalType { static var csWrapped: Any.Type { return Wrapped.self } }

struct CSJsonKey: CodingKey {
    let stringValue: String
    let intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue; intValue = nil }
    init?(intValue: Int) { stringValue = String(intValue); self.intValue = intValue }
    init(_ name: String, upper: Bool) { stringValue = (upper ? name.prefix(1).uppercased() : name.prefix(1).lowercased()) + name.dropFirst(); intValue = nil }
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

struct CSMessage {
    let text: String, title: String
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

/// A type that PowerShell code can make from values: [xml]$text, or New-Object System.Drawing.Font "Segoe UI", 9.
protocol CSMakeable { static func csMake(_ args: [Any?]) throws -> Any? }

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

/// A value that closures on other threads can fill in.
final class CSBox<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}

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

/// The Math class as a value, for code that calls its methods by name.
enum CSMath { }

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
