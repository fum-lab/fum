import Foundation
import Testing
import FUMStructuringOperatorMemory

@Suite struct ПовторяемыеПроцедуры {
  private struct Кандидат: Decodable, Equatable {
    let виды: [String]
    let зависимости: [[Int]]
    let параметр: String
    let поддержка: Int
    let появления: [[String]?]
    let значения: [String?]
  }

  private func файл(_ имя: String) throws -> Data {
    var путь = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { путь.deleteLastPathComponent() }
    return try Data(contentsOf: путь.appendingPathComponent("fuma/packages/vyidelyatj-proceduryi/").appendingPathComponent(имя))
  }

  private func исполнить(_ имя: String, _ вход: Data) throws -> Data {
    let программа = try ОпределениеОператора.разобрать(файл(имя))
    let итог = try AutomationExecutor.выполнить(программа, вход: .текст(String(decoding: вход, as: UTF8.self)))
    guard case .текст(let ответ) = итог.результат else { throw POSIXError(.EINVAL) }
    return Data(ответ.utf8)
  }

  @Test func проверяетВложенныеСсылкиДоВыдачиТела() throws {
    func связать(_ тело: String) throws -> String {
      let запись = #"{"версия":1,"тело":\#(тело),"входы":[7]}"#
      let вход = #"{"эталон":\#(запись),"вызов":\#(запись)}"#
      return String(decoding: try исполнить("привязать.json", Data(вход.utf8)), as: UTF8.self)
    }
    let повтор = #"["сложить",["?",0],["?",0]]"#
    #expect(try связать(повтор) == "[\(повтор),[7]]")
    for тело in [
      #"["массив",{"поле":["?",1]}]"#,
      #"["сложить",["?",0],["умножить",["?",-1],2]]"#,
      #"["массив",["массив",["@",0]]]"#,
      #"["если",["истина"],1,["?"]]"#
    ] {
      #expect(try связать(тело) == "null")
    }
  }

  @Test func обнаруживаетПовторСИсточникамиИПеременнымВходом() throws {
    let ответ = try исполнить("найти.json", файл("наблюдения.json"))
    let кандидаты = try JSONDecoder().decode([Кандидат?].self, from: ответ).compactMap { $0 }
    let кандидат = try #require(кандидаты.first)
    #expect(кандидаты.count == 1)
    #expect(кандидат.виды == ["собрать", "запустить", "проверить"])
    #expect(кандидат.зависимости == [[0, 1], [1, 2]])
    #expect(кандидат.параметр == "вход-первого-шага")
    #expect(кандидат.поддержка == 2)
    #expect(кандидат.появления.compactMap { $0 } == [["а1", "а2", "а3"], ["б1", "б2", "б3"]])
    #expect(кандидат.значения.compactMap { $0 } == ["исходники-А", "исходники-Б"])
  }

  @Test func проверяетНаОтложеннойТрассеИОтклоняетРазрывСвязи() throws {
    let обучение = try исполнить("найти.json", файл("наблюдения.json"))
    let объекты = try #require(JSONSerialization.jsonObject(with: обучение) as? [Any])
    let кандидат = try #require(объекты.compactMap { $0 as? [String: Any] }.first)
    let проверки = try #require(JSONSerialization.jsonObject(with: файл("контроль.json")) as? [[String: Any]])
    var итоги: [Bool] = []
    for проверка in проверки {
      let события = try #require(проверка["события"])
      let вход = try JSONSerialization.data(withJSONObject: ["кандидат": кандидат, "события": события])
      итоги.append(try JSONDecoder().decode(Bool.self, from: исполнить("проверить.json", вход)))
    }
    #expect(итоги == [true, false, false])
  }

  @Test func отклоняетДвойнойАдресИВыходЗаПределОкна() throws {
    let источник = try #require(JSONSerialization.jsonObject(with: файл("наблюдения.json")) as? [String: Any])
    let события = try #require(источник["события"] as? [[String: Any]])
    var двойнойАдрес = события
    двойнойАдрес[3]["id"] = события[0]["id"]
    for вход in [двойнойАдрес, события + события] {
      let байты = try JSONSerialization.data(withJSONObject: ["события": вход])
      do {
        _ = try исполнить("найти.json", байты)
        Issue.record("Ожидался отказ по границе входного контракта")
      } catch let ошибка as ОшибкаИсполнения {
        #expect(ошибка.код == "диапазон-JSON")
      }
    }
  }
}
