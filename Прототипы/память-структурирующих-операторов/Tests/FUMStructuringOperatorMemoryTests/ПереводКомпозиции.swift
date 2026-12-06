import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func переводКомпозицииСохраняетРезультатИБюджет() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let определение = try ОпределениеОператора.разобрать(
    Data(contentsOf: пакет.appendingPathComponent("Проверки/композиция/определение.json")))
  let вход = "{}"
  let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
  let ожидается = #"{"пара":[6,8],"три":[2,4,6]}"#
  #expect(наблюдение.результат == .текст(ожидается))

  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let предел = наблюдение.выполненоОпераций
  let ответ = try сборка.выполнить(определение, вход, пределы: .init(операций: предел))
  #expect(ответ == "значение\n" + ожидается + "\n")

  let отказ = try сборка.выполнить(определение, вход, пределы: .init(операций: предел - 1))
  #expect(отказ.hasPrefix("диагностика\n"))
  #expect(отказ.contains("предел-операций"))
}

@Test func переводКомпозицииПроверяетТипВхода() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let данные = try Data(contentsOf: пакет.appendingPathComponent("Проверки/композиция/определение.json"))
  var описание = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
  описание["шаги"] = [[
    "идентификатор": "расчёт", "оператор": "вычислить-JSON",
    "аргументы": [
      "граф": [
        "схема": "fuma.граф-JSON.2", "числа": "целые64-без-дробей", "переменные": [],
        "результат": ["вызвать", "место", "удвоение", 1, ["переменная", "вход"]],
      ],
    ],
  ]]
  let определение = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: описание))
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  #expect(try сборка.выполнить(определение, "7") == "значение\n14\n")
  let отказ = try сборка.выполнить(определение, #""семь""#)
  #expect(отказ.hasPrefix("диагностика\n"))
  #expect(отказ.contains("тип-входа-определения"))
}
