import Foundation
import Testing
import FUMStructuringOperatorMemory

@Suite struct ТриИсполнителя {
  private func файл(_ имя: String) throws -> Data {
    var путь = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { путь.deleteLastPathComponent() }
    return try Data(contentsOf: путь.appendingPathComponent("fuma/packages/три-исполнителя/" + имя))
  }

  private func исполнить(_ имя: String, _ вход: String) throws -> String {
    let программа = try ОпределениеОператора.разобрать(файл(имя))
    let итог = try AutomationExecutor.выполнить(программа, вход: .текст(вход))
    guard case .текст(let ответ) = итог.результат else { throw POSIXError(.EINVAL) }
    return ответ
  }

  @Test func интерпретация() throws {
    struct Пример: Decodable { let вход: [Int]; let ответ: Int? }
    let случаи = try JSONDecoder().decode([Пример].self, from: файл("входы.json"))
    #expect(случаи.count == 9)
    for пример in случаи {
      if let число = пример.ответ {
        #expect(try исполнить("программа.json", String(describing: пример.вход)) == String(число))
      } else {
        do {
          _ = try исполнить("программа.json", String(describing: пример.вход))
          Issue.record("Ожидался отказ по диапазону")
        } catch let ошибка as ОшибкаИсполнения {
          #expect(ошибка.код == "диапазон-JSON")
        }
      }
    }
  }

  @Test func разностьПроверяетПереполнениеИНеизвестныйОперанд() throws {
    let текст = #"""
      {"схема":"fum.определение-оператора.1","идентификатор":"разность","версия":1,
       "правила":[],"шаги":[{"идентификатор":"расчёт","оператор":"вычислить-JSON",
       "аргументы":{"граф":{"схема":"fuma.граф-JSON.1","числа":"целые64-без-дробей",
       "переменные":[],"результат":["вычесть",["путь",["переменная","вход"],0],
                                             ["путь",["переменная","вход"],1]]}}}]}
      """#
    let программа = try ОпределениеОператора.разобрать(Data(текст.utf8))
    #expect(try AutomationExecutor.выполнить(программа, вход: .текст("[null,1]")).результат == .текст("null"))
    for вход in ["[9223372036854775807,-1]", "[-9223372036854775808,1]", "[0,-9223372036854775808]"] {
      let ошибка = #expect(throws: ОшибкаИсполнения.self) {
        try AutomationExecutor.выполнить(программа, вход: .текст(вход))
      }
      #expect(ошибка?.код == "переполнение-JSON")
    }
  }

  @Test func перевод() throws {
    struct Код: Decodable {
      struct Инструкция: Decodable {
        let операция: String?
        let операнды: [String]?
        let метка: String?
      }
      let wasm: [UInt8]
      let swift: String
      let arm64: String
      let arm64Инструкции: [Инструкция]
      let чистота: String
    }
    let вход = String(decoding: try файл("программа.json"), as: UTF8.self)
    let ответ = try исполнить("переводчик.json", вход)
    let код = try JSONDecoder().decode(Код.self, from: Data(ответ.utf8))
    #expect(try файл("Вычисление.swift") == Data(код.swift.utf8))
    #expect(try JSONDecoder().decode([UInt8].self, from: файл("модуль.json")) == код.wasm)
    #expect(код.arm64.contains("add x11, x0, x1\n  mul x0, x11, x2"))
    #expect(код.arm64Инструкции.count == 20)
    #expect(код.arm64Инструкции[12].операция == "add")
    #expect(код.arm64Инструкции[12].операнды == ["x11", "x0", "x1"])
    #expect(код.arm64Инструкции[16].метка == "Lrange")
    #expect(код.чистота == "чистая")
    #expect(код.wasm.starts(with: [0,97,115,109,1,0,0,0]))
    #expect(код.wasm.suffix(13) == [32,0,32,1,124,33,3,32,3,32,2,126,11])
    #expect(код.swift.contains("let t = a + b"))
    #expect(код.swift.contains("return t * c"))
    let другой = вход.replacingOccurrences(of: "сложить", with: "умножить")
    let второй = try JSONDecoder().decode(Код.self, from: Data(исполнить("переводчик.json", другой).utf8))
    #expect(второй.wasm.suffix(13) == [32,0,32,1,126,33,3,32,3,32,2,126,11])
    #expect(второй.swift.contains("let t = a * b"))
    #expect(второй.arm64.contains("mul x11, x0, x1\n  mul x0, x11, x2"))
    var объект = try #require(JSONSerialization.jsonObject(with: Data(вход.utf8)) as? [String: Any])
    var шаги = try #require(объект["шаги"] as? [[String: Any]])
    let аргументы = try #require(шаги[0]["аргументы"] as? [String: Any])
    var граф = try #require(аргументы["граф"] as? [String: Any])
    func сРезультатом(_ левый: String, _ правый: String) throws -> String {
      граф["результат"] = ["сложить", ["переменная", левый], ["переменная", правый]] as [Any]
      шаги[0]["аргументы"] = ["граф": граф]
      объект["шаги"] = шаги
      let данные = try JSONSerialization.data(withJSONObject: объект)
      return try исполнить("переводчик.json", String(decoding: данные, as: UTF8.self))
    }
    let обратный = try JSONDecoder().decode(Код.self, from: Data(сРезультатом("б", "узел").utf8))
    #expect(обратный.wasm.suffix(6) == [32,1,32,3,124,11])
    #expect(обратный.swift.contains("return b + t"))
    #expect(обратный.arm64.contains("add x0, x1, x11"))
    #expect(try файл("Вычисление.s") == Data(код.arm64.utf8))
    for (левый, правый, строка) in [
      ("узел", "узел", "add x0, x11, x11"),
      ("а", "б", "add x0, x0, x1"),
    ] {
      let ответ = try сРезультатом(левый, правый)
      let код = try JSONDecoder().decode(Код.self, from: Data(ответ.utf8))
      #expect(код.arm64.contains(строка))
    }
    #expect(try сРезультатом("нет", "узел") == #"{"статус":"неподдерживаемая-программа"}"#)
    for (до, после) in [("сложить","если"), ("1000000","1000001"), ("умножить","записать"),
                       ("целые64-без-дробей","другой"), ("\"в\"","\"узел\"")] {
      let чужой = вход.replacingOccurrences(of: до, with: после)
      let отказ = try исполнить("переводчик.json", чужой)
      #expect(отказ == #"{"статус":"неподдерживаемая-программа"}"#)
    }
  }
}
