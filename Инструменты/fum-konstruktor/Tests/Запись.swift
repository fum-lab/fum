import Foundation
import Testing
@testable import FUMConstructor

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
