import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиДополненийSDK {
    typealias Б = ПроверкаSDK.Библиотеки

    @Test func целиРаздельны() throws {
        let профиль = ["T": ["Z", "A"], "U": ["A"]]
        #expect(try Б.модулиДополнений(профиль, "T") == ["A", "Z"])
        #expect(try Б.модулиДополнений(профиль, "U") == ["A"])
        #expect(throws: Отказ.self) { try Б.модулиДополнений(профиль, "V") }
        for набор in [[], ["A", "A"], ["A", "a"], ["../A"], ["A\n"], ["B.x"], [""]] {
            #expect(throws: Отказ.self) { try Б.модулиДополнений(["T": набор], "T") }
        }
        #expect(throws: Отказ.self) { try Б.модулиДополнений(["../T": ["A"]], "../T") }
    }

    @Test func поставленныеДополнения() throws {
        var корень = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { корень.deleteLastPathComponent() }
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        for (цель, модули, части, всего) in [("arm64-apple-macos27.3", 8, 15, 1167), ("arm64-apple-ios27.3", 1, 4, 580)] {
            let набор = try Б.дополнения(база, цель)
            #expect(Set(набор.map(\.модуль)).count == модули)
            #expect(Set(набор.map(\.имя)).count == части)
            let записи = набор.flatMap(\.записи)
            #expect(записи.count == всего)
            #expect(Set(записи.map(\.ключ)).count == всего)
            for группа in набор {
                let первая = try #require(группа.записи.first)
                #expect(группа.записи.allSatisfy { $0.модуль == группа.модуль && $0.импорты == первая.импорты })
            }
        }
    }

    @Test func неполныйИЧужойМодуль() throws {
        let а = ПроверкаSDK.Регистрация(ключ: "A.f()", строка: "f", импорты: ["import X"])
        let шапка = "модуль\tпроверено\tотклонено\tколлизия\tнеизвестно\n"
        let охват = шапка + "A\t1\t3\t0\t0\n"
        let группы = try Б.группыДополнения("A", охват, [[а]])
        #expect(группы.map(\.имя) == ["дополнение_A_0"])
        #expect(throws: Отказ.self) { try Б.группыДополнения("B", охват, [[а]]) }
        #expect(throws: Отказ.self) { try Б.группыДополнения("A", охват, [[]]) }
        #expect(throws: Отказ.self) { try Б.группыДополнения("A", шапка + "A\t2\t0\t0\t0\n", [[а]]) }
        #expect(throws: Отказ.self) { try Б.группыДополнения("A", шапка + "A\t2\t0\t0\t0\n", [[а], [а]]) }
    }
}
