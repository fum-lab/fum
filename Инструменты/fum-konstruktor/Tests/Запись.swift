import Foundation
import Testing
@testable import FUMConstructor

@Test func статическийПуть() throws {
    let проверка = Process()
    проверка.executableURL = URL(fileURLWithPath: "/usr/bin/jq")
    проверка.arguments = ["-en", "-L", "fuma", #"""
        include "вызовы";
         def kind: infer_kind({};true);
         ["массив",1,["массив",["ложь"],"текст"]] as $x |
         (["путь",$x,0]|kind=="целое") and
         (["путь",$x,1,1]|kind=="строка") and
         (["путь",$x,1,0]|kind=="логическое") and
         (["путь",$x,1]|kind==["массив",["логическое","строка"]]) and
         all((["путь",$x],["путь",$x,-1],["путь",$x,2],["путь",$x,0,0],
         ["путь",$x,1,2],["путь",$x,0.5],["путь",$x,"1"],["путь",$x,["сложить",0,1]],
         ["путь",$x,1,0,0],["путь",["массив"],0]); try (kind|false) catch true)
        """#]
    проверка.standardOutput = FileHandle.nullDevice
    try проверка.run()
    проверка.waitUntilExit()
    #expect(проверка.terminationStatus == 0)
}

@Test func однократноеДействие() throws {
    let журнал = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: журнал) }
    let вход = [Data([1]), Data([2])]
    var число = 0
    try однократно(журнал, вход) { число += 1 }
    try однократно(журнал, вход) { число += 1 }
    #expect(throws: Error.self) { try однократно(журнал, вход.reversed()) { число += 1 } }
    let данные = try Data(contentsOf: журнал)
    try данные.prefix(through: #require(данные.firstIndex(of: 10))).write(to: журнал)
    #expect(throws: Error.self) { try однократно(журнал, вход) { число += 1 } }
    #expect(число == 1)
}

@Test func записьКопии() throws {
    let fm = FileManager.default
    let корень = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString).resolvingSymlinksInPath()
    defer { try? fm.removeItem(at: корень) }
    let путь = "fuma/packages/пример/граф.fuma"
    let файл = корень.appendingPathComponent(путь)
    try fm.createDirectory(at: файл.deletingLastPathComponent(), withIntermediateDirectories: true)
    let снимок = Data("исходный".utf8)
    let итог = Data("новый".utf8)
    try снимок.write(to: файл)
    #expect(throws: Error.self) { try записать(корень, путь, итог, снимок) }
    #expect(throws: Error.self) { try записать(корень, путь, снимок, снимок) }
    let ссылка = файл.deletingLastPathComponent().appendingPathComponent("ссылка.fuma")
    try fm.createSymbolicLink(at: ссылка, withDestinationURL: файл)
    #expect(throws: Error.self) { try записать(корень, "fuma/packages/пример/ссылка.fuma", снимок, итог) }
    #expect(throws: Error.self) { try записать(корень, "fuma/packages/пример/../пример/граф.fuma", снимок, итог) }
    #expect(try Data(contentsOf: файл) == снимок)
    try записать(корень, путь, снимок, итог)
    #expect(try Data(contentsOf: файл) == итог)
}
