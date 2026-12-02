import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

// Результат каждого поддерева передаётся следующему экземпляру того же оператора.
@Test func парныйУзелFUMAВсеДеревьяЧетырёхЛистьев() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let файл = корень.appendingPathComponent("fuma/packages/парный-узел/определение.json")
    let программа = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
    let контекст: [String: Any] = ["версия":"страница/1", "такт":0]
    func json(_ объект: Any) throws -> Data {
        try JSONSerialization.data(withJSONObject: объект, options: [.sortedKeys, .fragmentsAllowed])
    }
    let пауза = NSNull()
    func выбор(_ номер: Int) -> Any {
        if номер == 0 { return пауза }
        return ["область":"память","операция":"выбрать","аргументы":["страница":номер]] as [String: Any]
    }
    func деревья(_ листья: ArraySlice<Int>) throws -> [Any] {
        let начало = листья.startIndex
        let конец = листья.endIndex
        if листья.count == 1 { return [выбор(листья[начало])] }
        func голос(_ от: Int, _ до: Int, _ результат: Any) -> [String: Any] {
            ["участник":"\(от)-\(до)", "контекст":контекст, "выбор":результат]
        }
        var ответы: [Any] = []
        for граница in (начало + 1)..<конец {
            let слева = try деревья(листья[..<граница])
            let справа = try деревья(листья[граница...])
            for а in слева {
                for б in справа {
                    let вход: [String: Any] = [
                        "правило":"согласовать", "контекст":контекст,
                        "левый":голос(начало, граница, а), "правый":голос(граница, конец, б)
                    ]
                    let сообщение = String(decoding: try json(вход), as: UTF8.self)
                    let ответ = try AutomationExecutor.выполнить(программа, вход:.текст(сообщение), пределы:.init())
                    guard case .текст(let текст) = ответ.результат else {
                        Issue.record("Нет результата поддерева")
                        return []
                    }
                    let объект = try #require(JSONSerialization.jsonObject(with: Data(текст.utf8)) as? [String: Any])
                    let исход = try #require(объект["исход"] as? [String: Any])
                    if исход["статус"] as? String == "пауза" {
                        #expect(исход["инструкция"] == nil)
                        ответы.append(пауза)
                    } else {
                        #expect(исход["статус"] as? String == "предложение")
                        ответы.append(try #require(исход["инструкция"]))
                    }
                }
            }
        }
        return ответы
    }
    // Три возможных состояния каждого листа. Эталон не использует парное правило.
    for набор in 0..<81 {
        let листья = [1, 3, 9, 27].map { (набор / $0) % 3 }
        let ожидание = try json(выбор(Set(листья).count == 1 ? листья[0] : 0))
        let ответы = try деревья(листья[...])
        #expect(ответы.count == 5)
        for ответ in ответы { #expect(try json(ответ) == ожидание, "\(листья)") }
    }
}

@Test func парныйУзелFUMA() throws {
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { корень.deleteLastPathComponent() }
    let пакет = корень.appendingPathComponent("fuma/packages/парный-узел")
    func данные(_ имя: String) throws -> Data {
        try Data(contentsOf: пакет.appendingPathComponent(имя))
    }
    func json(_ значение: Any) throws -> Data {
        try JSONSerialization.data(withJSONObject: значение, options: [.sortedKeys])
    }
    let примеры = try #require(JSONSerialization.jsonObject(with: данные("случаи.json")) as? [[String: Any]])
    #expect(примеры.count >= 27)
    let программа = try ОпределениеОператора.разобрать(данные("определение.json"))
    for пример in примеры {
        let имя = try #require(пример["имя"] as? String)
        let вход = String(decoding: try json(#require(пример["вход"])), as: UTF8.self)
        func такт() throws -> НаблюдениеОператора {
            try AutomationExecutor.выполнить(программа, вход: .текст(вход), пределы: .init())
        }
        if let код = пример["ошибка"] as? String {
            let отказ = #expect(throws: ОшибкаИсполнения.self, "\(имя)") { try такт() }
            #expect(отказ?.код == код, "\(имя)")
            continue
        }
        let ответ = try такт()
        #expect(try такт() == ответ, "\(имя)")
        guard case .текст(let текст) = ответ.результат else {
            Issue.record("Нет результата для \(имя)")
            continue
        }
        let результат = try json(JSONSerialization.jsonObject(with: Data(текст.utf8)))
        let ожидание = try json(#require(пример["выход"]))
        #expect(результат == ожидание, "\(имя) → \(текст)")
        // Во всех четырёх правилах версии 1 перестановка сторон сохраняет исход.
        var обмен = try #require(пример["вход"] as? [String: Any])
        let левый = обмен["левый"]
        обмен["левый"] = обмен["правый"]
        обмен["правый"] = левый
        let обратный = String(decoding: try json(обмен), as: UTF8.self)
        let повтор = try AutomationExecutor.выполнить(программа, вход: .текст(обратный), пределы: .init())
        #expect(повтор.результат == ответ.результат, "\(имя)")
    }
}
