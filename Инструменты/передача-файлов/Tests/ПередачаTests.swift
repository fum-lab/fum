import Foundation
import Testing
@testable import ПередачаФайлов

@Test func именаДляПередачи() throws {
    let имена = ["Ёж 1.mov", "-a;$(touch z)", "a:b"]
    try Передача.проверить(имена)
    for плохие in [[], ["a","a"], ["."], [".."], [".partial"], ["a/b"], ["x\ny"], ["\u{0}"]] {
        #expect(throws: (any Error).self) { try Передача.проверить(плохие) }
    }
    #expect(!Передача.сверка(имена[1]).contains("touch z"))
}

@Test func неПерезаписыватьИПродолжать() {
    let argv = Передача.аргументы(["/каталог/большой файл"])
    #expect(argv.contains("--ignore-existing"))
    #expect(argv.contains("--partial-dir=.partial"))
    #expect(Array(argv.suffix(3)) == ["--", "/каталог/большой файл", "receiver:From-Mac/"])
}
