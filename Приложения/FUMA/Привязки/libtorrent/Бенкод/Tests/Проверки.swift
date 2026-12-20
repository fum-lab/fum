import Foundation
import Testing
import FUMTorrentMetadata

@Test func точныеБайтыInfo() throws {
    let блок = Data("d1:xi-9223372036854775808e1:y1:".utf8) + Data([255, 101])
    let файл = Data("d4:info".utf8) + блок + Data("e".utf8)
    let срез = (Data([0]) + файл).dropFirst()
    #expect(try МетаданныеТоррента.информация(срез, максимумБайт: файл.count) == блок)
    #expect(throws: ОшибкаПроверкиМетаданных.self) {
        try МетаданныеТоррента.информация(файл, максимумБайт: файл.count - 1)
    }
}

@Test func некорректныйБенкод() {
    for вход in ["", "de", "d4:info0:e", "d4:infodee!", "d4:infode4:infodee",
                 "d4:infode1:adee", "d04:infodee", "d4:infod1:xi-0eee", "d4:infod1:xi03eee",
                 "d4:infod1:xi9223372036854775808eee", "d4:infod1:x18446744073709551616:eee",
                 "d4:infod1:xi", "d4:infod1:x2:ze"] {
        #expect(throws: ОшибкаПроверкиМетаданных.self) {
            try МетаданныеТоррента.информация(Data(вход.utf8), максимумБайт: 4096)
        }
    }
}

@Test func бюджетыБенкода() throws {
    func проверить(_ значение: String) throws {
        let вход = "d4:infod1:x" + значение + "ee"
        _ = try МетаданныеТоррента.информация(Data(вход.utf8), максимумБайт: 4096)
    }
    try проверить("l" + String(repeating: "0:", count: 251) + "e")
    #expect(throws: ОшибкаПроверкиМетаданных.self) { try проверить("l" + String(repeating: "0:", count: 252) + "e") }
    try проверить("llllll0:eeeeee")
    #expect(throws: ОшибкаПроверкиМетаданных.self) { try проверить("lllllll0:eeeeeee") }
    try проверить("d1024:" + String(repeating: "x", count: 1024) + "0:e")
    #expect(throws: ОшибкаПроверкиМетаданных.self) { try проверить("d1025:" + String(repeating: "x", count: 1025) + "0:e") }
}
