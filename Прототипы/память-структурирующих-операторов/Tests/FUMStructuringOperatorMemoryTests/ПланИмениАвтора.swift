import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func планИмениАвтораСовпадаетВИнтерпретатореИСкомпилированномГрафе() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/соединение-строк-для-транслятора/план-имени-автора.json")
  let определение = try ОпределениеОператора.разобрать(Data(contentsOf: источник))
  let случаи = [
    (
      #"{"прежнее":"","модель":"test","усилие":"low"}"#,
      #"{"действие":"предложить","до":"","ключ":"author.name","после":"FUM Codex [test; effort=low]"}"#
    ),
    (
      #"{"прежнее":"FUM Codex [test; effort=low]","модель":"test","усилие":"low"}"#,
      #"{"действие":"сохранить","до":"FUM Codex [test; effort=low]","ключ":"author.name","после":"FUM Codex [test; effort=low]"}"#
    ),
    (
      #"{"прежнее":"старое","модель":"ёж\"\\","усилие":"\n"}"#,
      #"{"действие":"предложить","до":"старое","ключ":"author.name","после":"FUM Codex [ёж\"\\; effort=\n]"}"#
    ),
  ]
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  for (вход, ожидание) in случаи {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    #expect(наблюдение.результат.исходныеБайты == Data(ожидание.utf8))
    let предел = ПределыИсполнения(операций: наблюдение.выполненоОпераций)
    let ответ = try сборка.выполнить(определение, вход, пределы: предел)
    #expect(Data(ответ.utf8) == Data(("значение\n" + ожидание + "\n").utf8))
    let тесный = ПределыИсполнения(операций: предел.операций - 1)
    do {
      _ = try AutomationExecutor.выполнить(определение, вход: .текст(вход), пределы: тесный)
      Issue.record("Ожидался отказ по бюджету операций")
    } catch let ошибка as ОшибкаИсполнения {
      #expect(ошибка.код == "предел-операций")
    }
    let отказ = try сборка.выполнить(определение, вход, пределы: тесный)
    #expect(отказ.hasPrefix("диагностика\n"))
    #expect(отказ.contains("предел-операций"))
  }
  for (вход, код) in [
    (#"{"прежнее":"старое","модель":42,"усилие":"low"}"#, "схема"),
    (#"{"прежнее":"старое","модель":"test"}"#, "путь-JSON"),
  ] {
    do {
      _ = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
      Issue.record("Ожидался отказ")
    } catch let ошибка as ОшибкаИсполнения {
      #expect(ошибка.код == код)
    }
    let отказ = try сборка.выполнить(определение, вход)
    #expect(отказ.hasPrefix("диагностика\n"))
    #expect(отказ.contains("\"код\":\"" + код + "\""))
  }
}

@Test func FUMAВыпускаетSwiftДляПланаИмениАвтора() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let пакеты = пакет.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("fuma/packages")
  func загрузить(_ путь: String) throws -> Data {
    try Data(contentsOf: пакеты.appendingPathComponent(путь))
  }
  let папка = "соединение-строк-для-транслятора/"
  let планFUMA = try ОпределениеОператора.разобрать(загрузить(папка + "план-имени-автора.json"))
  let Swift = try ВыпускSwiftНаFUMA.исходник(
    планFUMA, выпуск: загрузить(папка + "программа-swift.json"),
    выражение: ОпределениеОператора.разобрать(загрузить(папка + "выражение-swift.json")),
    литералы: ОпределениеОператора.разобрать(загрузить("ограниченный-свифт-литерал/литерал-из-скаляров.json")))
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let входы = [
    #"{"прежнее":"","модель":"test","усилие":"low"}"#,
    #"{"прежнее":"FUM Codex [test; effort=low]","модель":"test","усилие":"low"}"#,
    #"{"прежнее":"старое","модель":"ёж\"\\","усилие":"\n"}"#,
    #"{"прежнее":"старое","модель":42,"усилие":"low"}"#,
    #"{"прежнее":"старое","модель":"test"}"#,
  ]
  let точныйПредел = try AutomationExecutor.выполнить(планFUMA, вход: .текст(входы[0])).выполненоОпераций
  let наблюдение = try сборка.выполнить(исходник: Swift, запуск: #"""
    import FUMStructuringOperatorMemory
    let аргументы = CommandLine.arguments
    let предел = Int(аргументы[1])!
    func проверить(_ вход: String, _ пределы: ПределыИсполнения = .init()) throws {
      do { print(try выполнитьГраф(вход, пределы: пределы)) }
      catch let отказ as ОшибкаИсполнения { print(отказ.код) }
    }
    for вход in аргументы.dropFirst(2) { try проверить(вход) }
    try проверить(аргументы[2], .init(операций: предел))
    try проверить(аргументы[2], .init(операций: предел - 1))
    """#, аргументы: [String(точныйПредел)] + входы)
  #expect(наблюдение.split(separator: "\n").map(String.init) == [
    #"{"действие":"предложить","до":"","ключ":"author.name","после":"FUM Codex [test; effort=low]"}"#,
    #"{"действие":"сохранить","до":"FUM Codex [test; effort=low]","ключ":"author.name","после":"FUM Codex [test; effort=low]"}"#,
    #"{"действие":"предложить","до":"старое","ключ":"author.name","после":"FUM Codex [ёж\"\\; effort=\n]"}"#,
    "схема", "путь-JSON",
    #"{"действие":"предложить","до":"","ключ":"author.name","после":"FUM Codex [test; effort=low]"}"#,
    "предел-операций",
  ])
}
