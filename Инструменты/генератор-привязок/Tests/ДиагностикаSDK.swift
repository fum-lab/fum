import Foundation
import Testing
@testable import FUMBindingGenerator

@Suite struct ПроверкиДиагностикиSDK {
    typealias Исход = ПроверкаSDK.Исход

    @Test func одиночныйОтказТребуетЧистогоКонтроляИПовторения() throws {
        let причина = "<unknown>:0: error: '1.17549435E-38' underflows and loses precision during conversion to 'Float'\n"
        var шаги = [String]()
        func проба(_ код: Int32, _ текст: String, число: Int = 1,
                   контроль: (Int32, String) = (0, ""), повтор: (Int32, String)? = nil) -> String? {
            шаги = []
            return ПроверкаSDK.отказЛитерала(число, код, текст, контроль: {
                шаги.append("контроль")
                return контроль
            }, повтор: {
                шаги.append("повтор")
                return повтор ?? (1, причина)
            })
        }
        let ответ = проба(1, причина)
        let итог = try #require(ответ)
        #expect(шаги == ["контроль", "повтор"])
        #expect(итог.contains(причина.dropLast()))
        #expect(ДиагностикаSDK.признак(итог) == "точность-литерала")
        for код: Int32 in [0, 2, -9] {
            #expect(проба(код, причина) == nil)
            #expect(шаги.isEmpty)
        }
        for число in [0, 2, 256] {
            #expect(проба(1, причина, число: число) == nil)
            #expect(шаги.isEmpty)
        }
        for текст in ["", "<unknown>:0: error: сбой\n", причина + причина, причина + "warning\n",
                      причина.replacingOccurrences(of: "1.17549435E-38", with: "x")] {
            #expect(проба(1, текст) == nil)
            #expect(шаги.isEmpty)
        }
        for плохой: (Int32, String) in [(1, причина), (-9, ""), (0, "warning")] {
            #expect(проба(1, причина, контроль: плохой) == nil)
            #expect(шаги == ["контроль"])
        }
        for плохой: (Int32, String) in [(0, ""), (-9, причина), (1, причина + "\n")] {
            #expect(проба(1, причина, повтор: плохой) == nil)
            #expect(шаги == ["контроль", "повтор"])
        }
    }

    @Test func признакиКомпилятора() {
        let случаи = [
            "parameter of noncopyable type 'T' must specify ownership": "владение",
            "global function 'f' requires that 'T' conform to 'Copyable'": "Copyable",
            "global function 'f' requires that 'T' conform to 'Escapable'": "Escapable",
            "a function cannot return a ~Escapable result": "возврат",
            "sending '$0' risks causing data races [#RegionIsolation::SendingRisksDataRace]": "изоляция",
            "warning about Copyable": "прочее",
            "global function 'f' requires that 'T' conform to 'Sendable'": "прочее"
        ]
        for (текст, группа) in случаи {
            #expect(ДиагностикаSDK.признак(текст) == группа)
        }
    }

    @Test func группировкаИВыборка() throws {
        var д = ДиагностикаSDK(цель: "цель", реестр: Data())
        let отказ = Исход(статус: "отклонено", причина: "новое сообщение")
        try д.добавить(["A.z": отказ, "A.a": отказ, "A.b": Исход(статус: "проверено")], данные: Data([1]))
        try д.добавить(["B.b": отказ, "B.c": Исход(статус: "неизвестно", причина: "нет строки")], данные: Data([2]))
        let итог = д.итог
        #expect(итог.проверено == 1 && итог.отклонено == 3 && итог.неизвестно == 1)
        #expect(итог.группы.count == 2)
        let группа = try #require(итог.группы.first)
        #expect(группа.пример == "A.a" && группа.поМодулям == ["A": 2, "B": 1])
        #expect(try д.ключи("отклонено", "прочее") == ["A.a", "A.z", "B.b"])
        #expect(try д.ключи("неизвестно", "прочее") == ["B.c"])
        #expect(throws: Отказ.self) { try д.ключи("отклонено", "Copyable") }
        #expect(throws: Отказ.self) { try д.добавить(["A.c": отказ], данные: Data()) }
    }

    @Test func коллизияСохраняетсяОтдельно() throws {
        var д = ДиагностикаSDK(цель: "цель", реестр: Data())
        try д.добавить(["A.x": Исход(статус: "коллизия", причина: "граф")], данные: Data())
        #expect(д.итог.отклонено == 0 && д.итог.неизвестно == 0)
        #expect(try д.ключи("коллизия", "прочее") == ["A.x"])
    }

    @Test func сверкаНабораИГраницыПовтора() throws {
        let реестр = Data(#"{"цель":"T","версия":"1","модули":[]}"#.utf8)
        let тело = Data(#"{"A.f":{"исход":{"статус":"отклонено","причина":"новая"}}}"#.utf8)
        func чек(_ байты: Data) throws -> Data {
            try документJSON(["контекст": "c", "отчёт": ТочкаSIL.хэш(байты)])
        }
        var файлы = ["реестр.json": реестр, "стадия.txt": Data("-emit-sil\n".utf8),
                     "модуль-0.json": тело, "модуль-0.json.sil": try чек(тело)]
        func чтение(_ ожидаемый: Data? = nil) throws -> ДиагностикаSDK {
            try ДиагностикаSDK.разобрать(Array(файлы.keys), стадия: "-emit-sil", реестрДляПовтора: ожидаемый) {
                guard let данные = файлы[$0] else { throw Отказ("Нет файла") }
                return данные
            }
        }
        var образец = ДиагностикаSDK(цель: "T", реестр: реестр)
        try образец.добавить(["A.f": Исход(статус: "отклонено", причина: "новая")], данные: тело)
        файлы["диагностика.json"] = try документJSON(образец.итог)
        #expect(try чтение(реестр).ключи("отклонено", "прочее") == ["A.f"])
        #expect(throws: Отказ.self) { try чтение(Data()) }
        файлы["модуль-0.json"] = тело + Data([10])
        #expect(throws: Отказ.self) { try чтение() }
        файлы["модуль-0.json"] = nil
        файлы["модуль-0.json.sil"] = nil
        #expect(throws: Отказ.self) { try чтение() }
        let особый = Data(#"{"A.f":{"специализация":{},"исход":{"статус":"проверено"}}}"#.utf8)
        файлы["модуль-0.json"] = особый
        файлы["модуль-0.json.sil"] = try чек(особый)
        файлы["диагностика.json"] = nil
        #expect(throws: Отказ.self) { try чтение(реестр) }
        #expect(try чтение().итог.проверено == 1)
        файлы["стадия.txt"] = nil
        #expect(throws: Отказ.self) { try чтение() }
    }

    @Test func неполныйОтчёт() {
        let да = Исход(статус: "проверено")
        let случаи: [[String: Исход]] = [
            [:], ["A.a": да, "B.b": да], ["a": да], ["A.": да],
            ["A.a": Исход(статус: "нет")], ["A.a": Исход(статус: "отклонено")],
            ["A.a": Исход(статус: "проверено", причина: "ошибка")]
        ]
        for случай in случаи {
            var д = ДиагностикаSDK(цель: "цель", реестр: Data())
            #expect(throws: Отказ.self) { try д.добавить(случай, данные: Data()) }
        }
    }
}
