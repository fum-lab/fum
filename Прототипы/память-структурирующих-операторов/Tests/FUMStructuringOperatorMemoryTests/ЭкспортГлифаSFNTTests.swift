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
    let прочитано = try КонтурыSFNT.разобрать(байты[...])
    #expect(прочитано.map { $0.точки.count } == [2,1])
    let точки = прочитано.flatMap(\.точки)
    #expect(точки.map(\.икс) == [300,280,-10])
    #expect(точки.map(\.игрек) == [-20,200,220])
    #expect(точки.map(\.наКривой) == [true,false,true])
}
