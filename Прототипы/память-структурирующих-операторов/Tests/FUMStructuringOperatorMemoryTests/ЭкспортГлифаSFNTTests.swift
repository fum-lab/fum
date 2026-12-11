#if canImport(CoreText)
import CoreGraphics
import CoreText
#endif

import Foundation
import МодельГлифа
import Testing
@testable import FUMStructuringOperatorMemory

@Test func экспортПростогоГлифаСохраняетКонтуры() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let графы = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт")
    func граф(_ имя: String) throws -> ОпределениеОператора {
        try ОпределениеОператора.разобрать(Data(contentsOf: графы.appendingPathComponent(имя + ".json")))
    }
    let экспорт = try ЭкспортГлифаSFNT(заголовок: граф("экспорт-заголовка-glyf"),
                                      точки: граф("экспорт-точек-glyf"))
    let контуры = КонтурыГлифа(контуры: [
        .init(идентификатор: .init(1), точки: [
            .init(идентификатор: .init(1), икс: 300, игрек: -20, наКривой: true),
            .init(идентификатор: .init(2), икс: 280, игрек: 200, наКривой: false),
        ]),
        .init(идентификатор: .init(2), точки: [
            .init(идентификатор: .init(3), икс: -10, игрек: 220, наКривой: true),
        ]),
    ])
    let байты = try экспорт.байты(контуры)
    #expect(байты == [0,2,255,246,255,236,1,44,0,220,0,1,0,2,0,0,
                       1,0,1,1,44,255,236,254,222,255,236,0,220,0,20])
    #expect(байты == (try экспорт.байты(контуры)))
    #expect(try экспорт.байты(.init()).isEmpty)
    let loca = try граф("экспорт-loca")
    let таблицы = try экспорт.таблицы([.init(), контуры, .init(), контуры], смещения: loca)
    #expect(таблицы.glyf == байты + байты)
    #expect(таблицы.loca == [0,0,0,0, 0,0,0,0, 0,0,0,31, 0,0,0,31, 0,0,0,62])
    let смещения = try КонтурыSFNT.смещенияГлифов(таблицы.loca[...], формат: 1, предел: таблицы.glyf.count)
    #expect(смещения == [0,0,31,31,62])
    let прочитано = try КонтурыSFNT.разобрать(таблицы.glyf[смещения[1]..<смещения[2]])

    #expect(прочитано.map { $0.точки.count } == [2,1])
    let точки = прочитано.flatMap(\.точки)
    #expect(точки.map(\.икс) == [300,280,-10])
    #expect(точки.map(\.игрек) == [-20,200,220])
    #expect(точки.map(\.наКривой) == [true,false,true])
}

@Test func экспортLocaПроверяетПереполнение() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/экспорт-loca.json")
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    let предел = try AutomationExecutor.выполнить(граф, вход: .текст("[4294967295]")).результат
    guard case .текст(let ответ) = предел else {
        Issue.record("Ожидались байты крайнего смещения")
        return
    }
    #expect(try JSONDecoder().decode([[UInt8]].self, from: Data(ответ.utf8)) == [[0,0,0,0], [255,255,255,255]])
    for вход in ["[]", "[-1]", "[4294967295,1]"] {
        do {
            _ = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
            Issue.record("Ожидался отказ для \(вход)")
        } catch let отказ as ОшибкаИсполнения {
            #expect(отказ.код == "диапазон-JSON")
        }
    }
}

@Test func экспортCmapВосстанавливаетСопоставления() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/экспорт-cmap4.json")
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    let байты = try ЭкспортГлифаSFNT.карта([(65,2),(1025,3)], числоГлифов: 4, программа: граф)
    #expect(байты.count == 52)
    #expect(Array(байты.prefix(26)) == [0,0,0,1,0,3,0,1,0,0,0,12, 0,4,0,40,0,0,0,6,0,4,0,1,0,2])
    let карта = try КартаSFNT(байты, формат4: 12..<байты.count, числоГлифов: 4)
    #expect(карта.глиф("A") == 2)
    #expect(карта.глиф("Ё") == 3)
    #expect(карта.глиф("B") == 0)
    #expect(карта.глиф("\u{FFFF}") == 0)
    let пустая = try ЭкспортГлифаSFNT.карта([], числоГлифов: 1, программа: граф)
    #expect(try КартаSFNT(пустая, формат4: 12..<пустая.count, числоГлифов: 1).глиф("A") == 0)
    for вход: [(UInt32, UInt16)] in [[(65,2),(65,3)],[(66,2),(65,3)],[(55296,1)],[(65535,1)],[(65,0)],[(65,4)]] {
        do {
            _ = try ЭкспортГлифаSFNT.карта(вход, числоГлифов: 4, программа: граф)
            Issue.record("Ожидался отказ для \(вход)")
        } catch let отказ as ОшибкаИсполнения {
            #expect(отказ.код == "диапазон-JSON")
        }
    }
}

@Test func экспортКонтейнераСверяетКаталогИКонтрольныеСуммы() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/экспорт-каталога-sfnt.json")
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    var head = [UInt8](repeating: 0, count: 54)
    head[11] = 123
    let байты = try ЭкспортКонтейнераSFNT.собрать(["name":[1,2,3], "head":head], программа: граф)
    #expect(байты == (try ЭкспортКонтейнераSFNT.собрать(["head":head, "name":[1,2,3]], программа: граф)))
    let каталог = try ОператорРазбораSFNT.выполнить(байты)
    #expect(Array(байты.prefix(12)) == [0,1,0,0,0,2,0,32,0,1,0,0])
    #expect(каталог.таблицы.map(\.тег) == ["head","name"])
    #expect(каталог.таблицы.map(\.диапазонДанных) == [44..<98,100..<103])
    #expect(Array(байты[98...]) == [0,0,1,2,3,0])
    #expect(Array(байты[16..<20]) == [0,0,0,0]) // Сумма head с нулевой поправкой.
    #expect(Array(байты[32..<36]) == [1,2,3,0])
    let сумма: UInt32 = байты.withUnsafeBytes { сырьё in
        stride(from: 0, to: сырьё.count, by: 4).reduce(UInt32(0)) { итог, смещение in
            let слово = сырьё.loadUnaligned(fromByteOffset: смещение, as: UInt32.self)
            return итог &+ UInt32(bigEndian: слово)
        }
    }
    #expect(сумма == 0xB1B0AFBA)
}

@Test func экспортЗаголовковTTFЧитаетсяШтатнымПрофилем() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/экспорт-заголовков-ttf.json")
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    let пустой = Глиф(идентификатор: .init(0), метрики: .init(ширинаПродвижения: 600, левыйБоковойВынос: -200))
    let контур = КонтурГлифа(идентификатор: .init(1), точки: [
        .init(идентификатор: .init(1), икс: 10, игрек: -20, наКривой: true),
        .init(идентификатор: .init(2), икс: 100, игрек: 200, наКривой: true),
    ])
    let простой = Глиф(идентификатор: .init(1), метрики: .init(ширинаПродвижения: 500, левыйБоковойВынос: -10),
                      контурнаяМодель: .init(контуры: [контур]))
    let таблицы = try ЭкспортЗаголовковTTF.таблицы([пустой, простой], единицНаEm: 1024, подъём: 800, спуск: -200,
                                                  интервал: 20, программа: граф)
    let head = try #require(таблицы["head"]), hhea = try #require(таблицы["hhea"]), maxp = try #require(таблицы["maxp"])
    let параметры = try КонтурыSFNT.параметрыГлифов(head: head[...], maxp: maxp[...], hhea: hhea[...])
    #expect(параметры.единицНаEm == 1024)
    #expect(параметры.форматLoca == 1)
    #expect(параметры.числоГлифов == 2)
    #expect(параметры.полныхМетрик == 2)
    #expect(Array(head[12..<16]) == [95,15,60,245])
    #expect(Array(head[36..<44]) == [0,10,255,236,0,100,0,200])
    #expect(Array(hhea[4..<18]) == [3,32,255,56,0,20,2,88,255,246,1,164,0,80])
    #expect(Array(maxp[4..<16]) == [0,2,0,2,0,1,0,0,0,0,0,1])
}

@Test func экспортСлужебныхТаблицTTFСохраняетПоля() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт/экспорт-служебных-таблиц-ttf.json")
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    let таблицы = try ЭкспортСлужебныхТаблицTTF.таблицы(
        имена: ["Ё", "Regular", "FUMA-Test;1", "Ё Regular", "Version 1.0", "FUMA-Test"],
        метрики: .init(средняяШирина: 500, подъём: 900, спуск: -200, интервал: 20,
                       верхКонтура: 960, низКонтура: -250, первыйСкаляр: 65, последнийСкаляр: 1025,
                       положениеПодчёркивания: -80, толщинаЛинии: 40, моноширинный: true),
        программа: граф
    )
    let name = try #require(таблицы["name"])
    #expect(Array(name.prefix(30)) == [
        0,0,0,6,0,78, 0,3,0,1,4,9,0,1,0,2,0,0, 0,3,0,1,4,9,0,2,0,14,0,2,
    ])
    #expect(String(data: Data(name.dropFirst(78)), encoding: .utf16BigEndian) == "ЁRegularFUMA-Test;1Ё RegularVersion 1.0FUMA-Test")
    let windows = try #require(таблицы["OS/2"])
    #expect(windows.count == 78)
    #expect(Array(windows[0..<10]) == [0,0,1,244,1,144,0,5,0,0])
    #expect(Array(windows[58...]) == [70,85,77,65,0,64,0,65,4,1,3,132,255,56,0,20,3,192,0,250])
    let post = try #require(таблицы["post"])
    #expect(Array(post.prefix(16)) == [0,3,0,0,0,0,0,0,255,176,0,40,0,0,0,1])
    #expect(post.count == 32)
    #expect(post.dropFirst(16).allSatisfy { $0 == 0 })
}

@Test func экспортПолногоTTFЧитаетсяКакШрифт() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let графы = корень.appendingPathComponent("Приложения/FUMA/Операторы/Шрифт")
    let экспорт = try ЭкспортШрифтаTTF(каталогОпределений: графы)
    let пустой = Глиф(идентификатор: .init(0), метрики: .init(ширинаПродвижения: 300, левыйБоковойВынос: 0))
    let контур = КонтурГлифа(идентификатор: .init(1), точки: [
        .init(идентификатор: .init(1), икс: 20, игрек: 0, наКривой: true),
        .init(идентификатор: .init(2), икс: 120, игрек: 200, наКривой: false),
        .init(идентификатор: .init(3), икс: 220, игрек: 0, наКривой: true),
    ])
    let простой = Глиф(идентификатор: .init(100), метрики: .init(ширинаПродвижения: 500, левыйБоковойВынос: 20),
                       контурнаяМодель: .init(контуры: [контур]))
    var вход = ЭкспортШрифтаTTF.Вход(
        глифы: [простой, пустой],
        сопоставления: [.init(скаляр: 1025, глиф: .init(100)), .init(скаляр: 65, глиф: .init(100))],
        имена: ["FUMA Test", "Regular", "FUMA-Test;1", "FUMA Test Regular", "Version 1.0", "FUMA-Test"],
        единицНаEm: 1024, подъём: 800, спуск: -200, интервал: 20,
        положениеПодчёркивания: -80, толщинаЛинии: 40
    )
    let данные = try экспорт.данные(вход)
    вход.глифы.reverse()
    вход.сопоставления.reverse()
    #expect(try экспорт.данные(вход) == данные)
    let байты = Array(данные)
    let каталог = try ОператорРазбораSFNT.выполнить(байты)
    #expect(каталог.таблицы.map(\.тег) == ["OS/2","cmap","glyf","head","hhea","hmtx","loca","maxp","name","post"])
    func таблица(_ тег: String) throws -> ArraySlice<UInt8> {
        let запись = try #require(каталог.таблицы.first { $0.тег == тег })
        let диапазон = запись.диапазонДанных
        return байты[Int(диапазон.lowerBound)..<Int(диапазон.upperBound)]
    }
    let glyf = try таблица("glyf")
    let loca = try КонтурыSFNT.смещенияГлифов(таблица("loca"), формат: 1, предел: glyf.count)
    let начало = glyf.startIndex
    let прочитано = try КонтурыSFNT.разобрать(glyf[(начало + loca[1])..<(начало + loca[2])])
    #expect(прочитано.flatMap(\.точки).map(\.икс) == [20,120,220])
    #expect(прочитано.flatMap(\.точки).map(\.наКривой) == [true,false,true])
    #expect(try Array(таблица("hmtx")) == [1,44,0,0,1,244,0,20])
    let cmap = Array(try таблица("cmap"))
    let карта = try КартаSFNT(cmap, формат4: 12..<cmap.count, числоГлифов: 2)
    #expect(карта.глиф("A") == 1)
    #expect(карта.глиф("Ё") == 1)
    #if canImport(CoreText)
    let источник = try #require(CGDataProvider(data: данные as CFData))
    let шрифт = try #require(CGFont(источник))
    #expect(шрифт.numberOfGlyphs == 2)
    #expect(шрифт.unitsPerEm == 1024)
    #expect(шрифт.postScriptName as String? == "FUMA-Test")
    let coreText = CTFontCreateWithGraphicsFont(шрифт, 128, nil, nil)
    let путь = try #require(CTFontCreatePathForGlyph(coreText, 1, nil))
    let эталон = CGMutablePath()
    эталон.move(to: CGPoint(x: 2.5, y: 0))
    эталон.addQuadCurve(to: CGPoint(x: 27.5, y: 0), control: CGPoint(x: 15, y: 25))
    эталон.closeSubpath()
    func маска(_ путь: CGPath) throws -> Data {
        let контекст = try #require(CGContext(data: nil, width: 32, height: 24, bitsPerComponent: 8,
                                             bytesPerRow: 32, space: CGColorSpaceCreateDeviceGray(),
                                             bitmapInfo: CGImageAlphaInfo.none.rawValue))
        контекст.setFillColor(gray: 0, alpha: 1)
        контекст.fill(CGRect(x: 0, y: 0, width: 32, height: 24))
        контекст.setFillColor(gray: 1, alpha: 1)
        контекст.addPath(путь)
        контекст.fillPath()
        return Data(bytes: try #require(контекст.data), count: 32 * 24)
    }
    let ожидаемаяМаска = try маска(эталон)
    #expect(ожидаемаяМаска.contains { $0 > 0 })
    #expect(try маска(путь) == ожидаемаяМаска)
    #endif
}
