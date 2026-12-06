import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif
@testable import FUMStructuringOperatorMemory

@Suite
struct ПроверкиSFNTКарта {
    let слова: [UInt16] = [4, 36, 0, 4, 4, 1, 0, 66, 65535, 0, 65, 65535, 2, 1, 4, 0, 8, 0]

    func карта(_ слова: [UInt16]) throws -> КартаSFNT {
        let байты = слова.flatMap { [UInt8($0 >> 8), UInt8($0 & 255)] }
        return try КартаSFNT(байты, формат4: 0..<байты.count, числоГлифов: 12)
    }
    @Test
    func test_КосвенноеСмещениеИНулевойГлиф() throws {
        let таблица = try карта(слова)
        #expect(таблица.глиф("A") == 10)
        #expect(таблица.глиф("B") == 0)
        #expect(таблица.глиф("C") == 0)
        #expect(таблица.глиф("😀") == nil)
        #expect(таблица.источник("A") == 32..<34)
        var прямые = слова
        прямые[14] = 0
        прямые[12] = 65472
        #expect(try карта(прямые).глиф("B") == 2)
    }
    @Test(arguments: [(1, 34), (3, 3), (10, 67), (11, 66), (14, 1), (14, 2), (14, 65534), (16, 11)])
    func test_Повреждения(индекс: Int, значение: UInt16) {

    }

    #if canImport(CoreText)
    func сравнить(_ путь: URL, кириллица: Bool) throws {
        let данные = try Data(contentsOf: путь)
        let таблица = try КартаSFNT(Array(данные))
        let источник = try #require(CGDataProvider(data: данные as CFData))
        let шрифт = CTFontCreateWithGraphicsFont(try #require(CGFont(источник)), 48, nil, nil)
        let буквы = Array("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя".unicodeScalars)
        let набор = (32...126).compactMap { Unicode.Scalar($0) } + буквы
        for символ in набор {
            var код = UInt16(символ.value), глиф: CGGlyph = 0
            _ = CTFontGetGlyphsForCharacters(шрифт, &код, &глиф, 1)
            #expect(таблица.глиф(символ) == глиф, Comment(rawValue: String(символ)))
        }
        let покрыто = буквы.filter { таблица.глиф($0) != 0 }.count
        if кириллица { #expect(покрыто == 66) }
        print(путь.lastPathComponent, "сравнено", набор.count, "русских букв", покрыто)
    }
    @Test
    func test_Synthax() throws {
        var путь = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { путь.deleteLastPathComponent() }
        try сравнить(путь.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf"), кириллица: true)
    }
    @Test(.enabled(if: FileManager.default.fileExists(atPath: "/System/Library/Fonts/Supplemental/Arial.ttf")))
    func test_Arial() throws {
        let путь = URL(fileURLWithPath: "/System/Library/Fonts/Supplemental/Arial.ttf")
        try сравнить(путь, кириллица: true)
    }
    #endif
}
