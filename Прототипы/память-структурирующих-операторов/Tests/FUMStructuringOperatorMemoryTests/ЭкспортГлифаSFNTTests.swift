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
