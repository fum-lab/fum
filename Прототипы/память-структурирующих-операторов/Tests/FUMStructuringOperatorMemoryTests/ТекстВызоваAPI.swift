import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func текстВызоваAPIСовпадаетСЭталоном() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let пакеты = пакет.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("fuma/packages")
  let источник = пакеты.appendingPathComponent("текст-вызова-api/определение.json")
  let данные = try Data(contentsOf: источник)
  let ресурс = пакет.appendingPathComponent("Sources/FUMStructuringOperatorMemory/Определения/текст-вызова-api.json")
  #expect(try Data(contentsOf: ресурс) == данные)
  let определение = try ОпределениеОператора.разобрать(данные)

  let обычный = #"    try выполнить(&память, "Sample.read", { $0 })"#
  #expect(try Data(ТекстВызоваAPI(имя: "Sample.read", выражение: "{ $0 }").исходник().utf8) == Data(обычный.utf8))
  let изменяющий = #"    try выполнитьИзменение(&память, "Sample.change", { $0 += 1 })"#
  let ожидающий = """
      if #available(macOS 27.3, iOS 27.3, *) {
          try await выполнитьОжидание(&память, "Sample.wait", { $0 })
      } else {
          try обработать("Sample.wait") { _ in throw ПамятьAPI.Отказ.имя }
      }
  """
  let команда = #"    try обработать("Sample.view") { _ in "вид" }"#
  let недоступный = #"    try обработать("Sample.unavailable") { _ in throw ПамятьAPI.Отказ.имя }"#
  let случаи = [
    (#"{"имя":"Sample.read","выражение":"{ $0 }"}"#, обычный),
    (#"{"имя":"Sample.change","выражение":"{ $0 += 1 }","изменяет":true}"#, изменяющий),
    (#"{"имя":"Sample.wait","выражение":"{ $0 }","ожидает":true,"версия":"27.3","условие":"macOS 27.3, iOS 27.3"}"#, ожидающий),
    (#"{"имя":"Sample.view","команда":"    try обработать(\"Sample.view\") { _ in \"вид\" }","ожидает":true}"#,
     команда),
    (#"{"имя":"Sample.unavailable","доступен":false}"#, недоступный),
  ]
  for (вход, ожидается) in случаи {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    let текст = try JSONDecoder().decode(String.self, from: наблюдение.результат.исходныеБайты)
    #expect(Data(текст.utf8) == Data(ожидается.utf8))
  }

  let вывод: [String] = try выполнитьСкомпилированныйГрафAPI(определение, пакет: пакет, входы: случаи.map(\.0))
  #expect(вывод.map { Data($0.utf8) } == случаи.map { Data($0.1.utf8) })
}

private func выполнитьСкомпилированныйГрафAPI<Ответ: Decodable>(
  _ определение: ОпределениеОператора, пакет: URL, входы: [String]
) throws -> [Ответ] {
  let пакеты = пакет.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("fuma/packages")
  func загрузить(_ путь: String) throws -> Data {
    try Data(contentsOf: пакеты.appendingPathComponent(путь))
  }
  let Swift = try ВыпускSwiftНаFUMA.исходник(
    определение, выпуск: загрузить("соединение-строк-для-транслятора/программа-swift.json"),
    выражение: ОпределениеОператора.разобрать(загрузить("соединение-строк-для-транслятора/выражение-swift.json")),
    литералы: ОпределениеОператора.разобрать(загрузить("ограниченный-свифт-литерал/литерал-из-скаляров.json")))
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let вывод = try сборка.выполнить(исходник: Swift, запуск: #"""
    import Foundation
    for аргумент in CommandLine.arguments.dropFirst() {
      let вход = String(decoding: Data(base64Encoded: аргумент)!, as: UTF8.self)
      let ответ = try выполнитьГраф(вход)
      print(Data(ответ.utf8).base64EncodedString())
    }
    """#, аргументы: входы.map { Data($0.utf8).base64EncodedString() })
  return try вывод.split(separator: "\n").map { строка in
    let json = try #require(Data(base64Encoded: String(строка)))
    return try JSONDecoder().decode(Ответ.self, from: json)
  }
}

@Test func импортыВызоваAPIСохраняютМодульИПорядокЗависимостей() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/текст-вызова-api/импорты.json")
  let данные = try Data(contentsOf: источник)
  let ресурс = пакет.appendingPathComponent("Sources/FUMStructuringOperatorMemory/Определения/импорты-вызова-api.json")
  #expect(try Data(contentsOf: ресурс) == данные)
  #expect(try ТекстВызоваAPI.импорты(
    пространство: "FoundationEssentials", импорт: nil, foundationEssentials: false,
    зависимости: ["Swift"], импортыSDK: ["Swift", "Dispatch"]) == ["Foundation", "Swift", "Swift", "Dispatch"])
  let определение = try ОпределениеОператора.разобрать(данные)
  let случаи = [
    (#"{"пространство":"FoundationEssentials","foundationEssentials":true,"зависимости":["Darwin"],"импортыSDK":["Swift"]}"#,
     ["FoundationEssentials", "Darwin", "Swift"]),
    (#"{"пространство":"FoundationEssentials","foundationEssentials":false,"зависимости":["Swift"],"импортыSDK":["Swift","Dispatch"]}"#,
     ["Foundation", "Swift", "Swift", "Dispatch"]),
    (#"{"пространство":"Sample","импорт":"UIKit","foundationEssentials":false,"зависимости":[],"импортыSDK":[]}"#,
     ["UIKit"]),
    (#"{"пространство":"Sample","импорт":"","foundationEssentials":true,"зависимости":[],"импортыSDK":[]}"#,
     [""]),
  ]
  for (вход, ожидается) in случаи {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    #expect(try JSONDecoder().decode([String].self, from: наблюдение.результат.исходныеБайты) == ожидается)
  }
  let вывод: [[String]] = try выполнитьСкомпилированныйГрафAPI(определение, пакет: пакет, входы: случаи.map(\.0))
  #expect(вывод == случаи.map(\.1))
}
