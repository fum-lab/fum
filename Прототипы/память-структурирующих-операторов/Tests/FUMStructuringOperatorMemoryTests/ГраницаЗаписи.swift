import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

@Suite struct ГраницаЗаписи {
  private var пакет: URL {
    URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .deletingLastPathComponent()
  }
  private func программа() throws -> Data {
    try Data(contentsOf: пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи/рамка.json"))
  }
  private let вход = #"{"ширина":320,"высота":200,"масштаб":2,"поколение":7,"резервная-ширина":100}"#
  private let ответ = #"{"высота":400,"поколение":7,"ширина":640}"#

  private func отказ(_ данные: Data, _ код: String) {
    let попытки: [() throws -> Void] = [
      { _ = try ВоспроизводимыйГраф(данные) },
      { _ = try ПереводГрафаВSwift.исходникИстории(данные) },
    ]
    for попытка in попытки {
      do { try попытка(); Issue.record("Допущен недоказанный граф") }
      catch let ошибка as ОшибкаИсполнения { #expect(ошибка.код == код) }
      catch { Issue.record("Неожиданный отказ \(error)") }
    }
  }

  @Test func обеВетвиДоИсполнения() {
    func граф(_ выражение: String) -> Data {
      Data(#"""
      {"схема":"fuma.воспроизводимый-граф.1","входы":{
        "датчик":{"тип":"целое","источник":"наблюдение"}},
        "граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей",
          "переменные":[],"результат":\#(выражение)}}
      """#.utf8)
    }
    let путь = #"["путь",["переменная","вход"],"датчик"]"#
    отказ(граф(путь), "нет-записи")
    отказ(граф(#"["если",["истина"],1,\#(путь)]"#), "нет-записи")
    отказ(граф(#"["если",["меньше",\#(путь),1],0,0]"#), "нет-записи")
    отказ(граф(#"["переменная","вход"]"#), "нет-записи")
    отказ(граф(#"["если",["истина"],1,"текст"]"#), "тип-графа")
    отказ(граф(#"["сложить",1,["ложь"]]"#), "тип-графа")
    отказ(граф(#"["путь",["переменная","вход"],"нет"]"#), "тип-графа")
    отказ(граф(#"["в-строку",1]"#), "тип-графа")
  }

  @Test func неподтверждённаяРезервнаяШирина() throws {
    var корень = try #require(JSONSerialization.jsonObject(with: программа()) as? [String: Any])
    var входы = try #require(корень["входы"] as? [String: [String: String]])
    входы["резервная-ширина"]?["источник"] = "наблюдение"
    корень["входы"] = входы
    отказ(try JSONSerialization.data(withJSONObject: корень), "нет-записи")
  }

  @Test func неиспользованныйДатчикИОтложеннаяАрифметика() throws {
    let данные = Data(#"""
      {"схема":"fuma.воспроизводимый-граф.1","входы":{
        "датчик":{"тип":"целое","источник":"наблюдение"},
        "выбор":{"тип":"логическое","источник":"запись"}},
        "граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей",
          "переменные":[],"результат":["если",["путь",["переменная","вход"],"выбор"],
            7,["сложить",9223372036854775807,1]]}}
      """#.utf8)
    let граф = try ВоспроизводимыйГраф(данные)
    let файл = пакет.appendingPathComponent(".build/выбор-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    #expect(throws: (any Error).self) {
      try граф.записать(#"{"выбор":true,"датчик":5}"#, в: файл)
    }
    let запись = try граф.записать(#"{"выбор":true}"#, в: файл)
    #expect(try граф.исполнить(запись) == "7")
  }

  @Test func записьПовторИПеревод() throws {
    let данные = try программа()
    let граф = try ВоспроизводимыйГраф(данные)
    let файл = пакет.appendingPathComponent(".build/граница-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    #expect(throws: (any Error).self) { try граф.записать("{}", в: файл) }
    #expect(throws: (any Error).self) {
      try граф.записать(вход.replacingOccurrences(of: "320", with: "true"), в: файл)
    }
    #expect(!FileManager.default.fileExists(atPath: файл.path))
    let запись = try граф.записать(вход, в: файл)
    let права = try FileManager.default.attributesOfItem(atPath: файл.path)[.posixPermissions] as? NSNumber
    #expect(права?.intValue == 0o600)
    #expect(try граф.исполнить(запись) == ответ)
    #expect(throws: (any Error).self) { try граф.записать(вход, в: файл) }
    #expect(throws: (any Error).self) { try граф.записать(вход, в: файл.appendingPathComponent("нет")) }
    let повтор = try ВоспроизводимыйГраф.открыть(файл)
    #expect(try повтор.граф.исполнить(повтор) == ответ)
    let иной = try ВоспроизводимыйГраф(Data(String(decoding: данные, as: UTF8.self)
      .replacingOccurrences(of: "умножить", with: "сложить").utf8))
    #expect(throws: ОшибкаИсполнения.self) { try иной.исполнить(запись) }
    let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
    let вывод = try сборка.повторить(ПереводГрафаВSwift.исходникИстории(данные), файл)
    #expect(вывод == ответ + "\n")
    try Data("{}".utf8).write(to: файл)
    #expect(throws: (any Error).self) { try ВоспроизводимыйГраф.открыть(файл) }
  }
}
