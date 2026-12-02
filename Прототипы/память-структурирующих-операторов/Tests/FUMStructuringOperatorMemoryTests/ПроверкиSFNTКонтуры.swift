import XCTest
#if canImport(CoreText)
import CoreText
#endif
@testable import FUMStructuringOperatorMemory

final class ПроверкиSFNTКонтуры: XCTestCase {
    func synthax() throws -> [UInt8] {
        var путь = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { путь.deleteLastPathComponent() }
        return Array(try Data(contentsOf: путь.appendingPathComponent(
            "Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf")))
    }
    func test_РусскаяСтрока() throws {
        let байты = try synthax()
        let шрифт = try КонтурыSFNT(байты)
        let строка = "FUMA Живая строка Ёжик Йй Дд Щщ Юю Яя"
        let модель = try шрифт.модель(строка)
        XCTAssertEqual(модель.сопоставленияСкалярныхЗначений.count, Set(строка.unicodeScalars).count)
        for символ in строка.unicodeScalars {
            let запись = try шрифт.прочитать(символ)
            XCTAssertEqual(запись.глиф.контурнаяМодель.контуры.isEmpty, символ == " ")
            XCTAssertGreaterThan(запись.глиф.метрики.ширинаПродвижения, 0)
            XCTAssertEqual(запись.ширина.count, 2)
            XCTAssertEqual(запись.вынос.count, 2)
        }
        XCTAssertThrowsError(try шрифт.прочитать("😀"))
    }
    func test_ДельтыПовторИУсечение() throws {
        let запись: [UInt8] = [0,1,0,0,0,0,0,7,0,0,0,2,0,0,0x3b,1,0x22,3,4,5]
        let точки = try XCTUnwrap(КонтурыSFNT.разобрать(запись[...]).first).точки
        XCTAssertEqual(точки.map(\.икс), [3,7,2])
        XCTAssertEqual(точки.map(\.наКривой), [true,true,false])
        for n in 1..<запись.count { XCTAssertThrowsError(try КонтурыSFNT.разобрать(запись.prefix(n))) }
        var копия = запись
        копия[15] = 3
        XCTAssertThrowsError(try КонтурыSFNT.разобрать(копия[...]))
    }
    func test_Повреждения() throws {
        let байты = try synthax()
        let каталог = try ОператорРазбораSFNT.выполнить(байты)
        for (имя, позиция) in [("head",50),("hhea",34),("loca",0)] {
            let t = try XCTUnwrap(каталог.таблицы.first { $0.тег == имя })
            var копия = байты
            копия[Int(t.смещение.значение) + позиция] = 255
            XCTAssertThrowsError(try КонтурыSFNT(копия))
        }
    }
    #if canImport(CoreText)
    func test_ШиринаКаждогоГлифа() throws {
        let байты = try synthax(), шрифт = try КонтурыSFNT(байты)
        let данные = try XCTUnwrap(CGDataProvider(data: Data(байты) as CFData))
        let системный = CTFontCreateWithGraphicsFont(try XCTUnwrap(CGFont(данные)),
            CGFloat(шрифт.единицНаEm), nil, nil)
        XCTAssertEqual(CTFontGetGlyphCount(системный), шрифт.числоГлифов)
        var простых = 0, составных = 0
        for i in 0..<шрифт.числоГлифов {
            var номер = UInt16(i)
            let шаг = CTFontGetAdvancesForGlyphs(системный, .horizontal, &номер, nil, 1)
            XCTAssertEqual(Double(try шрифт.метрики(i).ширинаПродвижения), шаг, accuracy: 0.01)
            let запись = try шрифт.прочитать(номер: i)
            if запись.компоненты.isEmpty { простых += 1 }
            else {
                составных += 1
                var цикл = байты
                цикл[запись.контур.lowerBound + 12] = UInt8(i >> 8)
                цикл[запись.контур.lowerBound + 13] = UInt8(i & 255)
                XCTAssertThrowsError(try КонтурыSFNT(цикл).прочитать(номер: i))
            }
        }
        XCTAssertEqual(простых, 421)
        XCTAssertEqual(составных, 26)
        print("Глифы Synthax", простых, "составные", составных)
    }
    #endif
}
