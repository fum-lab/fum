import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиВыпускаЦели {
    private let аргументы = ["/SDK", "arm64-apple-ios27.3", "/сборка", "/выпуск", "/план.json", "--все"]

    @Test func точныйПорядок() throws {
        let шаги = try ВыпускЦели.команды(аргументы)
        #expect(шаги == [
            ["--модули-sdk", "/SDK", "arm64-apple-ios27.3", "/сборка/графы", "--все"],
            ["--проверить-специализации", "/SDK", "/сборка/графы", "/сборка/специализации", "/план.json"],
            ["--проверить-sdk", "/SDK", "/сборка/графы", "/сборка/основные"],
            ["--выпустить-sdk", "/сборка/графы", "/сборка/основные", "/выпуск", "/сборка/специализации"]
        ])
        var без = аргументы
        без[5] = "--без-cxx"
        #expect(try ВыпускЦели.команды(без)[0].last == "--без-cxx")
        без[5] = "Metal"
        #expect(throws: Отказ.self) { try ВыпускЦели.команды(без) }
        #expect(throws: Отказ.self) { try ВыпускЦели.команды([]) }
    }

    @Test func проверкаДоИзвлечения() throws {
        let граф = "Swift/Swift.symbols.json"
        let тип = Специализация(тип: "Array", аргументы: ["Int"])
        let функция = Специализация(функция: "max(_:_:)", аргументы: ["Int"])
        try ВыпускЦели.проверитьПлан([граф: [тип, функция], "A-2/A@B.symbols.json": [тип]])
        for путь in ["Swift.symbols.json", "/Swift.symbols.json", "../Swift.symbols.json",
                    "Swift/../Swift.symbols.json", "Swift/.symbols.json", "Swift/Swift.json"] {
            #expect(throws: Отказ.self) { try ВыпускЦели.проверитьПлан([путь: [тип]]) }
        }
        #expect(throws: Отказ.self) { try ВыпускЦели.проверитьПлан([:]) }
        for группа: [Специализация] in [
            [], [тип, тип], [.init(аргументы: ["Int"])],
            [.init(тип: "Array", функция: "f", аргументы: ["Int"])],
            [.init(тип: "  ", аргументы: ["Int"])], [.init(тип: "Array", аргументы: [])],
            [.init(тип: "Array", аргументы: [" "])]
        ] {
            #expect(throws: Отказ.self) { try ВыпускЦели.проверитьПлан([граф: группа]) }
        }
    }

    @Test func остановкаНаПервомОтказе() throws {
        let шаги = try ВыпускЦели.команды(аргументы)
        for граница in 0...шаги.count {
            var исполнено = [[String]]()
            do {
                try ВыпускЦели.исполнить(шаги) { шаг in
                    исполнено.append(шаг)
                    if исполнено.count == граница + 1 { throw Отказ("отказ этапа") }
                }
                #expect(граница == шаги.count)
            } catch {
                #expect(граница < шаги.count)
            }
            #expect(исполнено == Array(шаги.prefix(граница + 1)))
        }
    }
}
