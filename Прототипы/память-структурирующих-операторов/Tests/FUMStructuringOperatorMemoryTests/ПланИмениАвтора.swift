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
  func загрузить(_ путь: String) throws -> [String: Any] {
    let данные = try Data(contentsOf: пакеты.appendingPathComponent(путь))
    return try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
  }
  let папка = "соединение-строк-для-транслятора/"
  let план = try загрузить(папка + "план-имени-автора.json")
  let шаги = try #require(план["шаги"] as? [[String: Any]])
  let аргументы = try #require(шаги.first?["аргументы"] as? [String: Any])
  let граф = try #require(аргументы["граф"] as? [String: Any])
  var шагиВыпуска: [[String: Any]] = []
  var счётчик = 0
  var имена: [String: Int] = [:]
  func добавить(_ поля: [String: Any]) -> Int {
    let номер = счётчик
    счётчик += 1
    var запись = поля
    запись["номер"] = номер
    шагиВыпуска.append(запись)
    return номер
  }
  func разметить(_ значение: Any) throws -> Int {
    if let строка = значение as? String {
      return добавить(["вид": "строка", "значение": строка])
    }
    if let объект = значение as? [String: Any] {
      let поля = try объект.keys.sorted().map { ключ in
        ["ключ": ключ, "ссылка": try разметить(объект[ключ]!)] as [String: Any]
      }
      return добавить(["вид": "объект", "поля": поля])
    }
    let элементы = try #require(значение as? [Any])
    let операция = try #require(элементы.first as? String)
    if операция == "переменная" {
      let имя = try #require(элементы.dropFirst().first as? String)
      if имя == "вход" { return добавить(["вид": "вход"]) }
      return добавить(["вид": "переменная", "ссылка": try #require(имена[имя])])
    }
    let ссылки = try элементы.dropFirst().map(разметить)
    return добавить(["вид": "операция", "вызов": ["операция": операция, "ссылки": ссылки]])
  }
  for переменная in try #require(граф["переменные"] as? [[String: Any]]) {
    let имя = try #require(переменная["имя"] as? String)
    let ссылка = try разметить(#require(переменная["значение"]))
    имена[имя] = добавить(["вид": "связь", "ссылка": ссылка])
  }
  let результат = try разметить(#require(граф["результат"]))
  let входВыпуска = try JSONSerialization.data(withJSONObject: [
    "последовательность": шагиВыпуска, "результат": результат,
  ])
  var модуль = try загрузить(папка + "программа-swift.json")
  var определения = try #require(модуль["определения"] as? [[String: Any]])
  let выражение = try загрузить(папка + "выражение-swift.json")
  let шагВыражения = try #require((выражение["шаги"] as? [[String: Any]])?.first)
  let аргументыВыражения = try #require(шагВыражения["аргументы"] as? [String: Any])
  определения.append([
    "идентификатор": "выражение-swift", "версия": 1, "вход": "объект", "выход": "строка",
    "граф": try #require(аргументыВыражения["граф"]),
  ])
  let литералы = try загрузить("ограниченный-свифт-литерал/литерал-из-скаляров.json")
  определения += try #require(литералы["определения"] as? [[String: Any]])
  модуль["определения"] = определения
  let выпуск = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: модуль))
  let результатВыпуска = try AutomationExecutor.выполнить(выпуск, вход: .текст(String(decoding: входВыпуска, as: UTF8.self)))
  let Swift = try JSONDecoder().decode(String.self, from: результатВыпуска.результат.исходныеБайты)
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let входы = [
    #"{"прежнее":"","модель":"test","усилие":"low"}"#,
    #"{"прежнее":"FUM Codex [test; effort=low]","модель":"test","усилие":"low"}"#,
    #"{"прежнее":"старое","модель":"ёж\"\\","усилие":"\n"}"#,
    #"{"прежнее":"старое","модель":42,"усилие":"low"}"#,
    #"{"прежнее":"старое","модель":"test"}"#,
  ]
  let планFUMA = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: план))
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
