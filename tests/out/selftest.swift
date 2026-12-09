// Converted from the self test by cs2swift. Swift 5, iOS 16 or later.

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
        let r: Task<Int, Error> = Task<Int, Error> { a0 }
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

    static func call31(_ me: [String]) {
        let r: Int = me.count
    }

    static func call32(_ me: [String]) {
        let r: Int = me.count
    }

    static func call33(_ me: [String], _ a0: Int) {
        let r: Int = CS.length(me, a0)
    }

    static func call34(_ a0: inout [String]) {
        CS.sort(&a0)
    }

    static func call35(_ a0: inout [String], _ a1: @escaping (String, String) -> Int) {
        CS.sort(&a0, by: a1)
    }

    static func call36(_ a0: [String], _ a1: String) {
        let r: Int = a0.firstIndex(of: a1) ?? -1
    }

    static func call37(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.first(where: a1)
    }

    static func call38(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = a0.filter(a1)
    }

    static func call39(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Int = a0.firstIndex(where: a1) ?? -1
    }

    static func call40(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.contains(where: a1)
    }

    static func call41(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.allSatisfy(a1)
    }

    static func call42(_ a0: [String], _ a1: @escaping (String) -> Void) {
        a0.forEach(a1)
    }

    static func call43(_ a0: [String], _ a1: @escaping (String) -> String) {
        let r: [String] = a0.map(a1)
    }

    static func call44() {
        let r = [String]()
    }

    static func call45(_ me: [String]) {
        let r: Any = me
    }

    static func call46() {
        let r = [String]()
    }

    static func call47() {
        let r = [String]()
    }

    static func call48(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call49(_ me: [String]) {
        let r: Int = me.count
    }

    static func call50(_ me: [String]) {
        let r: Int = me.count
    }

    static func call51(_ me: [String]) {
        let r: Int = me.count
    }

    static func call52(_ me: [String]) {
        let r: Int = me.capacity
    }

    static func call53(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call54(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call55(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call56(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call57(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call58(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call59(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call60(_ me: inout [String], _ a0: [String]) {
        me.append(contentsOf: a0)
    }

    static func call61(_ me: inout [String], _ a0: Int, _ a1: String) {
        me.insert(a1, at: a0)
    }

    static func call62(_ me: inout [String], _ a0: Int, _ a1: String) {
        me.insert(a1, at: a0)
    }

    static func call63(_ me: inout [String], _ a0: Int, _ a1: [String]) {
        me.insert(contentsOf: a1, at: a0)
    }

    static func call64(_ me: inout [String], _ a0: String) {
        CS.remove(&me, a0)
    }

    static func call65(_ me: inout [String], _ a0: String) {
        CS.remove(&me, a0)
    }

    static func call66(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call67(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call68(_ me: inout [String], _ a0: Int, _ a1: Int) {
        me.removeSubrange(a0..<(a0 + a1))
    }

    static func call69(_ me: inout [String], _ a0: @escaping (String) -> Bool) {
        CS.removeAll(&me, where: a0)
    }

    static func call70(_ me: inout [String]) {
        me.removeAll()
    }

    static func call71(_ me: inout [String]) {
        me.removeAll()
    }

    static func call72(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call73(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call74(_ me: [String], _ a0: String) {
        let r: Int = me.firstIndex(of: a0) ?? -1
    }

    static func call75(_ me: [String], _ a0: String) {
        let r: Int = me.firstIndex(of: a0) ?? -1
    }

    static func call76(_ me: [String], _ a0: String) {
        let r: Int = me.lastIndex(of: a0) ?? -1
    }

    static func call77(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: String? = me.first(where: a0)
    }

    static func call78(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: String? = me.last(where: a0)
    }

    static func call79(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: [String] = me.filter(a0)
    }

    static func call80(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Int = me.firstIndex(where: a0) ?? -1
    }

    static func call81(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Int = me.lastIndex(where: a0) ?? -1
    }

    static func call82(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Bool = me.contains(where: a0)
    }

    static func call83(_ me: [String], _ a0: @escaping (String) -> Bool) {
        let r: Bool = me.allSatisfy(a0)
    }

    static func call84(_ me: [String], _ a0: @escaping (String) -> Void) {
        me.forEach(a0)
    }

    static func call85(_ me: [String], _ a0: @escaping (String) -> String) {
        let r: [String] = me.map(a0)
    }

    static func call86(_ me: inout [String]) {
        CS.sort(&me)
    }

    static func call87(_ me: inout [String], _ a0: @escaping (String, String) -> Int) {
        CS.sort(&me, by: a0)
    }

    static func call88(_ me: inout [String]) {
        me.reverse()
    }

    static func call89(_ me: [String]) {
        let r: [String] = me
    }

    static func call90(_ me: [String], _ a0: Int, _ a1: Int) {
        let r: [String] = Array(me[a0..<(a0 + a1)])
    }

    static func call91(_ me: [String]) {
        let r: [String] = me
    }

    static func call92() {
        let r = [Int: String]()
    }

    static func call93() {
        let r = [Int: String]()
    }

    static func call94(_ a0: [Int: String]) {
        let r = a0
    }

    static func call95(_ me: [Int: String]) {
        let r: Int = me.count
    }

    static func call96(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call97(_ me: inout [Int: String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call98(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call99(_ me: inout [Int: String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call100(_ me: [Int: String], _ a0: Int) {
        let r: String = me[a0]!
    }

    static func call101(_ me: inout [Int: String], _ a0: Int, _ a1: String) throws {
        try CS.add(&me, a0, a1)
    }

    static func call102(_ me: inout [Int: String], _ a0: Int, _ a1: String) throws {
        try CS.add(&me, a0, a1)
    }

    static func call103(_ me: inout [Int: String], _ a0: Int, _ a1: String) {
        CS.tryAdd(&me, a0, a1)
    }

    static func call104(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call105(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call106(_ me: [Int: String], _ a0: Int) {
        let r: Bool = me[a0] != nil
    }

    static func call107(_ me: [Int: String], _ a0: String) {
        let r: Bool = me.values.contains(a0)
    }

    static func call108(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call109(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call110(_ me: [Int: String], _ a0: Int) {
        var a1: String? = nil
        let r: Bool = CS.tryGet(me, a0, &a1)
    }

    static func call111(_ a0: [Int: String], _ a1: Int) {
        let r: String? = a0[a1]
    }

    static func call112(_ a0: [Int: String], _ a1: Int, _ a2: String) {
        let r: String = a0[a1] ?? a2
    }

    static func call113(_ me: inout [Int: String], _ a0: Int) {
        let r: Bool = me.removeValue(forKey: a0) != nil
    }

    static func call114(_ me: inout [Int: String], _ a0: Int) {
        let r: Bool = me.removeValue(forKey: a0) != nil
    }

    static func call115(_ me: inout [Int: String]) {
        me.removeAll()
    }

    static func call116(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call117(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call118(_ me: [Int: String]) {
        let r: [Int] = Array(me.keys)
    }

    static func call119(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call120(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call121(_ me: [Int: String]) {
        let r: [String] = Array(me.values)
    }

    static func call122(_ a: [Int]) {
    }

    static func call123(_ a: [String]) {
    }

    static func call124(_ me: [Int]) {
        let r: Int = me.count
    }

    static func call125(_ me: [String]) {
        let r: Int = me.count
    }

    static func call126(_ me: (key: Int, value: String)) {
        let r: Int = me.key
    }

    static func call127(_ me: (key: Int, value: String)) {
        let r: String = me.value
    }

    static func call128(_ a0: Int, _ a1: String) {
        let r: (key: Int, value: String) = (key: a0, value: a1)
    }

    static func call129() {
        let r = Set<String>()
    }

    static func call130() {
        let r = Set<String>()
    }

    static func call131(_ a0: [String]) {
        let r = Set<String>(a0)
    }

    static func call132(_ me: Set<String>) {
        let r: Int = me.count
    }

    static func call133(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.insert(a0).inserted
    }

    static func call134(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.insert(a0).inserted
    }

    static func call135(_ me: inout Set<String>, _ a0: String) {
        let r: Bool = me.remove(a0) != nil
    }

    static func call136(_ me: Set<String>, _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call137(_ me: inout Set<String>) {
        me.removeAll()
    }

    static func call138(_ me: inout Set<String>, _ a0: [String]) {
        me.formUnion(a0)
    }

    static func call139(_ me: inout Set<String>, _ a0: [String]) {
        me.formUnion(a0)
    }

    static func call140(_ me: inout Set<String>, _ a0: [String]) {
        me.formIntersection(a0)
    }

    static func call141(_ me: inout Set<String>, _ a0: [String]) {
        me.formIntersection(a0)
    }

    static func call142(_ me: inout Set<String>, _ a0: [String]) {
        me.subtract(a0)
    }

    static func call143(_ me: inout Set<String>, _ a0: [String]) {
        me.subtract(a0)
    }

    static func call144(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSubset(of: a0)
    }

    static func call145(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSubset(of: a0)
    }

    static func call146(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSuperset(of: a0)
    }

    static func call147(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me.isSuperset(of: a0)
    }

    static func call148(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = !me.isDisjoint(with: a0)
    }

    static func call149(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = !me.isDisjoint(with: a0)
    }

    static func call150(_ me: Set<String>, _ a0: [String]) {
        let r: Bool = me == Set(a0)
    }

    static func call151(_ me: inout Set<String>, _ a0: @escaping (String) -> Bool) {
        CS.removeWhere(&me, a0)
    }

    static func call152() {
        let r = [String]()
    }

    static func call153() {
        let r = [String]()
    }

    static func call154() {
        let r = [String]()
    }

    static func call155() {
        let r = [String]()
    }

    static func call156(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call157(_ a0: [String]) {
        let r = [String](a0)
    }

    static func call158(_ me: [String]) {
        let r: Int = me.count
    }

    static func call159(_ me: [String]) {
        let r: Int = me.count
    }

    static func call160(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call161(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call162(_ me: inout [String]) {
        me.removeFirst()
    }

    static func call163(_ me: [String]) {
        let r: String = me.first!
    }

    static func call164(_ me: inout [String]) {
        me.removeLast()
    }

    static func call165(_ me: [String]) {
        let r: String = me.last!
    }

    static func call166(_ me: inout [String]) {
        var a0: String? = nil
        let r: Bool = CS.tryTake(&me, &a0, first: true)
    }

    static func call167(_ me: inout [String]) {
        var a0: String? = nil
        let r: Bool = CS.tryTake(&me, &a0, first: false)
    }

    static func call168(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call169(_ me: [String], _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call170(_ me: inout [String]) {
        me.removeAll()
    }

    static func call171(_ me: inout [String]) {
        me.removeAll()
    }

    static func call172(_ me: [String]) {
        let r: [String] = me
    }

    static func call173(_ me: [String]) {
        let r: [String] = Array(me.reversed())
    }

    static func call174() {
        let r = [String]()
    }

    static func call175(_ me: [String]) {
        let r: Int = me.count
    }

    static func call176(_ me: [String]) {
        let r: Int = me.count
    }

    static func call177(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call178(_ me: inout [String], _ a0: Int, _ v: String) {
        me[a0] = v
    }

    static func call179(_ me: [String], _ a0: Int) {
        let r: String = me[a0]
    }

    static func call180(_ me: inout [String], _ a0: String) {
        me.append(a0)
    }

    static func call181(_ me: inout [String], _ a0: Int) {
        me.remove(at: a0)
    }

    static func call182(_ me: inout [String]) {
        me.removeAll()
    }

    static func call183() {
        let r: Date = Date()
    }

    static func call184() {
        let r: Date = Date()
    }

    static func call185() {
        let r: Date = Date()
    }

    static func call186() {
        let r: Date = Date()
    }

    static func call187() {
        let r: Date = Calendar.current.startOfDay(for: Date())
    }

    static func call188() {
        let r: Date = Date.distantPast
    }

    static func call189() {
        let r: Date = Date.distantFuture
    }

    static func call190(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r = CS.date(a0, a1, a2)
    }

    static func call191(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int, _ a4: Int, _ a5: Int) {
        let r = CS.date(a0, a1, a2, a3, a4, a5)
    }

    static func call192(_ me: Date) {
        let r: Int = Calendar.current.component(.year, from: me)
    }

    static func call193(_ me: Date) {
        let r: Int = Calendar.current.component(.month, from: me)
    }

    static func call194(_ me: Date) {
        let r: Int = Calendar.current.component(.day, from: me)
    }

    static func call195(_ me: Date) {
        let r: Int = Calendar.current.component(.hour, from: me)
    }

    static func call196(_ me: Date) {
        let r: Int = Calendar.current.component(.minute, from: me)
    }

    static func call197(_ me: Date) {
        let r: Int = Calendar.current.component(.second, from: me)
    }

    static func call198(_ me: Date) {
        let r: Int = Calendar.current.component(.nanosecond, from: me) / 1_000_000
    }

    static func call199(_ me: Date) {
        let r: Int = Calendar.current.ordinality(of: .day, in: .year, for: me) ?? 1
    }

    static func call200(_ me: Date) {
        let r: DayOfWeek = DayOfWeek(rawValue: Calendar.current.component(.weekday, from: me) - 1)!
    }

    static func call201(_ me: Date) {
        let r: Date = Calendar.current.startOfDay(for: me)
    }

    static func call202(_ me: Date) {
        let r: TimeSpan = CS.difference(me, Calendar.current.startOfDay(for: me))
    }

    static func call203(_ me: Date, _ a0: Double) {
        let r: Date = CS.addDays(me, a0)
    }

    static func call204(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 * 3600)
    }

    static func call205(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 * 60)
    }

    static func call206(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0)
    }

    static func call207(_ me: Date, _ a0: Double) {
        let r: Date = me.addingTimeInterval(a0 / 1000)
    }

    static func call208(_ me: Date, _ a0: Int) {
        let r: Date = Calendar.current.date(byAdding: .month, value: a0, to: me)!
    }

    static func call209(_ me: Date, _ a0: Int) {
        let r: Date = Calendar.current.date(byAdding: .year, value: a0, to: me)!
    }

    static func call210(_ me: Date, _ a0: TimeSpan) {
        let r: Date = me.addingTimeInterval(a0.totalSeconds)
    }

    static func call211(_ me: Date, _ a0: Date) {
        let r: TimeSpan = CS.difference(me, a0)
    }

    static func call212(_ me: Date, _ a0: Date) {
        let r: Int = CS.order(me, a0)
    }

    static func call213(_ me: Date, _ a0: Date) {
        let r: Bool = me == a0
    }

    static func call214(_ me: Date, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call215(_ me: Date, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call216(_ me: Date) {
        let r: String = CS.format(me, "d")
    }

    static func call217(_ me: Date) {
        let r: String = CS.format(me, "D")
    }

    static func call218(_ me: Date) {
        let r: String = CS.format(me, "t")
    }

    static func call219(_ me: Date) {
        let r: String = CS.format(me, "T")
    }

    static func call220(_ me: Date) {
        let r: Date = me
    }

    static func call221(_ me: Date) {
        let r: Date = me
    }

    static func call222(_ a0: String) throws {
        let r: Date = try CS.parseDate(a0)
    }

    static func call223(_ a0: String) throws {
        let r: Date = try CS.parseDate(a0)
    }

    static func call224(_ a0: String, _ a1: String) throws {
        let r: Date = try CS.parseDate(a0, a1)
    }

    static func call225(_ a0: String) {
        var a1: Date = Date.distantPast
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call226(_ a0: Int, _ a1: Int) {
        let r: Int = CS.daysInMonth(a0, a1)
    }

    static func call227(_ a0: Int) {
        let r: Bool = CS.daysInMonth(a0, 2) == 29
    }

    static func call228(_ me: Date) {
        let r: Int = Int(me.timeIntervalSince1970.rounded(.down))
    }

    static func call229(_ me: Date) {
        let r: Int = Int((me.timeIntervalSince1970 * 1000).rounded(.down))
    }

    static func call230(_ a0: Int) {
        let r: Date = Date(timeIntervalSince1970: Double(a0))
    }

    static func call231(_ a0: Int) {
        let r: Date = Date(timeIntervalSince1970: Double(a0) / 1000)
    }

    static func call232(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r = TimeSpan(Double(a0 * 3600 + a1 * 60 + a2))
    }

    static func call233(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        let r = TimeSpan(Double(a0 * 86400 + a1 * 3600 + a2 * 60 + a3))
    }

    static func call234() {
        let r: TimeSpan = TimeSpan(0)
    }

    static func call235(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 86400)
    }

    static func call236(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 86400)
    }

    static func call237(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 3600)
    }

    static func call238(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 3600)
    }

    static func call239(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 * 60)
    }

    static func call240(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) * 60)
    }

    static func call241(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0)
    }

    static func call242(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0))
    }

    static func call243(_ a0: Double) {
        let r: TimeSpan = TimeSpan(a0 / 1000)
    }

    static func call244(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) / 1000)
    }

    static func call245(_ a0: Int) {
        let r: TimeSpan = TimeSpan(Double(a0) / 1000)
    }

    static func call246(_ me: TimeSpan) {
        let r: Int = me.days
    }

    static func call247(_ me: TimeSpan) {
        let r: Int = me.hours
    }

    static func call248(_ me: TimeSpan) {
        let r: Int = me.minutes
    }

    static func call249(_ me: TimeSpan) {
        let r: Int = me.seconds
    }

    static func call250(_ me: TimeSpan) {
        let r: Int = me.milliseconds
    }

    static func call251(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 86400
    }

    static func call252(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 3600
    }

    static func call253(_ me: TimeSpan) {
        let r: Double = me.totalSeconds / 60
    }

    static func call254(_ me: TimeSpan) {
        let r: Double = me.totalSeconds
    }

    static func call255(_ me: TimeSpan) {
        let r: Double = me.totalMilliseconds
    }

    static func call256(_ me: TimeSpan, _ a0: TimeSpan) {
        let r: TimeSpan = CS.addTimes([a0])
    }

    static func call257(_ me: TimeSpan, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call258() {
        let r: Double = Double.pi
    }

    static func call259() {
        let r: Double = M_E
    }

    static func call260(_ a0: Int16) {
        let r: Int16 = Swift.abs(a0)
    }

    static func call261(_ a0: Decimal) {
        let r: Decimal = Swift.abs(a0)
    }

    static func call262(_ a0: UInt8, _ a1: UInt8) {
        let r: UInt8 = Swift.max(a0, a1)
    }

    static func call263(_ a0: UInt8, _ a1: UInt8) {
        let r: UInt8 = Swift.min(a0, a1)
    }

    static func call264(_ a0: UInt8, _ a1: UInt8, _ a2: UInt8) {
        let r: UInt8 = Swift.min(Swift.max(a0, a1), a2)
    }

    static func call265(_ a0: Double, _ a1: Double) {
        let r: Double = pow(a0, a1)
    }

    static func call266(_ a0: Double) {
        let r: Double = a0.squareRoot()
    }

    static func call267(_ a0: Double) {
        let r: Double = cbrt(a0)
    }

    static func call268(_ a0: Double) {
        let r: Double = a0.rounded(.down)
    }

    static func call269(_ a0: Double) {
        let r: Double = a0.rounded(.up)
    }

    static func call270(_ a0: Double) {
        let r: Double = a0.rounded(.towardZero)
    }

    static func call271(_ a0: Decimal) {
        let r: Decimal = CS.floor(a0)
    }

    static func call272(_ a0: Decimal) {
        let r: Decimal = -CS.floor(-a0)
    }

    static func call273(_ a0: Decimal) {
        let r: Decimal = CS.truncate(a0)
    }

    static func call274(_ a0: Double) {
        let r: Double = a0.rounded(.toNearestOrEven)
    }

    static func call275(_ a0: Double, _ a1: Int) {
        let r: Double = CS.round(a0, a1)
    }

    static func call276(_ a0: Double, _ a1: MidpointRounding) {
        let r: Double = CS.round(a0, 0, a1)
    }

    static func call277(_ a0: Double, _ a1: Int, _ a2: MidpointRounding) {
        let r: Double = CS.round(a0, a1, a2)
    }

    static func call278(_ a0: Decimal) {
        let r: Decimal = CS.round(a0, 0)
    }

    static func call279(_ a0: Decimal, _ a1: Int) {
        let r: Decimal = CS.round(a0, a1)
    }

    static func call280(_ a0: Decimal, _ a1: Int, _ a2: MidpointRounding) {
        let r: Decimal = CS.round(a0, a1, a2)
    }

    static func call281(_ a0: Decimal) {
        let r: Int = CS.order(a0, 0)
    }

    static func call282(_ a0: Double) {
        let r: Double = sin(a0)
    }

    static func call283(_ a0: Double) {
        let r: Double = cos(a0)
    }

    static func call284(_ a0: Double) {
        let r: Double = tan(a0)
    }

    static func call285(_ a0: Double) {
        let r: Double = asin(a0)
    }

    static func call286(_ a0: Double) {
        let r: Double = acos(a0)
    }

    static func call287(_ a0: Double) {
        let r: Double = atan(a0)
    }

    static func call288(_ a0: Double, _ a1: Double) {
        let r: Double = atan2(a0, a1)
    }

    static func call289(_ a0: Double) {
        let r: Double = exp(a0)
    }

    static func call290(_ a0: Double) {
        let r: Double = log(a0)
    }

    static func call291(_ a0: Double, _ a1: Double) {
        let r: Double = log(a0) / log(a1)
    }

    static func call292(_ a0: Double) {
        let r: Double = log10(a0)
    }

    static func call293(_ a0: Double) {
        let r: Double = log2(a0)
    }

    static func call294() {
        let r = CSRandom()
    }

    static func call295(_ a0: Int) {
        let r = CSRandom(a0)
    }

    static func call296() {
        let r: CSRandom = CSRandom()
    }

    static func call297(_ me: CSRandom) {
        let r: Int = me.next(0, Int(Int32.max))
    }

    static func call298(_ me: CSRandom, _ a0: Int) {
        let r: Int = me.next(0, a0)
    }

    static func call299(_ me: CSRandom, _ a0: Int, _ a1: Int) {
        let r: Int = me.next(a0, a1)
    }

    static func call300(_ me: CSRandom) {
        let r: Double = me.nextDouble()
    }

    static func call301() {
        let r: UUID = UUID()
    }

    static func call302() {
        let r: UUID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    }

    static func call303(_ me: UUID) {
        let r: String = me.uuidString.lowercased()
    }

    static func call304(_ me: UUID, _ a0: String) {
        let r: String = CS.guid(me, a0)
    }

    static func call305(_ a0: String) throws {
        let r: UUID = try CS.parseGuid(a0)
    }

    static func call306(_ me: DayOfWeek) {
        let r: String = me.description
    }

    static func call307(_ me: DayOfWeek, _ a0: DayOfWeek) {
        let r: Bool = CS.hasFlag(me, a0)
    }

    static func call308(_ a0: String) throws {
        let r: DayOfWeek = try CS.parseEnum(a0, DayOfWeek.self)
    }

    static func call309(_ a0: String, _ a1: Bool) throws {
        let r: DayOfWeek = try CS.parseEnum(a0, DayOfWeek.self, ignoreCase: a1)
    }

    static func call310(_ a0: String) {
        var a1: DayOfWeek = DayOfWeek.sunday
        let r: Bool = CS.tryParseEnum(a0, &a1)
    }

    static func call311(_ a0: String, _ a1: Bool) {
        var a2: DayOfWeek = DayOfWeek.sunday
        let r: Bool = CS.tryParseEnum(a0, &a2, ignoreCase: a1)
    }

    static func call312() {
        let r: [DayOfWeek] = Array(DayOfWeek.allCases)
    }

    static func call313() {
        let r: [String] = DayOfWeek.allCases.map({ x in x.description })
    }

    static func call314(_ a0: DayOfWeek) {
        let r: Bool = DayOfWeek.allCases.contains(a0)
    }

    static func call315() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call316() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call317() {
        let r: Locale = Locale(identifier: "en_US_POSIX")
    }

    static func call318(_ a0: String) {
        let r = Locale(identifier: a0)
    }

    static func call319(_ a0: String) {
        let r: Locale = Locale(identifier: a0)
    }

    static func call320(_ a: Stopwatch) {
    }

    static func call321() {
        let r = Stopwatch()
    }

    static func call322() {
        let r: Stopwatch = Stopwatch.startNew()
    }

    static func call323(_ me: Stopwatch) {
        me.start()
    }

    static func call324(_ me: Stopwatch) {
        me.stop()
    }

    static func call325(_ me: Stopwatch) {
        me.reset()
    }

    static func call326(_ me: Stopwatch) {
        me.restart()
    }

    static func call327(_ me: Stopwatch) {
        let r: TimeSpan = me.elapsed
    }

    static func call328(_ me: Stopwatch) {
        let r: Int = Int(me.elapsed.totalMilliseconds)
    }

    static func call329(_ me: Stopwatch) {
        let r: Bool = me.isRunning
    }

    static func call330(_ a0: [UInt8]) {
        let r: [UInt8] = Array(SHA256.hash(data: a0))
    }

    static func call331(_ a0: [UInt8]) {
        let r: [UInt8] = Array(SHA512.hash(data: a0))
    }

    static func call332(_ a0: [UInt8]) {
        let r: [UInt8] = Array(Insecure.SHA1.hash(data: a0))
    }

    static func call333(_ a0: [UInt8]) {
        let r: [UInt8] = Array(Insecure.MD5.hash(data: a0))
    }

    static func call334() {
        let r = Exception()
    }

    static func call335(_ a0: String) {
        let r = Exception(a0)
    }

    static func call336(_ a0: String, _ a1: Exception) {
        let r = Exception(a0, a1)
    }

    static func call337(_ me: Exception) {
        let r: String = me.message
    }

    static func call338(_ me: Exception) {
        let r: Exception? = me.innerException
    }

    static func call339(_ me: Exception) {
        let r: String = ""
    }

    static func call340(_ me: Exception) {
        let r: String = me.description
    }

    static func call341(_ me: Exception) {
        let r: Exception = me.baseException
    }

    static func call342() {
        let r = EventArgs()
    }

    static func call343() {
        let r: EventArgs = EventArgs.empty
    }

    static func call344(_ a: ArgumentException) {
    }

    static func call345() {
        let r = ArgumentException()
    }

    static func call346(_ a0: String) {
        let r = ArgumentException(a0)
    }

    static func call347(_ a0: String, _ a1: String) {
        let r = ArgumentException(a0, a1)
    }

    static func call348(_ a: ArgumentNullException) {
    }

    static func call349(_ a0: String) {
        let r = ArgumentNullException(a0)
    }

    static func call350(_ a0: String, _ a1: String) {
        let r = ArgumentNullException(a0, a1)
    }

    static func call351(_ a0: Any?) throws {
        try CS.notNull(a0, "a0!")
    }

    static func call352(_ a: ArgumentOutOfRangeException) {
    }

    static func call353(_ a0: String) {
        let r = ArgumentOutOfRangeException(a0)
    }

    static func call354(_ a0: String, _ a1: String) {
        let r = ArgumentOutOfRangeException(a0, a1)
    }

    static func call355(_ a: InvalidOperationException) {
    }

    static func call356() {
        let r = InvalidOperationException()
    }

    static func call357(_ a0: String) {
        let r = InvalidOperationException(a0)
    }

    static func call358(_ a0: String, _ a1: Exception) {
        let r = InvalidOperationException(a0, a1)
    }

    static func call359(_ a: FormatException) {
    }

    static func call360() {
        let r = FormatException()
    }

    static func call361(_ a0: String) {
        let r = FormatException(a0)
    }

    static func call362(_ a: NotImplementedException) {
    }

    static func call363() {
        let r = NotImplementedException()
    }

    static func call364(_ a0: String) {
        let r = NotImplementedException(a0)
    }

    static func call365(_ a: NotSupportedException) {
    }

    static func call366() {
        let r = NotSupportedException()
    }

    static func call367(_ a0: String) {
        let r = NotSupportedException(a0)
    }

    static func call368(_ a: TimeoutException) {
    }

    static func call369() {
        let r = TimeoutException()
    }

    static func call370(_ a0: String) {
        let r = TimeoutException(a0)
    }

    static func call371(_ a: OperationCanceledException) {
    }

    static func call372() {
        let r = OperationCanceledException()
    }

    static func call373(_ a: UnauthorizedAccessException) {
    }

    static func call374(_ a0: String) {
        let r = UnauthorizedAccessException(a0)
    }

    static func call375(_ a: ApplicationException) {
    }

    static func call376(_ a0: String) {
        let r = ApplicationException(a0)
    }

    static func call377(_ a: IndexOutOfRangeException) {
    }

    static func call378() {
        let r = IndexOutOfRangeException()
    }

    static func call379(_ a0: String) {
        let r = IndexOutOfRangeException(a0)
    }

    static func call380(_ a: NullReferenceException) {
    }

    static func call381(_ a0: String) {
        let r = NullReferenceException(a0)
    }

    static func call382(_ a: DivideByZeroException) {
    }

    static func call383() {
        let r = DivideByZeroException()
    }

    static func call384(_ a0: String) {
        let r = DivideByZeroException(a0)
    }

    static func call385(_ a: OverflowException) {
    }

    static func call386(_ a0: String) {
        let r = OverflowException(a0)
    }

    static func call387(_ a: InvalidCastException) {
    }

    static func call388(_ a0: String) {
        let r = InvalidCastException(a0)
    }

    static func call389(_ a: Exception) {
    }

    static func call390(_ a: Exception) {
    }

    static func call391(_ a: ObjectDisposedException) {
    }

    static func call392(_ a0: String) {
        let r = ObjectDisposedException(a0)
    }

    static func call393(_ a: KeyNotFoundException) {
    }

    static func call394() {
        let r = KeyNotFoundException()
    }

    static func call395(_ a0: String) {
        let r = KeyNotFoundException(a0)
    }

    static func call396(_ a: OperationCanceledException) {
    }

    static func call397(_ a: IOException) {
    }

    static func call398(_ a0: String) {
        let r = IOException(a0)
    }

    static func call399(_ a0: String, _ a1: Exception) {
        let r = IOException(a0, a1)
    }

    static func call400(_ a: FileNotFoundException) {
    }

    static func call401(_ a0: String) {
        let r = FileNotFoundException(a0)
    }

    static func call402(_ a0: String) {
        let r = FileNotFoundException(a0)
    }

    static func call403(_ a: DirectoryNotFoundException) {
    }

    static func call404(_ a0: String) {
        let r = DirectoryNotFoundException(a0)
    }

    static func call405(_ a: InvalidDataException) {
    }

    static func call406(_ a0: String) {
        let r = InvalidDataException(a0)
    }

    static func call407(_ a: HttpRequestException) {
    }

    static func call408(_ a0: String) {
        let r = HttpRequestException(a0)
    }

    static func call409(_ me: HttpRequestException) {
        let r: HttpStatusCode? = me.statusCode
    }

    static func call410(_ a: JsonException) {
    }

    static func call411(_ a0: String) {
        let r = JsonException(a0)
    }

    static func call412(_ a0: String) throws {
        let r: String = try CS.readText(a0)
    }

    static func call413(_ a0: String, _ a1: String.Encoding) throws {
        let r: String = try CS.readText(a0, a1)
    }

    static func call414(_ a0: String) async throws {
        let r: String = try await CS.later({ try CS.readText(a0) })
    }

    static func call415(_ a0: String) throws {
        let r: [String] = try CS.readLines(a0)
    }

    static func call416(_ a0: String) throws {
        let r: [String] = try CS.readLines(a0)
    }

    static func call417(_ a0: String) async throws {
        let r: [String] = try await CS.later({ try CS.readLines(a0) })
    }

    static func call418(_ a0: String) throws {
        let r: [UInt8] = try CS.readBytes(a0)
    }

    static func call419(_ a0: String, _ a1: String) throws {
        try CS.writeText(a0, a1)
    }

    static func call420(_ a0: String, _ a1: String, _ a2: String.Encoding) throws {
        try CS.writeText(a0, a1, a2)
    }

    static func call421(_ a0: String, _ a1: String) async throws {
        try await CS.later({ try CS.writeText(a0, a1) })
    }

    static func call422(_ a0: String, _ a1: [String]) throws {
        try CS.writeLines(a0, a1)
    }

    static func call423(_ a0: String, _ a1: [String]) throws {
        try CS.writeLines(a0, a1)
    }

    static func call424(_ a0: String, _ a1: [UInt8]) throws {
        try CS.writeBytes(a0, a1)
    }

    static func call425(_ a0: String, _ a1: String) throws {
        try CS.appendText(a0, a1)
    }

    static func call426(_ a0: String, _ a1: [String]) throws {
        try CS.appendText(a0, a1.map({ x in x + "\n" }).joined())
    }

    static func call427(_ a0: String) {
        let r: Bool = CS.fileExists(a0)
    }

    static func call428(_ a0: String) throws {
        try CS.deleteFile(a0)
    }

    static func call429(_ a0: String, _ a1: String) throws {
        try CS.copyFile(a0, a1)
    }

    static func call430(_ a0: String, _ a1: String, _ a2: Bool) throws {
        try CS.copyFile(a0, a1, overwrite: a2)
    }

    static func call431(_ a0: String, _ a1: String) throws {
        try CS.moveFile(a0, a1)
    }

    static func call432(_ a0: String, _ a1: String, _ a2: Bool) throws {
        try CS.moveFile(a0, a1, overwrite: a2)
    }

    static func call433(_ a0: String) throws {
        let r: Date = try CS.fileDate(a0)
    }

    static func call434(_ a0: String) throws {
        let r: StreamReader = try StreamReader(a0)
    }

    static func call435(_ a0: String) throws {
        let r: StreamWriter = try StreamWriter(a0)
    }

    static func call436(_ a0: String) throws {
        let r: StreamWriter = try StreamWriter(a0, true)
    }

    static func call437(_ a0: String) {
        let r: Bool = CS.folderExists(a0)
    }

    static func call438(_ a0: String) throws {
        try CS.createFolder(a0)
    }

    static func call439(_ a0: String) throws {
        try CS.deleteFolder(a0, false)
    }

    static func call440(_ a0: String, _ a1: Bool) throws {
        try CS.deleteFolder(a0, a1)
    }

    static func call441(_ a0: String) throws {
        let r: [String] = try CS.files(a0)
    }

    static func call442(_ a0: String) throws {
        let r: [String] = try CS.files(a0)
    }

    static func call443(_ a0: String, _ a1: String) throws {
        let r: [String] = try CS.files(a0, a1)
    }

    static func call444(_ a0: String, _ a1: String) throws {
        let r: [String] = try CS.files(a0, a1)
    }

    static func call445(_ a0: String, _ a1: String, _ a2: Bool) throws {
        let r: [String] = try CS.files(a0, a1, deep: a2)
    }

    static func call446(_ a0: String, _ a1: String, _ a2: Bool) throws {
        let r: [String] = try CS.files(a0, a1, deep: a2)
    }

    static func call447(_ a0: String) throws {
        let r: [String] = try CS.folders(a0)
    }

    static func call448(_ a0: String) throws {
        let r: [String] = try CS.folders(a0)
    }

    static func call449() {
        let r: Bool = true
    }

    static func call450() {
        let r: Bool = false
    }

    static func call451(_ a: Bool) {
    }

    static func call452() {
        let r: String = FileManager.default.currentDirectoryPath
    }

    static func call453(_ a0: String, _ a1: String) {
        let r: String = CS.path([a0, a1])
    }

    static func call454(_ a0: String, _ a1: String, _ a2: String) {
        let r: String = CS.path([a0, a1, a2])
    }

    static func call455(_ a0: [String]) {
        let r: String = CS.path(a0)
    }

    static func call456(_ a0: String) {
        let r: String = (a0 as NSString).lastPathComponent
    }

    static func call457(_ a0: String) {
        let r: String = ((a0 as NSString).lastPathComponent as NSString).deletingPathExtension
    }

    static func call458(_ a0: String) {
        let r: String = CS.fileExtension(a0)
    }

    static func call459(_ a0: String) {
        let r: String = (a0 as NSString).deletingLastPathComponent
    }

    static func call460(_ a0: String, _ a1: String) {
        let r: String = CS.changeExtension(a0, a1)
    }

    static func call461(_ a0: String) {
        let r: String = URL(fileURLWithPath: a0).standardizedFileURL.path
    }

    static func call462() {
        let r: String = NSTemporaryDirectory()
    }

    static func call463() {
        let r: String = CS.tempFile()
    }

    static func call464() {
        let r: String = UUID().uuidString.prefix(8) + ".tmp"
    }

    static func call465(_ a0: String) {
        let r: Bool = a0.hasPrefix("/")
    }

    static func call466() {
        let r: Unicode.Scalar = ("/" as Unicode.Scalar)
    }

    static func call467() {
        let r: [Unicode.Scalar] = (["/", ":", "\0"] as [Unicode.Scalar])
    }

    static func call468(_ a: StreamReader) {
    }

    static func call469(_ a: StreamReader) {
    }

    static func call470(_ a0: String) throws {
        let r = try StreamReader(a0)
    }

    static func call471(_ me: StreamReader) {
        let r: String? = me.readLine()
    }

    static func call472(_ me: StreamReader) {
        let r: String = me.readToEnd()
    }

    static func call473(_ me: StreamReader) {
        let r: Bool = me.endOfStream
    }

    static func call474(_ me: StreamReader) {
        me.close()
    }

    static func call475(_ me: StreamReader) {
        me.close()
    }

    static func call476(_ me: StreamReader) {
        let r: String? = me.readLine()
    }

    static func call477(_ a: StreamWriter) {
    }

    static func call478(_ a: StreamWriter) {
    }

    static func call479(_ a0: String) throws {
        let r = try StreamWriter(a0)
    }

    static func call480(_ a0: String, _ a1: Bool) throws {
        let r = try StreamWriter(a0, a1)
    }

    static func call481(_ me: StreamWriter, _ a0: Unicode.Scalar) {
        me.write(String(a0))
    }

    static func call482(_ me: StreamWriter) {
        me.write("\n")
    }

    static func call483(_ me: StreamWriter, _ a0: Unicode.Scalar) {
        me.write(String(a0) + "\n")
    }

    static func call484(_ me: StreamWriter) {
        me.flush()
    }

    static func call485(_ me: StreamWriter) {
        me.flush()
    }

    static func call486(_ me: StreamWriter) {
        me.close()
    }

    static func call487(_ me: StreamWriter) {
        me.close()
    }

    static func call488(_ me: StreamWriter) {
        me.close()
    }

    static func call489() {
        let r: String = "\n"
    }

    static func call490(_ a0: SpecialFolder) {
        let r: String = CS.folder(a0)
    }

    static func call491() {
        let r: String = FileManager.default.currentDirectoryPath
    }

    static func call492(_ me: Void) {
        let r: String = Bundle.main.bundlePath
    }

    static func call493() {
        let r: String = Bundle.main.bundlePath
    }

    static func call494() {
        let r: Void = ()
    }

    static func call495(_ a: Void) {
    }

    static func call496() {
        let r: Int = Int(ProcessInfo.processInfo.systemUptime * 1000)
    }

    static func call497() {
        let r: Int = Int(ProcessInfo.processInfo.systemUptime * 1000)
    }

    static func call498() {
        let r: Int = ProcessInfo.processInfo.processorCount
    }

    static func call499(_ a: CSForm) {
    }

    static func call500(_ a: CSControl) {
    }

    static func call501(_ a: CSControl) {
    }

    static func call502(_ a: CSControl) {
    }

    static func call503(_ a: CSLabel) {
    }

    static func call504(_ a: CSTextBox) {
    }

    static func call505(_ a: CSTextBox) {
    }

    static func call506(_ a: CSButton) {
    }

    static func call507(_ a: CSButton) {
    }

    static func call508(_ a: CSCheckBox) {
    }

    static func call509(_ a: CSRadioButton) {
    }

    static func call510(_ a: CSComboBox) {
    }

    static func call511(_ a: CSListBox) {
    }

    static func call512(_ a: CSListBox) {
    }

    static func call513(_ a: CSNumeric) {
    }

    static func call514(_ a: CSSlider) {
    }

    static func call515(_ a: CSProgress) {
    }

    static func call516(_ a: CSDatePicker) {
    }

    static func call517(_ a: CSPanel) {
    }

    static func call518(_ a: CSPanel) {
    }

    static func call519(_ a: CSPanel) {
    }

    static func call520(_ a: CSTimer) {
    }

    static func call521(_ a: CSControls) {
    }

    static func call522(_ a: CSItems) {
    }

    static func call523(_ a: CSItems) {
    }

    static func call524(_ a: DialogResult) {
    }

    static func call525(_ a: MessageBoxButtons) {
    }

    static func call526(_ a: MessageBoxIcon) {
    }

    static func call527(_ a0: CSForm) {
        CSScreen.show(a0)
    }

    static func call528() {
        CS.unused(nil)
    }

    static func call529() {
        CS.unused(nil)
    }

    static func call530() {
        CS.unused(nil)
    }

    static func call531() {
        let r: Bool = true
    }

    static func call532() {
        let r: String = Bundle.main.bundlePath
    }

    static func call533(_ a0: String) {
        CSScreen.message(a0)
    }

    static func call534(_ a0: String, _ a1: String) {
        CSScreen.message(a0, a1)
    }

    static func call535(_ a0: String, _ a1: String, _ a2: MessageBoxButtons) throws {
        try CSScreen.message(a0, a1, a2)
    }

    static func call536(_ a0: String, _ a1: String, _ a2: MessageBoxButtons) throws {
        try CSScreen.message(a0, a1, a2)
    }

    static func call537() {
        let r = CSControl()
    }

    static func call538(_ me: CSControl) {
        let r: String = me.text
    }

    static func call539(_ me: CSControl, _ v: String) {
        me.text = v
    }

    static func call540(_ me: CSForm) {
        let r: String = me.text
    }

    static func call541(_ me: CSForm, _ v: String) {
        me.text = v
    }

    static func call542(_ me: CSControl) {
        let r: String = me.name
    }

    static func call543(_ me: CSControl, _ v: String) {
        me.name = v
    }

    static func call544(_ me: CSControl) {
        let r: Bool = me.visible
    }

    static func call545(_ me: CSControl, _ v: Bool) {
        me.visible = v
    }

    static func call546(_ me: CSControl) {
        let r: Bool = me.enabled
    }

    static func call547(_ me: CSControl, _ v: Bool) {
        me.enabled = v
    }

    static func call548(_ me: CSControl) {
        let r: Any? = me.tag
    }

    static func call549(_ me: CSControl, _ v: Any?) {
        me.tag = v
    }

    static func call550(_ me: CSControl) {
        let r: Int = me.top
    }

    static func call551(_ me: CSControl, _ v: Int) {
        me.top = v
    }

    static func call552(_ me: CSControl) {
        let r: Int = me.left
    }

    static func call553(_ me: CSControl, _ v: Int) {
        me.left = v
    }

    static func call554(_ me: CSControl) {
        let r: Int = me.width
    }

    static func call555(_ me: CSControl, _ v: Int) {
        me.width = v
    }

    static func call556(_ me: CSControl) {
        let r: Int = me.height
    }

    static func call557(_ me: CSControl, _ v: Int) {
        me.height = v
    }

    static func call558(_ me: CSControl) {
        let r: CSPoint = me.location
    }

    static func call559(_ me: CSControl, _ v: CSPoint) {
        me.location = v
    }

    static func call560(_ me: CSControl) {
        let r: CSSize = me.size
    }

    static func call561(_ me: CSControl, _ v: CSSize) {
        me.size = v
    }

    static func call562(_ me: CSForm) {
        let r: CSSize = me.size
    }

    static func call563(_ me: CSForm, _ v: CSSize) {
        me.size = v
    }

    static func call564(_ me: CSForm) {
        let r: CSSize = me.size
    }

    static func call565(_ me: CSForm, _ v: CSSize) {
        me.size = v
    }

    static func call566(_ me: CSControl) {
        let r: CSSize = me.size
    }

    static func call567(_ me: CSControl, _ v: CSSize) {
        me.size = v
    }

    static func call568(_ me: CSControl, _ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        me.setBounds(a0, a1, a2, a3)
    }

    static func call569(_ me: CSControl) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call570(_ me: CSControl, _ v: CSColor) {
        me.backColor = v
    }

    static func call571(_ me: CSForm) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call572(_ me: CSForm, _ v: CSColor) {
        me.backColor = v
    }

    static func call573(_ me: CSButton) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call574(_ me: CSButton, _ v: CSColor) {
        me.backColor = v
    }

    static func call575(_ me: CSTextBox) {
        let r: CSColor = me.backColor ?? CSColor(240, 240, 240)
    }

    static func call576(_ me: CSTextBox, _ v: CSColor) {
        me.backColor = v
    }

    static func call577(_ me: CSControl) {
        let r: CSColor = me.foreColor ?? CSColor(0, 0, 0)
    }

    static func call578(_ me: CSControl, _ v: CSColor) {
        me.foreColor = v
    }

    static func call579(_ me: CSTextBox) {
        let r: CSColor = me.foreColor ?? CSColor(0, 0, 0)
    }

    static func call580(_ me: CSTextBox, _ v: CSColor) {
        me.foreColor = v
    }

    static func call581(_ me: CSControl) {
        let r: CSFont = me.font ?? CSFont("Segoe UI", 9)
    }

    static func call582(_ me: CSControl, _ v: CSFont) {
        me.font = v
    }

    static func call583(_ me: CSControl) {
        let r: CSControls = me.controls
    }

    static func call584(_ me: CSControl) {
        me.show()
    }

    static func call585(_ me: CSControl) {
        me.hide()
    }

    static func call586(_ me: CSControl) {
        me.focus()
    }

    static func call587(_ me: CSControl) {
        CS.unused(me)
    }

    static func call588(_ me: CSControl) {
        CS.unused(me)
    }

    static func call589(_ me: CSControl) {
        CS.unused(me)
    }

    static func call590(_ me: CSControl) {
        CS.unused(me)
    }

    static func call591(_ me: CSControl) {
        CS.unused(me)
    }

    static func call592(_ me: CSControl) {
        CS.unused(me)
    }

    static func call593(_ me: CSControl) {
        CS.unused(me)
    }

    static func call594(_ me: CSControl) {
        CS.unused(me)
    }

    static func call595(_ me: CSControl) {
        CS.unused(me)
    }

    static func call596(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Anchor = default(global::System.Windows.Forms.AnchorStyles)
    }

    static func call597(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Dock = default(global::System.Windows.Forms.DockStyle)
    }

    static func call598(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call599(_ me: CSLabel) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call600(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.AutoSize = default(bool)
    }

    static func call601(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Margin = default(global::System.Windows.Forms.Padding)
    }

    static func call602(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Padding = default(global::System.Windows.Forms.Padding)
    }

    static func call603(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.TabIndex = default(int)
    }

    static func call604(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.TabStop = default(bool)
    }

    static func call605(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.Cursor = default(global::System.Windows.Forms.Cursor)
    }

    static func call606(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.UseVisualStyleBackColor = default(bool)
    }

    static func call607(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.FlatStyle = default(global::System.Windows.Forms.FlatStyle)
    }

    static func call608(_ me: CSButton) {
        // Left out, it has no meaning on an iPhone: me.TextAlign = default(global::System.Drawing.ContentAlignment)
    }

    static func call609(_ me: CSLabel) {
        // Left out, it has no meaning on an iPhone: me.TextAlign = default(global::System.Drawing.ContentAlignment)
    }

    static func call610(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.StartPosition = default(global::System.Windows.Forms.FormStartPosition)
    }

    static func call611(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.FormBorderStyle = default(global::System.Windows.Forms.FormBorderStyle)
    }

    static func call612(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MaximizeBox = default(bool)
    }

    static func call613(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MinimizeBox = default(bool)
    }

    static func call614(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MinimumSize = default(global::System.Drawing.Size)
    }

    static func call615(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.MaximumSize = default(global::System.Drawing.Size)
    }

    static func call616(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.AcceptButton = default(global::System.Windows.Forms.IButtonControl)
    }

    static func call617(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.CancelButton = default(global::System.Windows.Forms.IButtonControl)
    }

    static func call618(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.KeyPreview = default(bool)
    }

    static func call619(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.TopMost = default(bool)
    }

    static func call620(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.ShowInTaskbar = default(bool)
    }

    static func call621(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.WindowState = default(global::System.Windows.Forms.FormWindowState)
    }

    static func call622(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.Icon = default(global::System.Drawing.Icon)
    }

    static func call623(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScaleMode = default(global::System.Windows.Forms.AutoScaleMode)
    }

    static func call624(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScaleDimensions = default(global::System.Drawing.SizeF)
    }

    static func call625(_ me: CSControl) {
        // Left out, it has no meaning on an iPhone: me.AutoScroll = default(bool)
    }

    static func call626(_ me: CSForm) {
        // Left out, it has no meaning on an iPhone: me.AutoScroll = default(bool)
    }

    static func call627(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.BorderStyle = default(global::System.Windows.Forms.BorderStyle)
    }

    static func call628(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.ScrollBars = default(global::System.Windows.Forms.ScrollBars)
    }

    static func call629(_ me: CSTextBox) {
        // Left out, it has no meaning on an iPhone: me.WordWrap = default(bool)
    }

    static func call630(_ me: CSComboBox) {
        // Left out, it has no meaning on an iPhone: me.DropDownStyle = default(global::System.Windows.Forms.ComboBoxStyle)
    }

    static func call631(_ me: CSListBox) {
        // Left out, it has no meaning on an iPhone: me.FormattingEnabled = default(bool)
    }

    static func call632(_ me: CSProgress) {
        // Left out, it has no meaning on an iPhone: me.Style = default(global::System.Windows.Forms.ProgressBarStyle)
    }

    static func call633(_ me: CSSlider) {
        // Left out, it has no meaning on an iPhone: me.TickFrequency = default(int)
    }

    static func call634(_ me: CSDatePicker) {
        // Left out, it has no meaning on an iPhone: me.Format = default(global::System.Windows.Forms.DateTimePickerFormat)
    }

    static func call635() {
        let r = CSForm()
    }

    static func call636(_ me: CSForm) {
        me.show()
    }

    static func call637(_ me: CSForm) {
        CSScreen.open(me)
    }

    static func call638(_ me: CSForm) {
        CSScreen.close(me)
    }

    static func call639(_ me: CSForm) {
        let r: DialogResult = me.dialogResult
    }

    static func call640(_ me: CSForm, _ v: DialogResult) {
        me.dialogResult = v
    }

    static func call641(_ me: CSControls, _ a0: CSControl) {
        me.add(a0)
    }

    static func call642(_ me: CSControls, _ a0: [CSControl]) {
        me.addRange(a0)
    }

    static func call643(_ me: CSControls, _ a0: CSControl) {
        me.remove(a0)
    }

    static func call644(_ me: CSControls) {
        me.clear()
    }

    static func call645(_ me: CSControls, _ a0: Int) {
        let r: CSControl = me[a0]
    }

    static func call646() {
        let r = CSLabel()
    }

    static func call647() {
        let r = CSButton()
    }

    static func call648() {
        let r = CSPanel()
    }

    static func call649() {
        let r = CSPanel()
    }

    static func call650() {
        let r = CSPanel()
    }

    static func call651() {
        let r = CSTextBox()
    }

    static func call652(_ me: CSTextBox) {
        let r: Bool = me.multiline
    }

    static func call653(_ me: CSTextBox, _ v: Bool) {
        me.multiline = v
    }

    static func call654(_ me: CSTextBox) {
        let r: Bool = me.multiline
    }

    static func call655(_ me: CSTextBox, _ v: Bool) {
        me.multiline = v
    }

    static func call656(_ me: CSTextBox) {
        let r: Bool = me.readOnly
    }

    static func call657(_ me: CSTextBox, _ v: Bool) {
        me.readOnly = v
    }

    static func call658(_ me: CSTextBox) {
        let r: Unicode.Scalar = me.passwordChar
    }

    static func call659(_ me: CSTextBox, _ v: Unicode.Scalar) {
        me.passwordChar = v
    }

    static func call660(_ me: CSTextBox) {
        let r: Bool = me.password
    }

    static func call661(_ me: CSTextBox, _ v: Bool) {
        me.password = v
    }

    static func call662(_ me: CSTextBox) {
        let r: String = me.placeholder
    }

    static func call663(_ me: CSTextBox, _ v: String) {
        me.placeholder = v
    }

    static func call664(_ me: CSTextBox) {
        let r: Int = me.maxLength
    }

    static func call665(_ me: CSTextBox, _ v: Int) {
        me.maxLength = v
    }

    static func call666(_ me: CSTextBox) {
        me.clear()
    }

    static func call667(_ me: CSTextBox, _ a0: String) {
        me.appendText(a0)
    }

    static func call668(_ me: CSTextBox) {
        let r: [String] = CS.lines(me.text)
    }

    static func call669(_ me: CSTextBox) {
        CS.unused(me)
    }

    static func call670() {
        let r = CSCheckBox()
    }

    static func call671(_ me: CSCheckBox) {
        let r: Bool = me.checked
    }

    static func call672(_ me: CSCheckBox, _ v: Bool) {
        me.checked = v
    }

    static func call673() {
        let r = CSRadioButton()
    }

    static func call674(_ me: CSRadioButton) {
        let r: Bool = me.checked
    }

    static func call675(_ me: CSRadioButton, _ v: Bool) {
        me.checked = v
    }

    static func call676() {
        let r = CSComboBox()
    }

    static func call677() {
        let r = CSListBox()
    }

    static func call678(_ me: CSComboBox) {
        let r: CSItems = me.items
    }

    static func call679(_ me: CSListBox) {
        let r: CSItems = me.items
    }

    static func call680(_ me: CSComboBox) {
        let r: Int = me.selectedIndex
    }

    static func call681(_ me: CSComboBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call682(_ me: CSListBox) {
        let r: Int = me.selectedIndex
    }

    static func call683(_ me: CSListBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call684(_ me: CSListBox) {
        let r: Int = me.selectedIndex
    }

    static func call685(_ me: CSListBox, _ v: Int) {
        me.selectedIndex = v
    }

    static func call686(_ me: CSComboBox) {
        let r: Any? = me.selectedItem
    }

    static func call687(_ me: CSComboBox, _ v: Any?) {
        me.selectedItem = v
    }

    static func call688(_ me: CSListBox) {
        let r: Any? = me.selectedItem
    }

    static func call689(_ me: CSListBox, _ v: Any?) {
        me.selectedItem = v
    }

    static func call690(_ me: CSItems, _ a0: Any?) {
        me.add(a0)
    }

    static func call691(_ me: CSItems, _ a0: Any?) {
        me.add(a0)
    }

    static func call692(_ me: CSItems, _ a0: [Any]) {
        me.addRange(a0)
    }

    static func call693(_ me: CSItems, _ a0: [Any]) {
        me.addRange(a0)
    }

    static func call694(_ me: CSItems) {
        me.clear()
    }

    static func call695(_ me: CSItems) {
        me.clear()
    }

    static func call696(_ me: CSItems, _ a0: Any?) {
        me.remove(a0)
    }

    static func call697(_ me: CSItems, _ a0: Any?) {
        me.remove(a0)
    }

    static func call698(_ me: CSItems, _ a0: Int) {
        me.removeAt(a0)
    }

    static func call699(_ me: CSItems, _ a0: Int) {
        me.removeAt(a0)
    }

    static func call700(_ me: CSItems) {
        let r: Int = me.count
    }

    static func call701(_ me: CSItems) {
        let r: Int = me.count
    }

    static func call702(_ me: CSItems, _ a0: Any?) {
        let r: Bool = me.contains(a0)
    }

    static func call703(_ me: CSItems, _ a0: Any?) {
        let r: Bool = me.contains(a0)
    }

    static func call704(_ me: CSItems, _ a0: Int) {
        let r: Any = me[a0]
    }

    static func call705(_ me: CSItems, _ a0: Int) {
        let r: Any = me[a0]
    }

    static func call706() {
        let r = CSNumeric()
    }

    static func call707(_ me: CSNumeric) {
        let r: Decimal = me.value
    }

    static func call708(_ me: CSNumeric, _ v: Decimal) {
        me.value = v
    }

    static func call709(_ me: CSNumeric) {
        let r: Decimal = me.minimum
    }

    static func call710(_ me: CSNumeric, _ v: Decimal) {
        me.minimum = v
    }

    static func call711(_ me: CSNumeric) {
        let r: Decimal = me.maximum
    }

    static func call712(_ me: CSNumeric, _ v: Decimal) {
        me.maximum = v
    }

    static func call713(_ me: CSNumeric) {
        let r: Decimal = me.increment
    }

    static func call714(_ me: CSNumeric, _ v: Decimal) {
        me.increment = v
    }

    static func call715() {
        let r = CSSlider()
    }

    static func call716() {
        let r = CSProgress()
    }

    static func call717(_ me: CSSlider) {
        let r: Int = me.value
    }

    static func call718(_ me: CSSlider, _ v: Int) {
        me.value = v
    }

    static func call719(_ me: CSProgress) {
        let r: Int = me.value
    }

    static func call720(_ me: CSProgress, _ v: Int) {
        me.value = v
    }

    static func call721(_ me: CSSlider) {
        let r: Int = me.minimum
    }

    static func call722(_ me: CSSlider, _ v: Int) {
        me.minimum = v
    }

    static func call723(_ me: CSProgress) {
        let r: Int = me.minimum
    }

    static func call724(_ me: CSProgress, _ v: Int) {
        me.minimum = v
    }

    static func call725(_ me: CSSlider) {
        let r: Int = me.maximum
    }

    static func call726(_ me: CSSlider, _ v: Int) {
        me.maximum = v
    }

    static func call727(_ me: CSProgress) {
        let r: Int = me.maximum
    }

    static func call728(_ me: CSProgress, _ v: Int) {
        me.maximum = v
    }

    static func call729(_ me: CSProgress) {
        let r: Int = me.step
    }

    static func call730(_ me: CSProgress, _ v: Int) {
        me.step = v
    }

    static func call731(_ me: CSProgress) {
        me.performStep()
    }

    static func call732() {
        let r = CSDatePicker()
    }

    static func call733(_ me: CSDatePicker) {
        let r: Date = me.value
    }

    static func call734(_ me: CSDatePicker, _ v: Date) {
        me.value = v
    }

    static func call735() {
        let r = CSTimer()
    }

    static func call736(_ me: CSTimer) {
        let r: Int = me.interval
    }

    static func call737(_ me: CSTimer, _ v: Int) {
        me.interval = v
    }

    static func call738(_ me: CSTimer) {
        let r: Bool = me.enabled
    }

    static func call739(_ me: CSTimer, _ v: Bool) {
        me.enabled = v
    }

    static func call740(_ me: CSTimer) {
        me.start()
    }

    static func call741(_ me: CSTimer) {
        me.stop()
    }

    static func call742(_ me: CSControl, _ h: @escaping EventHandler) {
        me.click.append(h)
    }

    static func call743(_ me: CSControl, _ h: @escaping EventHandler) {
        me.textChanged.append(h)
    }

    static func call744(_ me: CSCheckBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call745(_ me: CSRadioButton, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call746(_ me: CSComboBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call747(_ me: CSListBox, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call748(_ me: CSNumeric, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call749(_ me: CSSlider, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call750(_ me: CSSlider, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call751(_ me: CSDatePicker, _ h: @escaping EventHandler) {
        me.changed.append(h)
    }

    static func call752(_ me: CSForm, _ h: @escaping EventHandler) {
        me.load.append(h)
    }

    static func call753(_ me: CSForm, _ h: @escaping EventHandler) {
        me.load.append(h)
    }

    static func call754(_ me: CSTimer, _ h: @escaping EventHandler) {
        me.tick.append(h)
    }

    static func call755(_ a0: String) {
        UIPasteboard.general.string = a0
    }

    static func call756() {
        let r: String = UIPasteboard.general.string ?? ""
    }

    static func call757(_ a: CSColor) {
    }

    static func call758(_ a0: Int, _ a1: Int, _ a2: Int) {
        let r: CSColor = CSColor(a0, a1, a2)
    }

    static func call759(_ a0: Int, _ a1: Int, _ a2: Int, _ a3: Int) {
        let r: CSColor = CSColor(a1, a2, a3, a0)
    }

    static func call760(_ me: CSColor) {
        let r: UInt8 = UInt8(me.r)
    }

    static func call761(_ me: CSColor) {
        let r: UInt8 = UInt8(me.g)
    }

    static func call762(_ me: CSColor) {
        let r: UInt8 = UInt8(me.b)
    }

    static func call763(_ me: CSColor) {
        let r: UInt8 = UInt8(me.a)
    }

    static func call764() {
        let r: CSColor = CSColor(0, 0, 0)
    }

    static func call765() {
        let r: CSColor = CSColor(255, 255, 255)
    }

    static func call766() {
        let r: CSColor = CSColor(255, 0, 0)
    }

    static func call767() {
        let r: CSColor = CSColor(0, 128, 0)
    }

    static func call768() {
        let r: CSColor = CSColor(0, 0, 255)
    }

    static func call769() {
        let r: CSColor = CSColor(255, 255, 0)
    }

    static func call770() {
        let r: CSColor = CSColor(255, 165, 0)
    }

    static func call771() {
        let r: CSColor = CSColor(128, 128, 128)
    }

    static func call772() {
        let r: CSColor = CSColor(211, 211, 211)
    }

    static func call773() {
        let r: CSColor = CSColor(169, 169, 169)
    }

    static func call774() {
        let r: CSColor = CSColor(173, 216, 230)
    }

    static func call775() {
        let r: CSColor = CSColor(0, 0, 139)
    }

    static func call776() {
        let r: CSColor = CSColor(144, 238, 144)
    }

    static func call777() {
        let r: CSColor = CSColor(0, 100, 0)
    }

    static func call778() {
        let r: CSColor = CSColor(139, 0, 0)
    }

    static func call779() {
        let r: CSColor = CSColor(128, 0, 128)
    }

    static func call780() {
        let r: CSColor = CSColor(255, 192, 203)
    }

    static func call781() {
        let r: CSColor = CSColor(165, 42, 42)
    }

    static func call782() {
        let r: CSColor = CSColor(255, 255, 255, 0)
    }

    static func call783(_ a: CSPoint) {
    }

    static func call784(_ a0: Int, _ a1: Int) {
        let r = CSPoint(a0, a1)
    }

    static func call785(_ me: CSPoint) {
        let r: Int = me.x
    }

    static func call786(_ me: CSPoint, _ v: Int) {
        var me = me
        me.x = v
    }

    static func call787(_ me: CSPoint) {
        let r: Int = me.y
    }

    static func call788(_ me: CSPoint, _ v: Int) {
        var me = me
        me.y = v
    }

    static func call789(_ a: CSSize) {
    }

    static func call790(_ a0: Int, _ a1: Int) {
        let r = CSSize(a0, a1)
    }

    static func call791(_ me: CSSize) {
        let r: Int = me.width
    }

    static func call792(_ me: CSSize, _ v: Int) {
        var me = me
        me.width = v
    }

    static func call793(_ me: CSSize) {
        let r: Int = me.height
    }

    static func call794(_ me: CSSize, _ v: Int) {
        var me = me
        me.height = v
    }

    static func call795(_ a: CSFont) {
    }

    static func call796(_ a0: String, _ a1: Float) {
        let r = CSFont(a0, a1)
    }

    static func call797(_ a0: String, _ a1: Float, _ a2: FontStyle) {
        let r = CSFont(a0, a1, a2)
    }

    static func call798(_ a: FontStyle) {
    }

    static func call799(_ me: CSFont) {
        let r: Float = me.size
    }

    static func call800(_ a: HttpClient) {
    }

    static func call801() {
        let r = HttpClient()
    }

    static func call802(_ me: HttpClient) {
        let r: TimeSpan = me.timeout
    }

    static func call803(_ me: HttpClient, _ v: TimeSpan) {
        me.timeout = v
    }

    static func call804(_ me: HttpClient) {
        let r: URL? = me.baseAddress
    }

    static func call805(_ me: HttpClient, _ v: URL) {
        me.baseAddress = v
    }

    static func call806(_ me: HttpClient) {
        let r: HttpHeaders = me.headers
    }

    static func call807(_ me: HttpClient, _ a0: String) async throws {
        let r: String = try await me.getString(a0)
    }

    static func call808(_ me: HttpClient, _ a0: URL) async throws {
        let r: String = try await me.getString(a0.absoluteString)
    }

    static func call809(_ me: HttpClient, _ a0: String) async throws {
        let r: [UInt8] = try await me.getBytes(a0)
    }

    static func call810(_ me: HttpClient, _ a0: String) async throws {
        let r: HttpResponseMessage = try await me.send("GET", a0, nil)
    }

    static func call811(_ me: HttpClient, _ a0: URL) async throws {
        let r: HttpResponseMessage = try await me.send("GET", a0.absoluteString, nil)
    }

    static func call812(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("POST", a0, a1)
    }

    static func call813(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("PUT", a0, a1)
    }

    static func call814(_ me: HttpClient, _ a0: String, _ a1: HttpContent) async throws {
        let r: HttpResponseMessage = try await me.send("PATCH", a0, a1)
    }

    static func call815(_ me: HttpClient, _ a0: String) async throws {
        let r: HttpResponseMessage = try await me.send("DELETE", a0, nil)
    }

    static func call816(_ me: HttpClient, _ a0: HttpRequestMessage) async throws {
        let r: HttpResponseMessage = try await me.send(a0)
    }

    static func call817(_ me: HttpClient) {
        me.close()
    }

    static func call818(_ a: HttpResponseMessage) {
    }

    static func call819(_ me: HttpResponseMessage) {
        let r: Bool = me.isSuccessStatusCode
    }

    static func call820(_ me: HttpResponseMessage) {
        let r: HttpStatusCode = me.statusCode
    }

    static func call821(_ me: HttpResponseMessage) {
        let r: String = me.reasonPhrase
    }

    static func call822(_ me: HttpResponseMessage) {
        let r: HttpContent = me.content
    }

    static func call823(_ me: HttpResponseMessage) {
        let r: HttpHeaders = me.headers
    }

    static func call824(_ me: HttpResponseMessage) throws {
        try me.ensureSuccessStatusCode()
    }

    static func call825(_ a: HttpContent) {
    }

    static func call826(_ a: HttpContent) {
    }

    static func call827(_ a: HttpContent) {
    }

    static func call828(_ a: HttpContent) {
    }

    static func call829(_ a0: String) {
        let r = HttpContent(a0)
    }

    static func call830(_ a0: String) {
        let r = HttpContent(a0)
    }

    static func call831(_ a0: String, _ a2: String) {
        let r = HttpContent(a0, type: a2)
    }

    static func call832(_ a0: [UInt8]) {
        let r = HttpContent(bytes: a0)
    }

    static func call833(_ a0: [(key: String, value: String)]) {
        let r = HttpContent(form: a0)
    }

    static func call834(_ me: HttpContent) async throws {
        let r: String = try await me.readAsString()
    }

    static func call835(_ me: HttpContent) async throws {
        let r: [UInt8] = try await me.readAsBytes()
    }

    static func call836(_ a: String) {
    }

    static func call837() {
        let r: String = "GET"
    }

    static func call838() {
        let r: String = "POST"
    }

    static func call839() {
        let r: String = "PUT"
    }

    static func call840() {
        let r: String = "DELETE"
    }

    static func call841() {
        let r: String = "HEAD"
    }

    static func call842(_ a: HttpRequestMessage) {
    }

    static func call843(_ a0: String, _ a1: String) {
        let r = HttpRequestMessage(a0, a1)
    }

    static func call844(_ me: HttpRequestMessage) {
        let r: HttpContent? = me.content
    }

    static func call845(_ me: HttpRequestMessage, _ v: HttpContent) {
        me.content = v
    }

    static func call846(_ me: HttpRequestMessage) {
        let r: HttpHeaders = me.headers
    }

    static func call847(_ a: HttpHeaders) {
    }

    static func call848(_ a: HttpHeaders) {
    }

    static func call849(_ a: HttpHeaders) {
    }

    static func call850(_ a: HttpHeaders) {
    }

    static func call851(_ me: HttpHeaders, _ a0: String, _ a1: String) {
        me.add(a0, a1)
    }

    static func call852(_ me: HttpHeaders, _ a0: String, _ a1: String) {
        me.tryAdd(a0, a1)
    }

    static func call853(_ me: HttpHeaders, _ a0: String) {
        let r: Bool = me.contains(a0)
    }

    static func call854(_ me: HttpHeaders, _ a0: String) {
        me.remove(a0)
    }

    static func call855(_ me: HttpHeaders) {
        me.clear()
    }

    static func call856(_ me: HttpHeaders) {
        let r: AuthenticationHeaderValue? = me.authorization
    }

    static func call857(_ me: HttpHeaders, _ v: AuthenticationHeaderValue) {
        me.authorization = v
    }

    static func call858(_ a: AuthenticationHeaderValue) {
    }

    static func call859(_ a0: String, _ a1: String) {
        let r = AuthenticationHeaderValue(a0, a1)
    }

    static func call860(_ a: HttpStatusCode) {
    }

    static func call861(_ a0: String) {
        let r: String = CS.urlEncode(a0).replacingOccurrences(of: "%20", with: "+")
    }

    static func call862(_ a0: String) {
        let r: String = CS.urlDecode(a0.replacingOccurrences(of: "+", with: " "))
    }

    static func call863(_ a0: String) {
        let r: String = CS.htmlEncode(a0)
    }

    static func call864(_ a0: String) throws {
        let r = try CS.url(a0)
    }

    static func call865(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call866(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call867(_ me: URL) {
        let r: String = me.absoluteString
    }

    static func call868(_ me: URL) {
        let r: String = me.host ?? ""
    }

    static func call869(_ me: URL) {
        let r: String = me.scheme ?? ""
    }

    static func call870(_ me: URL) {
        let r: String = me.path
    }

    static func call871(_ me: URL) {
        let r: String = me.path
    }

    static func call872(_ me: URL) {
        let r: Int = me.port ?? (me.scheme == "https" ? 443 : 80)
    }

    static func call873(_ me: URL) {
        let r: String = CS.query(me)
    }

    static func call874(_ a0: String) {
        let r: String = CS.urlEncode(a0)
    }

    static func call875(_ a0: String) {
        let r: String = CS.urlDecode(a0)
    }

    static func call876(_ a0: String) {
        let r: Bool = URL(string: a0) != nil
    }

    static func call877(_ a0: String, _ a1: JsonSerializerOptions) throws {
        let r: String = try CS.toJson(a0, a1)
    }

    static func call878(_ a0: String, _ a1: JsonSerializerOptions) throws {
        let r: String = try CS.fromJson(a0, String.self, a1)
    }

    static func call879(_ a: JsonSerializerOptions) {
    }

    static func call880() {
        let r = JsonSerializerOptions()
    }

    static func call881(_ me: JsonSerializerOptions) {
        let r: Bool = me.writeIndented
    }

    static func call882(_ me: JsonSerializerOptions, _ v: Bool) {
        me.writeIndented = v
    }

    static func call883(_ me: JsonSerializerOptions) {
        let r: Bool = me.propertyNameCaseInsensitive
    }

    static func call884(_ me: JsonSerializerOptions, _ v: Bool) {
        me.propertyNameCaseInsensitive = v
    }

    static func call885(_ me: JsonSerializerOptions) {
        let r: Bool = me.camelCase
    }

    static func call886(_ me: JsonSerializerOptions, _ v: Bool) {
        me.camelCase = v
    }

    static func call887(_ a: Bool) {
    }

    static func call888() {
        let r: Bool = true
    }

    static func call889(_ a: CSJson) {
    }

    static func call890(_ a0: String) throws {
        let r: CSJson = try CSJson.parse(a0)
    }

    static func call891(_ me: CSJson) {
        let r: CSJson = me
    }

    static func call892(_ me: CSJson) {
        CS.unused(me)
    }

    static func call893(_ a: CSJson) {
    }

    static func call894(_ me: CSJson, _ a0: String) throws {
        let r: CSJson = try me.getProperty(a0)
    }

    static func call895(_ me: CSJson, _ a0: String) {
        var a1: CSJson = CSJson.null
        let r: Bool = me.tryGetProperty(a0, &a1)
    }

    static func call896(_ me: CSJson) throws {
        let r: String? = try me.getString()
    }

    static func call897(_ me: CSJson) throws {
        let r: Int = try me.getInt()
    }

    static func call898(_ me: CSJson) throws {
        let r: Int = try me.getInt()
    }

    static func call899(_ me: CSJson) throws {
        let r: Double = try me.getDouble()
    }

    static func call900(_ me: CSJson) throws {
        let r: Decimal = try Decimal(me.getDouble())
    }

    static func call901(_ me: CSJson) throws {
        let r: Bool = try me.getBoolean()
    }

    static func call902(_ me: CSJson) throws {
        let r: Int = try me.enumerateArray().count
    }

    static func call903(_ me: CSJson) throws {
        let r: [CSJson] = try me.enumerateArray()
    }

    static func call904(_ me: CSJson) throws {
        let r: [CSJsonProperty] = try me.enumerateObject()
    }

    static func call905(_ a: [CSJson]) {
    }

    static func call906(_ a: [CSJsonProperty]) {
    }

    static func call907(_ a: CSJsonProperty) {
    }

    static func call908(_ me: CSJsonProperty) {
        let r: String = me.name
    }

    static func call909(_ me: CSJsonProperty) {
        let r: CSJson = me.value
    }

    static func call910(_ me: CSJson, _ a0: Int) throws {
        let r: CSJson = try me.enumerateArray()[a0]
    }

    static func call911(_ me: CSJson) {
        let r: JsonValueKind = me.valueKind
    }

    static func call912(_ a: JsonValueKind) {
    }

    static func call913(_ me: CSJson) {
        let r: String = me.description
    }

    static func call914(_ me: CSJson) {
        let r: String = me.description
    }

    static func call915(_ a0: String) throws {
        let r: String = try CS.toJson(a0, nil)
    }

    static func call916(_ a0: String, _ a1: Bool) throws {
        let r: String = try CS.toJson(a0, CS.with(JsonSerializerOptions(), { $0.writeIndented = a1 }))
    }

    static func call917(_ a: Bool) {
    }

    static func call918() {
        let r: Bool = true
    }

    static func call919() {
        let r: Bool = false
    }

    static func call920(_ a0: String) throws {
        let r: String = try CS.fromJson(a0, String.self, CS.with(JsonSerializerOptions(), { $0.propertyNameCaseInsensitive = true }))
    }

    static func call921(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = a0.filter(a1)
    }

    static func call922(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [Int] = CS.select(a0, a1)
    }

    static func call923(_ a0: [String], _ a1: @escaping (String) -> [Int]) {
        let r: [Int] = a0.flatMap(a1)
    }

    static func call924(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1)
    }

    static func call925(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = CS.orderBy(a0, a1, descending: true)
    }

    static func call926(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = a0.thenBy(a1)
    }

    static func call927(_ a0: CSOrdered<String>, _ a1: @escaping (String) -> Int) {
        let r: CSOrdered<String> = a0.thenBy(a1, descending: true)
    }

    static func call928(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [CSGroup<Int, String>] = CS.groupBy(a0, a1)
    }

    static func call929(_ a0: [String], _ a1: @escaping (String) -> Int, _ a2: @escaping (String) -> String) {
        let r: [CSGroup<Int, String>] = CS.groupBy(a0, a1, a2)
    }

    static func call930(_ me: CSGroup<Int, String>) {
        let r: Int = me.key
    }

    static func call931(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call932(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call933(_ a0: [String]) {
        let r: [String] = a0
    }

    static func call934(_ a0: [String]) {
        let r: Set<String> = Set(a0)
    }

    static func call935(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: [Int: String] = try CS.toDictionary(a0, a1, { x in x })
    }

    static func call936(_ a0: [String], _ a1: @escaping (String) -> Int, _ a2: @escaping (String) -> String) throws {
        let r: [Int: String] = try CS.toDictionary(a0, a1, a2)
    }

    static func call937(_ a0: [String]) throws {
        let r: String = try CS.first(a0)
    }

    static func call938(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.first(a0, a1)
    }

    static func call939(_ a0: [String]) {
        let r: String? = a0.first
    }

    static func call940(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.first(where: a1)
    }

    static func call941(_ a0: [String]) throws {
        let r: String = try CS.last(a0)
    }

    static func call942(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.last(a0, a1)
    }

    static func call943(_ a0: [String]) {
        let r: String? = a0.last
    }

    static func call944(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: String? = a0.last(where: a1)
    }

    static func call945(_ a0: [String]) throws {
        let r: String = try CS.single(a0)
    }

    static func call946(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String = try CS.single(a0.filter(a1))
    }

    static func call947(_ a0: [String]) throws {
        let r: String? = try CS.singleOrNil(a0)
    }

    static func call948(_ a0: [String], _ a1: @escaping (String) -> Bool) throws {
        let r: String? = try CS.singleOrNil(a0.filter(a1))
    }

    static func call949(_ a0: [String], _ a1: Int) {
        let r: String = a0[a1]
    }

    static func call950(_ a0: [String], _ a1: Int) {
        let r: String? = CS.itemOrNil(a0, a1)
    }

    static func call951(_ a0: [String]) {
        let r: Bool = !a0.isEmpty
    }

    static func call952(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.contains(where: a1)
    }

    static func call953(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Bool = a0.allSatisfy(a1)
    }

    static func call954(_ a0: [String]) {
        let r: Int = a0.count
    }

    static func call955(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: Int = a0.filter(a1).count
    }

    static func call956(_ a0: [String], _ a1: String) {
        let r: Bool = a0.contains(a1)
    }

    static func call957(_ a0: [Int]) {
        let r: Int = a0.reduce(0, +)
    }

    static func call958(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: Int = CS.sum(a0, a1)
    }

    static func call959(_ a0: [Int]) throws {
        let r: Double = try CS.average(a0, { x in x })
    }

    static func call960(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Double = try CS.average(a0, a1)
    }

    static func call961(_ a0: [Int]) throws {
        let r: Int = try CS.min(a0, { x in x })
    }

    static func call962(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Int = try CS.min(a0, a1)
    }

    static func call963(_ a0: [Int]) throws {
        let r: Int = try CS.max(a0, { x in x })
    }

    static func call964(_ a0: [String], _ a1: @escaping (String) -> Int) throws {
        let r: Int = try CS.max(a0, a1)
    }

    static func call965(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: String? = CS.orderBy(a0, a1).items.first
    }

    static func call966(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: String? = CS.orderBy(a0, a1, descending: true).items.first
    }

    static func call967(_ a0: [String], _ a1: @escaping (String, String) -> String) throws {
        let r: String = try CS.aggregate(a0, a1)
    }

    static func call968(_ a0: [String], _ a1: String, _ a2: @escaping (String, String) -> String) {
        let r: String = a0.reduce(a1, a2)
    }

    static func call969(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.prefix(Swift.max(0, a1)))
    }

    static func call970(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.dropFirst(Swift.max(0, a1)))
    }

    static func call971(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.suffix(Swift.max(0, a1)))
    }

    static func call972(_ a0: [String], _ a1: Int) {
        let r: [String] = Array(a0.dropLast(Swift.max(0, a1)))
    }

    static func call973(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = Array(a0.prefix(while: a1))
    }

    static func call974(_ a0: [String], _ a1: @escaping (String) -> Bool) {
        let r: [String] = Array(a0.drop(while: a1))
    }

    static func call975(_ a0: [String]) {
        let r: [String] = CS.distinct(a0, { x in x })
    }

    static func call976(_ a0: [String], _ a1: @escaping (String) -> Int) {
        let r: [String] = CS.distinct(a0, a1)
    }

    static func call977(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.distinct(a0 + a1, { x in x })
    }

    static func call978(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.intersect(a0, a1)
    }

    static func call979(_ a0: [String], _ a1: [String]) {
        let r: [String] = CS.except(a0, a1)
    }

    static func call980(_ a0: [String], _ a1: [String]) {
        let r: [String] = a0 + a1
    }

    static func call981(_ a0: [String], _ a1: String) {
        let r: [String] = a0 + [a1]
    }

    static func call982(_ a0: [String], _ a1: String) {
        let r: [String] = [a1] + a0
    }

    static func call983(_ a0: [String]) {
        let r: [String] = Array(a0.reversed())
    }

    static func call984(_ a0: [String], _ a1: [String], _ a2: @escaping (String, String) -> Int) {
        let r: [Int] = zip(a0, a1).map(a2)
    }

    static func call985(_ a0: [String], _ a1: [String]) {
        let r: Bool = a0 == a1
    }

    static func call986(_ a0: [String], _ a1: Int) {
        let r: [[String]] = CS.chunk(a0, a1)
    }

    static func call987(_ a0: [String], _ a1: [String], _ a2: @escaping (String) -> Int, _ a3: @escaping (String) -> Int, _ a4: @escaping (String, String) -> Int) {
        let r: [Int] = CS.joinLists(a0, a1, a2, a3, a4)
    }

    static func call988(_ a0: [Any]) {
        let r: [Int] = CS.ofType(a0, Int.self)
    }

    static func call989(_ a0: [Any]) {
        let r: [Int] = CS.cast(a0, to: Int.self)
    }

    static func call990(_ a0: [String], _ a1: String) {
        let r: [String] = CS.ifEmpty(a0, a1)
    }

    static func call991(_ a0: Int, _ a1: Int) {
        let r: [Int] = Array(a0..<(a0 + a1))
    }

    static func call992(_ a0: Int, _ a1: Int) {
        let r: [Int] = Array(repeating: a0, count: a1)
    }

    static func call993() {
        let r = [Int]()
    }

    static func call994(_ a: CSRegex) {
    }

    static func call995(_ a: CSMatch) {
    }

    static func call996(_ a: [CSMatch]) {
    }

    static func call997(_ a: CSCapture) {
    }

    static func call998(_ a: CSCapture) {
    }

    static func call999(_ a: CSGroups) {
    }

    static func call1000(_ a: RegexOptions) {
    }

    static func call1001(_ a: @escaping (CSMatch) throws -> String) {
    }

    static func call1002(_ a0: String) throws {
        let r = try CSRegex(a0)
    }

    static func call1003(_ a0: String, _ a1: RegexOptions) throws {
        let r = try CSRegex(a0, a1)
    }

    static func call1004(_ a0: String, _ a1: String) throws {
        let r: Bool = try CSRegex(a1).isMatch(a0)
    }

    static func call1005(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: Bool = try CSRegex(a1, a2).isMatch(a0)
    }

    static func call1006(_ me: CSRegex, _ a0: String) {
        let r: Bool = me.isMatch(a0)
    }

    static func call1007(_ a0: String, _ a1: String) throws {
        let r: CSMatch = try CSRegex(a1).match(a0)
    }

    static func call1008(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: CSMatch = try CSRegex(a1, a2).match(a0)
    }

    static func call1009(_ me: CSRegex, _ a0: String) {
        let r: CSMatch = me.match(a0)
    }

    static func call1010(_ a0: String, _ a1: String) throws {
        let r: [CSMatch] = try CSRegex(a1).matches(a0)
    }

    static func call1011(_ a0: String, _ a1: String, _ a2: RegexOptions) throws {
        let r: [CSMatch] = try CSRegex(a1, a2).matches(a0)
    }

    static func call1012(_ me: CSRegex, _ a0: String) {
        let r: [CSMatch] = me.matches(a0)
    }

    static func call1013(_ a0: String, _ a1: String, _ a2: String) throws {
        let r: String = try CSRegex(a1).replace(a0, a2)
    }

    static func call1014(_ a0: String, _ a1: String, _ a2: String, _ a3: RegexOptions) throws {
        let r: String = try CSRegex(a1, a3).replace(a0, a2)
    }

    static func call1015(_ a0: String, _ a1: String, _ a2: @escaping (CSMatch) throws -> String) throws {
        let r: String = try CSRegex(a1).replace(a0, a2)
    }

    static func call1016(_ me: CSRegex, _ a0: String, _ a1: String) {
        let r: String = me.replace(a0, a1)
    }

    static func call1017(_ me: CSRegex, _ a0: String, _ a1: @escaping (CSMatch) throws -> String) throws {
        let r: String = try me.replace(a0, a1)
    }

    static func call1018(_ a0: String, _ a1: String) throws {
        let r: [String] = try CSRegex(a1).split(a0)
    }

    static func call1019(_ me: CSRegex, _ a0: String) {
        let r: [String] = me.split(a0)
    }

    static func call1020(_ a0: String) {
        let r: String = NSRegularExpression.escapedPattern(for: a0)
    }

    static func call1021(_ me: [CSMatch]) {
        let r: Int = me.count
    }

    static func call1022(_ me: [CSMatch], _ a0: Int) {
        let r: CSMatch = me[a0]
    }

    static func call1023(_ me: CSCapture) {
        let r: Bool = me.success
    }

    static func call1024(_ me: CSCapture) {
        let r: String = me.value
    }

    static func call1025(_ me: CSCapture) {
        let r: Int = me.index
    }

    static func call1026(_ me: CSCapture) {
        let r: Int = me.length
    }

    static func call1027(_ me: CSCapture) {
        let r: String = me.value
    }

    static func call1028(_ me: CSMatch) {
        let r: CSGroups = me.groups
    }

    static func call1029(_ me: CSGroups, _ a0: Int) {
        let r: CSCapture = me[a0]
    }

    static func call1030(_ me: CSGroups, _ a0: String) {
        let r: CSCapture = me[a0]
    }

    static func call1031(_ me: CSGroups) {
        let r: Int = me.count
    }

    static func call1032(_ me: String) {
        let r: Int = CS.length(me)
    }

    static func call1033(_ me: String, _ a0: Int) {
        let r: Unicode.Scalar = CS.at(me, a0)
    }

    static func call1034() {
        let r: String = ""
    }

    static func call1035(_ me: String) {
        let r: String = me.uppercased()
    }

    static func call1036(_ me: String) {
        let r: String = me.uppercased()
    }

    static func call1037(_ me: String) {
        let r: String = me.lowercased()
    }

    static func call1038(_ me: String) {
        let r: String = me.lowercased()
    }

    static func call1039(_ me: String) {
        let r: String = me.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func call1040(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0])
    }

    static func call1041(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0)
    }

    static func call1042(_ me: String) {
        let r: String = CS.trim(me, nil, end: false)
    }

    static func call1043(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0], end: false)
    }

    static func call1044(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0, end: false)
    }

    static func call1045(_ me: String) {
        let r: String = CS.trim(me, nil, start: false)
    }

    static func call1046(_ me: String, _ a0: Unicode.Scalar) {
        let r: String = CS.trim(me, [a0], start: false)
    }

    static func call1047(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: String = CS.trim(me, a0, start: false)
    }

    static func call1048(_ me: String, _ a0: Int) {
        let r: String = CS.substring(me, a0)
    }

    static func call1049(_ me: String, _ a0: Int, _ a1: Int) {
        let r: String = CS.substring(me, a0, a1)
    }

    static func call1050(_ me: String, _ a0: Int) {
        let r: String = CS.slice(me, 0, a0)
    }

    static func call1051(_ me: String, _ a0: Int, _ a1: Int) {
        let r: String = CS.remove(me, a0, a1)
    }

    static func call1052(_ me: String, _ a0: Int, _ a1: String) {
        let r: String = CS.insert(me, a0, a1)
    }

    static func call1053(_ me: String, _ a0: String) {
        let r: Bool = CS.contains(me, a0)
    }

    static func call1054(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.contains(a0)
    }

    static func call1055(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.indexOf(me, a0, comparison: a1) >= 0
    }

    static func call1056(_ me: String, _ a0: String) {
        let r: Bool = CS.startsWith(me, a0)
    }

    static func call1057(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.first == a0
    }

    static func call1058(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.startsWith(me, a0, a1)
    }

    static func call1059(_ me: String, _ a0: String) {
        let r: Bool = CS.endsWith(me, a0)
    }

    static func call1060(_ me: String, _ a0: Unicode.Scalar) {
        let r: Bool = me.unicodeScalars.last == a0
    }

    static func call1061(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.endsWith(me, a0, a1)
    }

    static func call1062(_ me: String, _ a0: String) {
        let r: Int = CS.indexOf(me, a0)
    }

    static func call1063(_ me: String, _ a0: Unicode.Scalar) {
        let r: Int = CS.indexOf(me, String(a0))
    }

    static func call1064(_ me: String, _ a0: String, _ a1: Int) {
        let r: Int = CS.indexOf(me, a0, from: a1)
    }

    static func call1065(_ me: String, _ a0: Unicode.Scalar, _ a1: Int) {
        let r: Int = CS.indexOf(me, String(a0), from: a1)
    }

    static func call1066(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Int = CS.indexOf(me, a0, comparison: a1)
    }

    static func call1067(_ me: String, _ a0: String, _ a1: Int, _ a2: StringComparison) {
        let r: Int = CS.indexOf(me, a0, from: a1, comparison: a2)
    }

    static func call1068(_ me: String, _ a0: String) {
        let r: Int = CS.lastIndexOf(me, a0)
    }

    static func call1069(_ me: String, _ a0: Unicode.Scalar) {
        let r: Int = CS.lastIndexOf(me, String(a0))
    }

    static func call1070(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: Int = CS.indexOfAny(me, a0)
    }

    static func call1071(_ me: String, _ a0: String, _ a1: String) {
        let r: String = me.replacingOccurrences(of: a0, with: a1)
    }

    static func call1072(_ me: String, _ a0: Unicode.Scalar, _ a1: Unicode.Scalar) {
        let r: String = me.replacingOccurrences(of: String(a0), with: String(a1))
    }

    static func call1073(_ me: String, _ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: String = CS.replace(me, a0, a1, a2)
    }

    static func call1074(_ me: String, _ a0: [Unicode.Scalar]) {
        let r: [String] = CS.split(me, a0)
    }

    static func call1075(_ me: String, _ a0: Unicode.Scalar, _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, [a0], options: a1)
    }

    static func call1076(_ me: String, _ a0: [Unicode.Scalar], _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, a0, options: a1)
    }

    static func call1077(_ me: String, _ a0: [Unicode.Scalar], _ a1: Int) {
        let r: [String] = CS.split(me, a0, count: a1)
    }

    static func call1078(_ me: String, _ a0: Unicode.Scalar, _ a1: Int, _ a2: StringSplitOptions) {
        let r: [String] = CS.split(me, [a0], count: a1, options: a2)
    }

    static func call1079(_ me: String, _ a0: String, _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, texts: [a0], options: a1)
    }

    static func call1080(_ me: String, _ a0: [String], _ a1: StringSplitOptions) {
        let r: [String] = CS.split(me, texts: a0, options: a1)
    }

    static func call1081(_ me: String) {
        let r: [Unicode.Scalar] = Array(me.unicodeScalars)
    }

    static func call1082(_ me: String, _ a0: Int) {
        let r: String = CS.padLeft(me, a0)
    }

    static func call1083(_ me: String, _ a0: Int, _ a1: Unicode.Scalar) {
        let r: String = CS.padLeft(me, a0, a1)
    }

    static func call1084(_ me: String, _ a0: Int) {
        let r: String = CS.padRight(me, a0)
    }

    static func call1085(_ me: String, _ a0: Int, _ a1: Unicode.Scalar) {
        let r: String = CS.padRight(me, a0, a1)
    }

    static func call1086(_ me: String) {
        let r: String = me
    }

    static func call1087(_ me: String, _ a0: String) {
        let r: Bool = me == a0
    }

    static func call1088(_ me: String, _ a0: String, _ a1: StringComparison) {
        let r: Bool = CS.compare(me, a0, a1) == 0
    }

    static func call1089(_ a0: String, _ a1: String) {
        let r: Bool = a0 == a1
    }

    static func call1090(_ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: Bool = CS.compare(a0, a1, a2) == 0
    }

    static func call1091(_ me: String, _ a0: String) {
        let r: Int = CS.compare(me, a0, .currentCulture)
    }

    static func call1092(_ a0: String, _ a1: String) {
        let r: Int = CS.compare(a0, a1, .currentCulture)
    }

    static func call1093(_ a0: String, _ a1: String, _ a2: Bool) {
        let r: Int = CS.compare(a0, a1, a2 ? .currentCultureIgnoreCase : .currentCulture)
    }

    static func call1094(_ a0: String, _ a1: String, _ a2: Bool) {
        let r: Int = CS.compare(a0, a1, a2 ? .currentCultureIgnoreCase : .currentCulture)
    }

    static func call1095(_ a0: String, _ a1: String, _ a2: StringComparison) {
        let r: Int = CS.compare(a0, a1, a2)
    }

    static func call1096(_ a0: String, _ a1: String) {
        let r: Int = CS.compare(a0, a1, .ordinal)
    }

    static func call1097(_ a0: String) {
        let r: Bool = CS.isNullOrEmpty(a0)
    }

    static func call1098(_ a0: String) {
        let r: Bool = CS.isNullOrWhiteSpace(a0)
    }

    static func call1099(_ a0: String, _ a1: [String]) {
        let r: String = a1.joined(separator: a0)
    }

    static func call1100(_ a0: String, _ a1: [Any]) {
        let r: String = CS.join(a0, a1)
    }

    static func call1101(_ a0: String, _ a1: [String]) {
        let r: String = CS.join(a0, a1)
    }

    static func call1102(_ a0: Unicode.Scalar, _ a1: [String]) {
        let r: String = a1.joined(separator: String(a0))
    }

    static func call1103(_ a0: Unicode.Scalar, _ a1: [Any]) {
        let r: String = CS.join(String(a0), a1)
    }

    static func call1104(_ a0: String, _ a1: String) {
        let r: String = CS.str(a0) + CS.str(a1)
    }

    static func call1105(_ a0: String, _ a1: String, _ a2: String) {
        let r: String = CS.str(a0) + CS.str(a1) + CS.str(a2)
    }

    static func call1106(_ a0: [String]) {
        let r: String = a0.joined()
    }

    static func call1107(_ a0: [String]) {
        let r: String = CS.join("", a0)
    }

    static func call1108(_ a0: [Any]) {
        let r: String = CS.join("", a0)
    }

    static func call1109(_ a0: String, _ a1: Any?) {
        let r: String = CS.formatText(a0, [a1])
    }

    static func call1110(_ a0: String, _ a1: Any?, _ a2: Any?) {
        let r: String = CS.formatText(a0, [a1, a2])
    }

    static func call1111(_ a0: String, _ a1: Any?, _ a2: Any?, _ a3: Any?) {
        let r: String = CS.formatText(a0, [a1, a2, a3])
    }

    static func call1112(_ a0: String, _ a1: [Any]) {
        let r: String = CS.formatText(a0, a1)
    }

    static func call1113(_ a1: String, _ a2: Any?) {
        let r: String = CS.formatText(a1, [a2])
    }

    static func call1114(_ a1: String, _ a2: [Any]) {
        let r: String = CS.formatText(a1, a2)
    }

    static func call1115(_ a0: Unicode.Scalar, _ a1: Int) {
        let r = String(repeating: String(a0), count: a1)
    }

    static func call1116(_ a0: [Unicode.Scalar]) {
        let r = CS.text(a0)
    }

    static func call1117(_ a0: [Unicode.Scalar], _ a1: Int, _ a2: Int) {
        let r = CS.text(Array(a0[a1..<a1 + a2]))
    }

    static func call1118(_ me: String) {
        let r: String = me.precomposedStringWithCanonicalMapping
    }

    static func call1119(_ me: Any?) {
        let r: String = CS.str(me)
    }

    static func call1120(_ me: Any?, _ a0: Any?) {
        let r: Bool = CS.same(me!, a0)
    }

    static func call1121(_ a0: Any?, _ a1: Any?) {
        let r: Bool = CS.same(a0, a1)
    }

    static func call1122(_ a0: Any?, _ a1: Any?) {
        let r: Bool = CS.same(a0, a1)
    }

    static func call1123(_ me: Any?) {
        let r: Int = CS.hash(me!)
    }

    static func call1124(_ me: Any?) {
        let r: Any.Type = type(of: me! as Any)
    }

    static func call1125() {
        let r = NSObject()
    }

    static func call1126(_ me: Any.Type) {
        let r: String = String(describing: me)
    }

    static func call1127(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.numericType == .decimal
    }

    static func call1128(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.numericType == .decimal
    }

    static func call1129(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isAlphabetic
    }

    static func call1130(_ a0: Unicode.Scalar) {
        let r: Bool = CS.isLetterOrDigit(a0)
    }

    static func call1131(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isWhitespace
    }

    static func call1132(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isUppercase
    }

    static func call1133(_ a0: Unicode.Scalar) {
        let r: Bool = a0.properties.isLowercase
    }

    static func call1134(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.punctuationCharacters.contains(a0)
    }

    static func call1135(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.symbols.contains(a0)
    }

    static func call1136(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet.controlCharacters.contains(a0)
    }

    static func call1137(_ a0: Unicode.Scalar) {
        let r: Bool = CharacterSet(charactersIn: "0"..."9").contains(a0)
    }

    static func call1138(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.upper(a0)
    }

    static func call1139(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.upper(a0)
    }

    static func call1140(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.lower(a0)
    }

    static func call1141(_ a0: Unicode.Scalar) {
        let r: Unicode.Scalar = CS.lower(a0)
    }

    static func call1142(_ a0: Unicode.Scalar) {
        let r: Double = a0.properties.numericValue ?? -1
    }

    static func call1143(_ me: Unicode.Scalar) {
        let r: String = String(me)
    }

    static func call1144(_ a0: Unicode.Scalar) {
        let r: String = String(a0)
    }

    static func call1145(_ me: Unicode.Scalar, _ a0: Unicode.Scalar) {
        let r: Bool = me == a0
    }

    static func call1146(_ me: Unicode.Scalar, _ a0: Unicode.Scalar) {
        let r: Int = Int(me.value) - Int(a0.value)
    }

    static func call1147() {
        let r: Unicode.Scalar = ("\0" as Unicode.Scalar)
    }

    static func call1148(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1149(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1150(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1151(_ a0: String) throws {
        let r: Int16 = try Int16(CS.parseInt(a0))
    }

    static func call1152(_ a0: String) throws {
        let r: UInt8 = try UInt8(CS.parseInt(a0))
    }

    static func call1153(_ a0: String) throws {
        let r: UInt32 = try UInt32(CS.parseInt(a0))
    }

    static func call1154(_ a0: String) throws {
        let r: UInt64 = try UInt64(CS.parseInt(a0))
    }

    static func call1155(_ a0: String) throws {
        let r: Int8 = try Int8(CS.parseInt(a0))
    }

    static func call1156(_ a0: String) throws {
        let r: UInt16 = try UInt16(CS.parseInt(a0))
    }

    static func call1157(_ a0: String, _ a1: NumberStyles) throws {
        let r: Int = try CS.parseInt(a0, radix: a1.contains(.allowHexSpecifier) ? 16 : 10)
    }

    static func call1158(_ a0: String, _ a1: NumberStyles) throws {
        let r: Int = try CS.parseInt(a0, radix: a1.contains(.allowHexSpecifier) ? 16 : 10)
    }

    static func call1159(_ a0: String) {
        var a1: Int = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1160(_ a0: String) {
        var a1: Int = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1161(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1162(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1163(_ a0: String) throws {
        let r: Float = try Float(CS.parseDouble(a0))
    }

    static func call1164(_ a0: String) throws {
        let r: Float = try Float(CS.parseDouble(a0))
    }

    static func call1165(_ a0: String) {
        var a1: Double = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1166(_ a0: String) {
        var a3: Double = 0
        let r: Bool = CS.tryParse(a0, &a3)
    }

    static func call1167(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1168(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1169(_ a0: String) {
        var a1: Decimal = 0
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1170(_ a0: String) throws {
        let r: Bool = try CS.parseBool(a0)
    }

    static func call1171(_ a0: String) {
        var a1: Bool = false
        let r: Bool = CS.tryParse(a0, &a1)
    }

    static func call1172(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1173(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1174(_ me: Int16, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1175(_ me: UInt8, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1176(_ me: UInt32, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1177(_ me: UInt64, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1178(_ me: Double, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1179(_ me: Float, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1180(_ me: Decimal, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1181(_ me: Int, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1182(_ me: Double, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1183(_ me: Decimal, _ a0: String) {
        let r: String = CS.format(me, a0)
    }

    static func call1184(_ me: Int) {
        let r: String = CS.str(me)
    }

    static func call1185(_ me: Double) {
        let r: String = CS.str(me)
    }

    static func call1186(_ me: Decimal) {
        let r: String = CS.str(me)
    }

    static func call1187(_ me: Int, _ a0: Int) {
        let r: Int = CS.order(me, a0)
    }

    static func call1188(_ me: Int, _ a0: Int) {
        let r: Int = CS.order(me, a0)
    }

    static func call1189(_ me: Double, _ a0: Double) {
        let r: Int = CS.order(me, a0)
    }

    static func call1190(_ me: Decimal, _ a0: Decimal) {
        let r: Int = CS.order(me, a0)
    }

    static func call1191(_ me: Float, _ a0: Float) {
        let r: Int = CS.order(me, a0)
    }

    static func call1192(_ me: Int, _ a0: Int) {
        let r: Bool = me == a0
    }

    static func call1193(_ me: Int, _ a0: Int) {
        let r: Bool = me == a0
    }

    static func call1194(_ me: Double, _ a0: Double) {
        let r: Bool = me == a0
    }

    static func call1195(_ me: Decimal, _ a0: Decimal) {
        let r: Bool = me == a0
    }

    static func call1196(_ me: Bool, _ a0: Bool) {
        let r: Bool = me == a0
    }

    static func call1197() {
        let r: Int = Int(Int32.max)
    }

    static func call1198() {
        let r: Int = Int(Int32.min)
    }

    static func call1199() {
        let r: Int = Int.max
    }

    static func call1200() {
        let r: Int = Int.min
    }

    static func call1201() {
        let r: UInt8 = UInt8.max
    }

    static func call1202() {
        let r: UInt32 = UInt32.max
    }

    static func call1203() {
        let r: UInt64 = UInt64.max
    }

    static func call1204() {
        let r: Int16 = Int16.max
    }

    static func call1205() {
        let r: Int16 = Int16.min
    }

    static func call1206() {
        let r: Double = Double.greatestFiniteMagnitude
    }

    static func call1207() {
        let r: Double = -Double.greatestFiniteMagnitude
    }

    static func call1208() {
        let r: Double = Double.leastNonzeroMagnitude
    }

    static func call1209() {
        let r: Double = Double.nan
    }

    static func call1210() {
        let r: Double = Double.infinity
    }

    static func call1211() {
        let r: Double = -Double.infinity
    }

    static func call1212(_ a0: Double) {
        let r: Bool = a0.isNaN
    }

    static func call1213(_ a0: Float) {
        let r: Bool = a0.isNaN
    }

    static func call1214(_ a0: Double) {
        let r: Bool = a0.isInfinite
    }

    static func call1215(_ a0: Double) {
        let r: Bool = a0.isFinite
    }

    static func call1216() {
        let r: Float = Float.greatestFiniteMagnitude
    }

    static func call1217() {
        let r: Float = -Float.greatestFiniteMagnitude
    }

    static func call1218() {
        let r: Decimal = (0 as Decimal)
    }

    static func call1219() {
        let r: Decimal = (1 as Decimal)
    }

    static func call1220(_ a0: Decimal) {
        let r: Decimal = CS.round(a0, 0)
    }

    static func call1221(_ a0: Decimal, _ a1: Int) {
        let r: Decimal = CS.round(a0, a1)
    }

    static func call1222(_ a0: Decimal) {
        let r: Decimal = CS.truncate(a0)
    }

    static func call1223(_ a0: Decimal) {
        let r: Decimal = CS.floor(a0)
    }

    static func call1224(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1225(_ a0: String) throws {
        let r: Int = try CS.parseInt(a0)
    }

    static func call1226(_ a0: Double) {
        let r: Int = Int(a0.rounded(.toNearestOrEven))
    }

    static func call1227(_ a0: Unicode.Scalar) {
        let r: Int = Int(a0.value)
    }

    static func call1228(_ a0: Bool) {
        let r: Int = a0 ? 1 : 0
    }

    static func call1229(_ a0: Decimal) {
        let r: Int = CS.int(CS.round(a0, 0))
    }

    static func call1230(_ a0: Int) {
        let r: Int = a0
    }

    static func call1231(_ a0: Int) {
        let r: Int = a0
    }

    static func call1232(_ a0: String, _ a1: Int) throws {
        let r: Int = try CS.parseInt(a0, radix: a1)
    }

    static func call1233(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1234(_ a0: String) throws {
        let r: Double = try CS.parseDouble(a0)
    }

    static func call1235(_ a0: Any?) throws {
        let r: Double = try CS.parseDouble(CS.str(a0))
    }

    static func call1236(_ a0: Any?) throws {
        let r: Int = try CS.parseInt(CS.str(a0))
    }

    static func call1237(_ a0: Any?) throws {
        let r: Int = try CS.parseInt(CS.str(a0))
    }

    static func call1238(_ a0: Int) {
        let r: Double = Double(a0)
    }

    static func call1239(_ a0: Decimal) {
        let r: Double = CS.double(a0)
    }

    static func call1240(_ a0: String) throws {
        let r: Decimal = try CS.parseDecimal(a0)
    }

    static func call1241(_ a0: Int) {
        let r: Decimal = Decimal(a0)
    }

    static func call1242(_ a0: Double) {
        let r: Decimal = Decimal(a0)
    }

    static func call1243(_ a0: String) throws {
        let r: Bool = try CS.parseBool(a0)
    }

    static func call1244(_ a0: Int) {
        let r: Bool = a0 != 0
    }

    static func call1245(_ a0: Int) {
        let r: Unicode.Scalar = CS.char(a0)
    }

    static func call1246(_ a0: String, _ a1: Int) throws {
        let r: UInt8 = try UInt8(CS.parseInt(a0, radix: a1))
    }

    static func call1247(_ a0: Int, _ a1: Int) {
        let r: String = String(a0, radix: a1)
    }

    static func call1248(_ a0: Any?) {
        let r: String = CS.str(a0)
    }

    static func call1249(_ a0: Int) {
        let r: String = CS.str(a0)
    }

    static func call1250(_ a0: Double) {
        let r: String = CS.str(a0)
    }

    static func call1251(_ a0: Any?) {
        let r: String = CS.str(a0)
    }

    static func call1252(_ a0: Int) {
        let r: String = CS.str(a0)
    }

    static func call1253(_ a0: Double) {
        let r: String = CS.str(a0)
    }

    static func call1254(_ a0: Bool) {
        let r: String = CS.str(a0)
    }

    static func call1255(_ a0: [UInt8]) {
        let r: String = Data(a0).base64EncodedString()
    }

    static func call1256(_ a0: String) throws {
        let r: [UInt8] = try CS.fromBase64(a0)
    }

    static func call1257(_ a0: [UInt8]) {
        let r: String = CS.hex(a0)
    }

    static func call1258(_ a0: String) throws {
        let r: [UInt8] = try CS.fromHex(a0)
    }

    static func call1259(_ a0: [UInt8]) {
        let r: String = CS.hex(a0, "-")
    }

    static func call1260() {
        let r = StringBuilder()
    }

    static func call1261() {
        let r = StringBuilder()
    }

    static func call1262(_ a0: String) {
        let r = StringBuilder(a0)
    }

    static func call1263(_ me: StringBuilder, _ a0: String) {
        let r: StringBuilder = me.append(a0)
    }

    static func call1264(_ me: StringBuilder, _ a0: Unicode.Scalar, _ a1: Int) {
        let r: StringBuilder = me.append(String(repeating: String(a0), count: a1))
    }

    static func call1265(_ me: StringBuilder, _ a0: String, _ a1: Int, _ a2: Int) {
        let r: StringBuilder = me.append(CS.substring(a0, a1, a2))
    }

    static func call1266(_ me: StringBuilder) {
        let r: StringBuilder = me.append("\n")
    }

    static func call1267(_ me: StringBuilder, _ a0: String) {
        let r: StringBuilder = me.append(a0 + "\n")
    }

    static func call1268(_ me: StringBuilder, _ a0: String, _ a1: Any?) {
        let r: StringBuilder = me.append(CS.formatText(a0, [a1]))
    }

    static func call1269(_ me: StringBuilder, _ a0: String, _ a1: Any?, _ a2: Any?) {
        let r: StringBuilder = me.append(CS.formatText(a0, [a1, a2]))
    }

    static func call1270(_ me: StringBuilder, _ a0: String, _ a1: [Any]) {
        let r: StringBuilder = me.append(CS.formatText(a0, a1))
    }

    static func call1271(_ me: StringBuilder, _ a0: Int, _ a1: String) {
        let r: StringBuilder = me.insert(a0, a1)
    }

    static func call1272(_ me: StringBuilder, _ a0: Int, _ a1: Int) {
        let r: StringBuilder = me.remove(a0, a1)
    }

    static func call1273(_ me: StringBuilder, _ a0: String, _ a1: String) {
        let r: StringBuilder = me.replace(a0, a1)
    }

    static func call1274(_ me: StringBuilder, _ a0: Unicode.Scalar, _ a1: Unicode.Scalar) {
        let r: StringBuilder = me.replace(String(a0), String(a1))
    }

    static func call1275(_ me: StringBuilder) {
        let r: StringBuilder = me.clear()
    }

    static func call1276(_ me: StringBuilder) {
        let r: String = me.text
    }

    static func call1277(_ me: StringBuilder, _ a0: Int, _ a1: Int) {
        let r: String = CS.substring(me.text, a0, a1)
    }

    static func call1278(_ me: StringBuilder) {
        let r: Int = me.length
    }

    static func call1279(_ me: StringBuilder, _ v: Int) {
        me.length = v
    }

    static func call1280(_ me: StringBuilder, _ a0: Int) {
        let r: Unicode.Scalar = CS.at(me.text, a0)
    }

    static func call1281() {
        let r: String.Encoding = String.Encoding.utf8
    }

    static func call1282() {
        let r: String.Encoding = String.Encoding.utf8
    }

    static func call1283() {
        let r: String.Encoding = String.Encoding.ascii
    }

    static func call1284() {
        let r: String.Encoding = String.Encoding.utf16LittleEndian
    }

    static func call1285() {
        let r: String.Encoding = String.Encoding.isoLatin1
    }

    static func call1286(_ me: String.Encoding, _ a0: String) {
        let r = [UInt8](a0.data(using: me, allowLossyConversion: true) ?? Data())
    }

    static func call1287(_ me: String.Encoding, _ a0: [UInt8]) {
        let r: String = CS.decode(a0, me)
    }

    static func call1288(_ me: String.Encoding, _ a0: [UInt8], _ a1: Int, _ a2: Int) {
        let r: String = CS.decode(Array(a0[a1..<a1 + a2]), me)
    }

    static func call1289(_ me: String.Encoding, _ a0: String) {
        let r: Int = a0.lengthOfBytes(using: me)
    }

    static func call1290() {
        let r = String.Encoding.utf8
    }

    static func call1291() {
        let r = String.Encoding.utf8
    }

    static func call1292(_ a: String.Encoding) {
    }

    static func call1293() {
        print()
    }

    static func call1294(_ a0: Bool) {
        print(CS.str(a0))
    }

    static func call1295(_ a0: [Unicode.Scalar]) {
        print(CS.text(a0))
    }

    static func call1296(_ a0: String, _ a1: Any?) {
        print(CS.formatText(a0, [a1]))
    }

    static func call1297(_ a0: String, _ a1: Any?, _ a2: Any?) {
        print(CS.formatText(a0, [a1, a2]))
    }

    static func call1298(_ a0: String, _ a1: Any?, _ a2: Any?, _ a3: Any?) {
        print(CS.formatText(a0, [a1, a2, a3]))
    }

    static func call1299(_ a0: String, _ a1: [Any]) {
        print(CS.formatText(a0, a1))
    }

    static func call1300(_ a0: Bool) {
        print(CS.str(a0), terminator: "")
    }

    static func call1301(_ a0: String, _ a1: Any?) {
        print(CS.formatText(a0, [a1]), terminator: "")
    }

    static func call1302(_ a0: String, _ a1: Any?, _ a2: Any?) {
        print(CS.formatText(a0, [a1, a2]), terminator: "")
    }

    static func call1303(_ a0: String, _ a1: [Any]) {
        print(CS.formatText(a0, a1), terminator: "")
    }

    static func call1304() {
        let r: String? = CS.inputLine()
    }

    static func call1305() {
        let r: ConsoleKeyInfo = CS.inputKey()
    }

    static func call1306(_ me: ConsoleKeyInfo) {
        let r: Unicode.Scalar = me.keyChar
    }

    static func call1307() {
        print("\u{1B}[2J", terminator: "")
    }

    static func call1308() {
        CS.unused(nil)
    }

    static func call1309(_ a0: String) {
        print(a0)
    }

    static func call1310(_ a0: Any?) {
        print(CS.str(a0))
    }

    static func call1311(_ a0: String) {
        print(a0)
    }

    static func call1312(_ a0: Bool) {
        CS.check(a0, nil)
    }

    static func call1313(_ a0: Bool, _ a1: String) {
        CS.check(a0, a1)
    }

    static func call1314(_ a: Int) {
    }

    static func call1315(_ a: Int) {
    }

    static func call1316(_ a: Int16) {
    }

    static func call1317(_ a: UInt8) {
    }

    static func call1318(_ a: Int8) {
    }

    static func call1319(_ a: UInt16) {
    }

    static func call1320(_ a: UInt32) {
    }

    static func call1321(_ a: UInt64) {
    }

    static func call1322(_ a: Double) {
    }

    static func call1323(_ a: Float) {
    }

    static func call1324(_ a: Decimal) {
    }

    static func call1325(_ a: Bool) {
    }

    static func call1326(_ a: Unicode.Scalar) {
    }

    static func call1327(_ a: String) {
    }

    static func call1328(_ a: Any?) {
    }

    static func call1329(_ a: Date) {
    }

    static func call1330(_ a: Date) {
    }

    static func call1331(_ a: TimeSpan) {
    }

    static func call1332(_ a: DayOfWeek) {
    }

    static func call1333(_ a: UUID) {
    }

    static func call1334(_ a: URL) {
    }

    static func call1335(_ a: CSRandom) {
    }

    static func call1336(_ a: Any.Type) {
    }

    static func call1337(_ a: Exception) {
    }

    static func call1338(_ a: EventArgs) {
    }

    static func call1339(_ a: @escaping EventHandler) {
    }

    static func call1340(_ a: IDisposable) {
    }

    static func call1341(_ a: StringComparison) {
    }

    static func call1342(_ a: StringSplitOptions) {
    }

    static func call1343(_ a: MidpointRounding) {
    }

    static func call1344(_ a: SpecialFolder) {
    }

    static func call1345(_ a: ConsoleKeyInfo) {
    }

    static func call1346(_ a: ConsoleColor) {
    }

    static func call1347(_ a: Locale) {
    }

    static func call1348(_ a: Locale) {
    }

    static func call1349(_ a: Locale) {
    }

    static func call1350(_ a: Locale) {
    }

    static func call1351(_ a: NumberStyles) {
    }

    static func call1352(_ a: StringBuilder) {
    }

    static func call1353(_ a: String.Encoding) {
    }

    static func call1354(_ a: [String]) {
    }

    static func call1355(_ a: [String]) {
    }

    static func call1356(_ a: [String]) {
    }

    static func call1357(_ a: [String]) {
    }

    static func call1358(_ a: [String]) {
    }

    static func call1359(_ a: [String]) {
    }

    static func call1360(_ a: [String]) {
    }

    static func call1361(_ a: [Int: String]) {
    }

    static func call1362(_ a: [Int: String]) {
    }

    static func call1363(_ a: [Int: String]) {
    }

    static func call1364(_ a: Set<String>) {
    }

    static func call1365(_ a: Set<String>) {
    }

    static func call1366(_ a: (key: Int, value: String)) {
    }

    static func call1367(_ a: [String]) {
    }

    static func call1368(_ a: [String]) {
    }

    static func call1369(_ a: [String]) {
    }

    static func call1370(_ a: [String]) {
    }

    static func call1371(_ a: [String]) {
    }

    static func call1372(_ a: CSOrdered<String>) {
    }

    static func call1373(_ a: CSGroup<Int, String>) {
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

    static func order<T: Comparable>(_ a: T, _ b: T) -> Int { return a < b ? -1 : a == b ? 0 : 1 }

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

    static func readText(_ path: String, _ encoding: String.Encoding = .utf8) throws -> String {
        let text = CS.decode(try CS.readBytes(path), encoding)
        return text.unicodeScalars.first == "\u{FEFF}" ? String(text.unicodeScalars.dropFirst()) : text
    }

    static func later<T>(_ work: @escaping () throws -> T) async throws -> T { return try await Task.detached { try work() }.value }

    static func readLines(_ path: String) throws -> [String] { return CS.lines(try CS.readText(path)) }

    static func readBytes(_ path: String) throws -> [UInt8] {
        do { return [UInt8](try Data(contentsOf: URL(fileURLWithPath: path))) } catch { throw CS.fileError(path, error) }
    }

    static func writeText(_ path: String, _ text: String, _ encoding: String.Encoding = .utf8) throws {
        try CS.writeBytes(path, [UInt8](text.data(using: encoding, allowLossyConversion: true) ?? Data()))
    }

    static func writeLines(_ path: String, _ lines: [String]) throws { try CS.writeText(path, lines.map { $0 + "\n" }.joined()) }

    static func writeBytes(_ path: String, _ bytes: [UInt8]) throws {
        do { try Data(bytes).write(to: URL(fileURLWithPath: path)) } catch { throw CS.fileError(path, error) }
    }

    static func appendText(_ path: String, _ text: String) throws {
        try CS.writeText(path, (CS.fileExists(path) ? try CS.readText(path) : "") + text)
    }

    static func fileExists(_ path: String?) -> Bool {
        var folder: ObjCBool = false
        guard let p = path else { return false }
        return FileManager.default.fileExists(atPath: p, isDirectory: &folder) && !folder.boolValue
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

    static func fileExtension(_ path: String) -> String { let e = (path as NSString).pathExtension; return e == "" ? "" : "." + e }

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

    static func unused(_ value: Any?) { }

    static func lines(_ text: String) -> [String] {
        var all = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
        if all.last == "" { all.removeLast() }
        return all
    }

    static func urlEncode(_ text: String) -> String {
        return text.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")) ?? text
    }

    static func urlDecode(_ text: String) -> String { return text.removingPercentEncoding ?? text }

    static func htmlEncode(_ text: String) -> String {
        return [("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;")].reduce(text) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }

    static func url(_ text: String) throws -> URL {
        guard let u = URL(string: text), u.scheme != nil else { throw FormatException("Invalid URI: The format of the URI could not be determined.") }
        return u
    }

    static func query(_ u: URL) -> String { return u.query.map { "?" + $0 } ?? "" }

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

    static func select<T, R>(_ list: [T], _ f: (T) throws -> R) rethrows -> [R] { return try list.map(f) }
    static func select<T, R>(_ list: [T], _ f: (T, Int) throws -> R) rethrows -> [R] { return try list.enumerated().map { try f($0.element, $0.offset) } }

    static func orderBy<T, K: Comparable>(_ list: [T], _ key: (T) throws -> K, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, key, descending)
    }
    static func orderBy<T>(_ list: [T], _ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> {
        return try CSOrdered(list.map { ($0, [Int]()) }, { try key($0) ? 1 : 0 }, descending)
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

    static func compare(_ a: String?, _ b: String?, _ how: StringComparison) -> Int {
        guard let x = a else { return b == nil ? 0 : -1 }
        guard let y = b else { return 1 }
        if how == .ordinal || how == .ordinalIgnoreCase {
            let (p, q) = how == .ordinal ? (x, y) : (x.uppercased(), y.uppercased())
            return p == q ? 0 : p.unicodeScalars.lexicographicallyPrecedes(q.unicodeScalars) ? -1 : 1
        }
        return x.compare(y, options: CS.ignoresCase(how) ? .caseInsensitive : [], range: nil, locale: Locale(identifier: "en_US")).rawValue
    }

    static func isNullOrEmpty(_ s: String?) -> Bool { return s?.isEmpty ?? true }

    static func isNullOrWhiteSpace(_ s: String?) -> Bool { return s?.unicodeScalars.allSatisfy { $0.properties.isWhitespace } ?? true }

    static func join<S: Sequence>(_ separator: String, _ items: S) -> String { return items.map { CS.str($0) }.joined(separator: separator) }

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

    static func int(_ d: Decimal) -> Int { return NSDecimalNumber(decimal: CS.truncate(d)).intValue }

    static func double(_ d: Decimal) -> Double { return NSDecimalNumber(decimal: d).doubleValue }

    static func char(_ code: Int) -> Unicode.Scalar { return Unicode.Scalar(UInt32(truncatingIfNeeded: code)) ?? "\u{FFFD}" }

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

    static func toDouble(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")
        guard let first = t.unicodeScalars.first(where: { $0 != "-" && $0 != "+" }), first == "." || first.properties.numericType == .decimal, !t.lowercased().contains("x") else { return t == "NaN" ? Double.nan : nil }
        return Double(t)
    }

    static func rounded(_ d: Decimal, _ digits: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var (from, to) = (d, Decimal())
        NSDecimalRound(&to, &from, digits, mode)
        return to
    }

    static func fileError(_ path: String, _ error: Error) -> Exception {
        let folder = (path as NSString).deletingLastPathComponent
        if folder != "" && !CS.folderExists(folder) { return DirectoryNotFoundException("Could not find a part of the path '" + path + "'.") }
        if !FileManager.default.fileExists(atPath: path) { return FileNotFoundException("Could not find file '" + path + "'.") }
        return IOException(error.localizedDescription)
    }

    /// Every Swift error as an Exception, for "catch (Exception ex)".
    static func exception(_ error: Error) -> Exception {
        if let e = error as? Exception { return e }
        if error is CancellationError { return OperationCanceledException() }
        return Exception(error.localizedDescription)
    }

    /// The order C# uses: text by the rules of the language, other things by size.
    static func less<K: Comparable>(_ a: K, _ b: K) -> Bool {
        if let x = a as? String, let y = b as? String { return CS.compare(x, y, .currentCulture) < 0 }
        return a < b
    }

    static func ignoresCase(_ c: StringComparison) -> Bool { return c == .ordinalIgnoreCase || c == .currentCultureIgnoreCase || c == .invariantCultureIgnoreCase }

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

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}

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

class JsonException: Exception, @unchecked Sendable { }

class StreamReader {
    private var rest: Substring
    init(_ path: String) throws { rest = Substring(try CS.readText(path)) }
    var endOfStream: Bool { return rest.isEmpty }
    func readLine() -> String? {
        if rest.isEmpty { return nil }
        guard let end = rest.firstIndex(where: { $0 == "\n" || $0 == "\r\n" || $0 == "\r" }) else { defer { rest = "" }; return String(rest) }
        defer { rest = rest[rest.index(after: end)...] }
        return String(rest[..<end])
    }
    func readToEnd() -> String { defer { rest = "" }; return String(rest) }
    func close() { rest = "" }
}

class StreamWriter {
    private var file: FileHandle?
    init(_ path: String, _ append: Bool = false) throws {
        if !append || !CS.fileExists(path) { try CS.writeText(path, "") }
        file = FileHandle(forWritingAtPath: path)
        file?.seekToEndOfFile()
    }
    func write(_ text: String) { file?.write(Data(text.utf8)) }
    func flush() { file?.synchronizeFile() }
    func close() { file?.closeFile(); file = nil }
    deinit { close() }
}

// ---- HTTP ----

enum SpecialFolder { case desktop, desktopDirectory, myDocuments, personal, applicationData, localApplicationData, commonApplicationData, myPictures, myMusic, myVideos, userProfile }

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

class CSButton: CSControl { }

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
    var value = 0 { didSet { if value != oldValue { redraw(); fire(changed) } } }
    func performStep() { value = Swift.min(maximum, value + step) }
}

class CSDatePicker: CSControl {
    var value = Date() { didSet { if value != oldValue { redraw(); fire(changed) } } }
}

class CSPanel: CSControl { }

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

enum DialogResult { case none, ok, cancel, abort, retry, ignore, yes, no, tryAgain, `continue` }

enum MessageBoxButtons { case ok, okCancel, abortRetryIgnore, yesNoCancel, yesNo, retryCancel, cancelTryContinue }

enum MessageBoxIcon { case none, hand, stop, error, question, exclamation, warning, asterisk, information }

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

struct CSPoint: Hashable {
    var x: Int, y: Int
    init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}

struct CSSize: Hashable {
    var width: Int, height: Int
    init(_ width: Int, _ height: Int) { self.width = width; self.height = height }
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

typealias EventHandler = (Any?, EventArgs) throws -> Void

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

class JsonSerializerOptions {
    var writeIndented = false
    var propertyNameCaseInsensitive = false
    var camelCase = false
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
    func thenBy(_ key: (T) throws -> Bool, descending: Bool = false) rethrows -> CSOrdered<T> { return try CSOrdered(Array(zip(items, ranks)), { try key($0) ? 1 : 0 }, descending) }
}

struct CSGroup<K, T> {
    let key: K
    var items: [T]
}

class CSRegex: CustomStringConvertible {
    private let regex: NSRegularExpression
    private let pattern: String
    init(_ pattern: String, _ options: RegexOptions = []) throws {
        self.pattern = pattern
        var o: NSRegularExpression.Options = []
        if options.contains(.ignoreCase) { o.insert(.caseInsensitive) }
        if options.contains(.multiline) { o.insert(.anchorsMatchLines) }
        if options.contains(.singleline) { o.insert(.dotMatchesLineSeparators) }
        if options.contains(.ignorePatternWhitespace) { o.insert(.allowCommentsAndWhitespace) }
        do { regex = try NSRegularExpression(pattern: pattern, options: o) } catch { throw ArgumentException("Invalid pattern '" + pattern + "'.") }
    }
    var description: String { return pattern }
    private func all(_ text: String) -> [NSTextCheckingResult] { return regex.matches(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) }
    func isMatch(_ text: String) -> Bool { return regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) != nil }
    func matches(_ text: String) -> [CSMatch] { return all(text).map { CSMatch($0, text, regex.numberOfCaptureGroups) } }
    func match(_ text: String) -> CSMatch {
        return CSMatch(regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)), text, regex.numberOfCaptureGroups)
    }
    func replace(_ text: String, _ change: (CSMatch) throws -> String) rethrows -> String {
        let ns = text as NSString
        var (out, at) = ("", 0)
        for r in all(text) {
            out += ns.substring(with: NSRange(location: at, length: r.range.location - at))
            out += try change(CSMatch(r, text, regex.numberOfCaptureGroups))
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
    func split(_ text: String) -> [String] {
        let ns = text as NSString
        var (parts, at) = ([String](), 0)
        for m in matches(text) {
            parts.append(ns.substring(with: NSRange(location: at, length: m.start - at)))
            for g in 1..<Swift.max(1, m.groups.count) where m.groups[g].success { parts.append(m.groups[g].value) }
            at = m.start + (m.value as NSString).length
        }
        return parts + [ns.substring(from: at)]
    }
}

class CSMatch: CSCapture {
    let groups: CSGroups
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int) {
        groups = CSGroups(result, text, count)
        super.init(result?.range ?? NSRange(location: NSNotFound, length: 0), text)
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
    init(_ result: NSTextCheckingResult?, _ text: String, _ count: Int) { (self.result, self.text, self.count) = (result, text, result == nil ? 1 : count + 1) }
    private let none = NSRange(location: NSNotFound, length: 0)
    subscript(_ i: Int) -> CSCapture { return CSCapture(i >= 0 && i < count ? result?.range(at: i) ?? none : none, text) }
    subscript(_ name: String) -> CSCapture { return CSCapture(result?.range(withName: name) ?? none, text) }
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

enum StringComparison { case currentCulture, currentCultureIgnoreCase, invariantCulture, invariantCultureIgnoreCase, ordinal, ordinalIgnoreCase }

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

struct ConsoleKeyInfo {
    let keyChar: Unicode.Scalar
}

protocol IDisposable: AnyObject { func dispose() throws }

enum ConsoleColor { case black, darkBlue, darkGreen, darkCyan, darkRed, darkMagenta, darkYellow, gray, darkGray, blue, green, cyan, red, magenta, yellow, white }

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

protocol CSEnum: CaseIterable, CustomStringConvertible, Codable, Hashable, RawRepresentable where RawValue == Int { }

struct CSMessage {
    let text: String, title: String
}

struct CSJsonKey: CodingKey {
    let stringValue: String
    let intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue; intValue = nil }
    init?(intValue: Int) { stringValue = String(intValue); self.intValue = intValue }
    init(_ name: String, upper: Bool) { stringValue = (upper ? name.prefix(1).uppercased() : name.prefix(1).lowercased()) + name.dropFirst(); intValue = nil }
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
            .toolbar { ToolbarItem(placement: .cancellationAction) { if canClose { Button("Close") { CSScreen.close(form) } } } }
        }
        .onAppear { form.appear() }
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
