import Foundation
import Testing
@testable import ГенераторПривязок

@Suite struct ПроверкиДиагностикиSDK {
    typealias Исход = ПроверкаSDK.Исход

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
