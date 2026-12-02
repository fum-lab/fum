import XCTest
#if canImport(CoreText)
import CoreText
#endif
@testable import FUMStructuringOperatorMemory

final class ПроверкиSFNTКарта: XCTestCase {
    let слова: [UInt16] = [4, 36, 0, 4, 4, 1, 0, 66, 65535, 0, 65, 65535, 2, 1, 4, 0, 8, 0]

    func карта(_ слова: [UInt16]) throws -> КартаSFNT {
        let байты = слова.flatMap { [UInt8($0 >> 8), UInt8($0 & 255)] }
        return try КартаSFNT(байты, формат4: 0..<байты.count, числоГлифов: 12)
    }
    func test_КосвенноеСмещениеИНулевойГлиф() throws {
        let таблица = try карта(слова)
        XCTAssertEqual(таблица.глиф("A"), 10)
        XCTAssertEqual(таблица.глиф("B"), 0)
        XCTAssertEqual(таблица.глиф("C"), 0)
        XCTAssertNil(таблица.глиф("😀"))
        XCTAssertEqual(таблица.источник("A"), 32..<34)
        var прямые = слова
        прямые[14] = 0
        прямые[12] = 65472
        XCTAssertEqual(try карта(прямые).глиф("B"), 2)
    }
    func test_Повреждения() {
        for (индекс, значение) in [(1,34),(3,3),(10,67),(11,66),(14,1),(14,2),(14,65534),(16,11)] {
            var копия = слова
            копия[индекс] = UInt16(значение)
            XCTAssertThrowsError(try карта(копия))
        }
    }

    #if canImport(CoreText)
    func сравнить(_ путь: URL, кириллица: Bool) throws {
        let данные = try Data(contentsOf: путь)
        let таблица = try КартаSFNT(Array(данные))
        let источник = try XCTUnwrap(CGDataProvider(data: данные as CFData))
        let шрифт = CTFontCreateWithGraphicsFont(try XCTUnwrap(CGFont(источник)), 48, nil, nil)
        let буквы = Array("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя".unicodeScalars)
        let набор = (32...126).compactMap { Unicode.Scalar($0) } + буквы
        for символ in набор {
            var код = UInt16(символ.value), глиф: CGGlyph = 0
            _ = CTFontGetGlyphsForCharacters(шрифт, &код, &глиф, 1)
            XCTAssertEqual(таблица.глиф(символ), глиф, String(символ))
        }
        let покрыто = буквы.filter { таблица.глиф($0) != 0 }.count
        if кириллица { XCTAssertEqual(покрыто, 66) }
        print(путь.lastPathComponent, "сравнено", набор.count, "русских букв", покрыто)
    }
    func test_Synthax() throws {
        var путь = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { путь.deleteLastPathComponent() }
        try сравнить(путь.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf"), кириллица: true)
    }
    func test_Arial() throws {
        let путь = URL(fileURLWithPath: "/System/Library/Fonts/Supplemental/Arial.ttf")
        try XCTSkipUnless(FileManager.default.fileExists(atPath: путь.path))
        try сравнить(путь, кириллица: true)
    }
    #endif
}
