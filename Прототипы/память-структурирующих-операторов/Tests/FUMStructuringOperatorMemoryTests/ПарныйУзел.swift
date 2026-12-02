import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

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
