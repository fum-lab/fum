import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif
@testable import FUMStructuringOperatorMemory

@Suite
struct ПроверкиSFNTКарта {
    @Test func test_ПрефиксКандидатаФормата4() throws {
        let формат4: [UInt8] = [0, 4, 0, 36]
        #expect(try КартаSFNT.длинаКандидата(формат4[...], доступно: 36) == 36)
        #expect(try КартаSFNT.длинаКандидата([0, 12, 255, 255][...], доступно: 4) == nil)
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.длинаКандидата(формат4[...], доступно: 35)
        }
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.длинаКандидата(формат4.dropLast(), доступно: 36)
        }
    }

    @Test func test_КаталогCmapСохраняетПриоритетИПорядок() throws {
        let слова: [UInt16] = [0, 3, 0, 3, 0, 28, 3, 1, 0, 32, 3, 1, 0, 36, 4, 4, 12, 4, 4, 4]
        func выбрать(_ слова: [UInt16]) throws -> Range<Int> {
            let байты = [UInt8(255)] + слова.flatMap { [UInt8($0 >> 8), UInt8($0 & 255)] }
            return try КартаSFNT.выбратьФормат4(байты[1...])
        }
        #expect(try выбрать(слова) == 37..<41)
        var подмена = слова
        подмена[5] = 0
        #expect(try выбрать(подмена) == 37..<41)
        подмена = слова
        подмена[16] = 4
        #expect(try выбрать(подмена) == 33..<37)
        подмена[9] = 27
        #expect(throws: КартаSFNT.Ошибка.повреждение) { try выбрать(подмена) }
        подмена = слова
        подмена[18] = 12
        #expect(try выбрать(подмена) == 29..<33)
        подмена[14] = 12
        #expect(throws: КартаSFNT.Ошибка.нетФормата4) { try выбрать(подмена) }
        #expect(throws: КартаSFNT.Ошибка.повреждение) { try выбрать([0, 1, 3, 1, 0]) }
        let перваяПодтаблица = UInt16(4 + 8 * 130)
        let неподдерживаемаяКодировка: [UInt16] = [1, 0, 0, 0]
        let чужие = Array(repeating: неподдерживаемаяКодировка, count: 128).flatMap { $0 }
        let последняяПорция: [UInt16] = [0, 3, 0, перваяПодтаблица, 3, 1, 0, перваяПодтаблица + 4]
        let двеПорции: [UInt16] = [0, 130] + чужие + последняяПорция + [4, 4, 4, 4]
        let начало = Int(перваяПодтаблица) + 5
        #expect(try выбрать(двеПорции) == начало..<(начало + 4))
    }

    @Test func test_ЗаголовокФормата4ИГраницыСтолбцов() throws {
        let префикс: [UInt8] = [0, 4, 0, 36, 0, 0, 0, 4]
        let заголовок = try КартаSFNT.заголовокФормата4(префикс[...], длина: 36)
        #expect(заголовок.числоСегментов == 2)
        #expect(заголовок.столбцы == [14, 20, 24, 28])
        #expect(заголовок.резерв == 18)
        #expect(заголовок.началоМассива == 32)
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.заголовокФормата4(префикс.dropLast(), длина: 36)
        }
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.заголовокФормата4(префикс[...], длина: 35)
        }
    }

    @Test func test_ПорцияПрямыхИКосвенныхСопоставлений() throws {
        let записи: [КартаSFNT.Сопоставление] = [
            .init(код: 65, дельта: 65472, слово: nil),
            .init(код: 66, дельта: 2, слово: [0, 0]),
            .init(код: 67, дельта: 2, слово: [0, 8]),
            .init(код: 65535, дельта: 1, слово: nil)
        ]
        #expect(try КартаSFNT.сопоставить(записи, числоГлифов: 12) == [1, 0, 10, 0])
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.сопоставить(записи, числоГлифов: 10)
        }
        #expect(throws: КартаSFNT.Ошибка.повреждение) {
            try КартаSFNT.сопоставить([.init(код: 67, дельта: 2, слово: [0])], числоГлифов: 12)
        }
    }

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
    @Test(arguments: [(1, 34), (3, 3), (9, 1), (10, 67), (11, 66), (14, 1), (14, 2), (14, 65534), (16, 11)])
    func test_Повреждения(индекс: Int, значение: UInt16) {
        var подмена = слова
        подмена[индекс] = значение
        #expect(throws: КартаSFNT.Ошибка.повреждение) { _ = try карта(подмена) }
    }

    @Test func test_КонечныйСегментИПорядокМеждуПорциями() throws {
        var подмена = слова
        подмена[11] = 65534
        подмена[13] = 2
        #expect(throws: КартаSFNT.Ошибка.повреждение) { _ = try карта(подмена) }

        let границы = Array(UInt16(1)...UInt16(129)) + [UInt16.max]
        let n = границы.count
        let дельты = границы.map { UInt16(1) &- $0 }
        let заголовок: [UInt16] = [4, UInt16(16 + 8 * n), 0, UInt16(2 * n), 0, 0, 0]
        let данные = заголовок + границы + [0] + границы + дельты + Array(repeating: 0, count: n)
        #expect(try карта(данные).глиф(Unicode.Scalar(129)!) == 1)
        var пересечение = данные
        пересечение[8 + n + 128] = 128
        #expect(throws: КартаSFNT.Ошибка.повреждение) { _ = try карта(пересечение) }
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
