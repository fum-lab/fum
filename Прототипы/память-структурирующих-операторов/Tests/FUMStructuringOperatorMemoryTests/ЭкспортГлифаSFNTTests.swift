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
