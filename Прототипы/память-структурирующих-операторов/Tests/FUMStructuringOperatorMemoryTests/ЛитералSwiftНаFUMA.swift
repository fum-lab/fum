import Foundation
import Testing

@testable import FUMStructuringOperatorMemory

@Test func литералыSwiftИзСкаляровВыпускаетFUMA() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/ограниченный-свифт-литерал/литерал-из-скаляров.json")
  let изСкаляров = try ОпределениеОператора.разобрать(Data(contentsOf: источник))

  func выпустить(_ вход: String, пределы: ПределыИсполнения = .init(),
                определение: ОпределениеОператора? = nil) throws -> String {
    let наблюдение = try AutomationExecutor.выполнить(определение ?? изСкаляров, вход: .текст(вход), пределы: пределы)
    guard case .текст(let json) = наблюдение.результат else {
      throw ОшибкаИсполнения("проверка-Swift", "Нужен JSON-литерал")
    }
    return try JSONDecoder().decode(String.self, from: Data(json.utf8))
  }

  let модуль = try JSONSerialization.jsonObject(with: Data(contentsOf: источник))
  var оболочка = try #require(модуль as? [String: Any])
  var шаги = try #require(оболочка["шаги"] as? [[String: Any]])
  var аргументы = try #require(шаги[0]["аргументы"] as? [String: Any])
  var граф = try #require(аргументы["граф"] as? [String: Any])
  var вызов = try #require(граф["результат"] as? [Any])
  вызов[2] = "swift-литерал-из-строки"
  граф["результат"] = вызов
  аргументы["граф"] = граф
  шаги[0]["аргументы"] = аргументы
  оболочка["шаги"] = шаги
  let изСтроки = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: оболочка))
  let исходнаяСтрока = #"e\#u{301}\#0"\🙂"#
  let входСтроки = String(decoding: try JSONEncoder().encode(исходнаяСтрока), as: UTF8.self)
  let литералИзСтроки = try выпустить(входСтроки, определение: изСтроки)
  #expect(литералИзСтроки == #""\u{000065}\u{000301}\u{000000}\u{000022}\u{00005c}\u{01f642}""#)

  // У кодировщика есть промежуточные значения крупнее готового литерала.
  // Изолируем границу выдачи JSON тождественным графом FUMA.
  граф["результат"] = ["переменная", "вход"]
  аргументы["граф"] = граф
  шаги[0]["аргументы"] = аргументы
  оболочка["шаги"] = шаги
  let выдача = try ОпределениеОператора.разобрать(JSONSerialization.data(withJSONObject: оболочка))
  // Две кавычки и десять байтов на скаляр. JSON экранирует кавычки и обратные косые.
  for (вход, количество) in [("[]", 0), ("[65]", 1), ("[0,34,92,1114111]", 4)] {
    let байтовSwift = 2 + 10 * количество
    let байтовJSON = 6 + 11 * количество
    let текст = try выпустить(вход)
    #expect(текст.utf8.count == байтовSwift)
    let json = String(decoding: try каноническиеДанные(текст), as: UTF8.self)
    #expect(json.utf8.count == байтовJSON)
    #expect(try выпустить(json, пределы: .init(байтовРезультата: байтовJSON), определение: выдача) == текст)
    do {
      _ = try выпустить(json, пределы: .init(байтовРезультата: байтовJSON - 1), определение: выдача)
      Issue.record("Принят результат при нехватке одного байта JSON")
    } catch let ошибка as ОшибкаИсполнения {
      #expect(ошибка.код == "предел-результата")
    }
  }


  let пустой = try выпустить("[]")
  let скаляры = "[0,10,34,92,65,101,769,55295,57344,128578,1114111]"
  let литерал = try выпустить(скаляры)
  #expect(пустой == #""""#)
  #expect(литерал == #""\u{000000}\u{00000a}\u{000022}\u{00005c}\u{000041}\u{000065}\u{000301}\u{00d7ff}\u{00e000}\u{01f642}\u{10ffff}""#)

  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let вывод = try сборка.выполнить(
    исходник: "let литералы = [\(пустой), \(литерал), \(литералИзСтроки)]\n",
    запуск: """
    for строка in литералы {
      print(строка.unicodeScalars.map { String($0.value) }.joined(separator: ","))
    }
    """,
    аргументы: [])
  #expect(Data(вывод.utf8) == Data(("\n" + скаляры.dropFirst().dropLast() + "\n101,769,0,34,92,128578\n").utf8))

  for вход in ["[-1]", "[55296]", "[57343]", "[1114112]", #"["42"]"#, "{}"] {
    #expect(throws: ОшибкаИсполнения.self) { try выпустить(вход) }
  }
  #expect(throws: ОшибкаИсполнения.self) {
    try выпустить(скаляры, пределы: .init(операций: 1))
  }
}

@Test func входнаяСтрокаРазбираетсяНаСкалярыБезНормализации() throws {
  let определение = try ОпределениеОператора.разобрать(Data(#"""
    {"схема":"fum.определение-оператора.2","идентификатор":"проба-скаляров","версия":1,"правила":[],"определения":[],
    "шаги":[{"идентификатор":"проба","оператор":"вычислить-JSON","аргументы":{"граф":{
    "схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей",
    "переменные":[],"результат":["скаляры-строки",["переменная","вход"]]}}}]}
    """#.utf8))

  func скаляры(_ вход: String) throws -> [Int] {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    guard case .текст(let json) = наблюдение.результат else {
      throw ОшибкаИсполнения("проверка-Swift", "Нужен массив скаляров")
    }
    return try JSONDecoder().decode([Int].self, from: Data(json.utf8))
  }

  #expect(try скаляры(#""e\u0301\u0000🙂""#) == [101, 769, 0, 128578])
  #expect(try скаляры(#""""#) == [])
  #expect(throws: ОшибкаИсполнения.self) { try скаляры("42") }
}

@Test func выраженияSwiftИзСсылокВыпускаетFUMA() throws {
  let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
  let источник = пакет.deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("fuma/packages/соединение-строк-для-транслятора/выражение-swift.json")
  let определение = try ОпределениеОператора.разобрать(Data(contentsOf: источник))

  func выпустить(_ вход: String) throws -> String {
    let наблюдение = try AutomationExecutor.выполнить(определение, вход: .текст(вход))
    guard case .текст(let json) = наблюдение.результат else {
      throw ОшибкаИсполнения("проверка-Swift", "Нужен JSON-литерал")
    }
    return try JSONDecoder().decode(String.self, from: Data(json.utf8))
  }

  let равенство = try выпустить(#"{"операция":"равно","ссылки":[0,1]}"#)
  let соединение = try выпустить(#"{"операция":"соединить-строки","ссылки":[2,3]}"#)
  let выбор = try выпустить(#"{"операция":"если","ссылки":[4,5,6]}"#)
  #expect(выбор == "try машина.узел { try машина.выбрать(try узел4(), { try узел5() }, { try узел6() }) }")
  let источникSwift = """
    import FUMStructuringOperatorMemory

    enum Контроль: Error { case выбрана }
    func выполнить(_ вход: String) throws -> String {
      try МашинаГрафаSwift.исполнить(вход, пределы: .init()) { машина, вход in
        func узел0() throws -> ЗначениеГрафаJSON { вход }
        func узел1() throws -> ЗначениеГрафаJSON { try машина.целое(7) }
        func узел2() throws -> ЗначениеГрафаJSON { try машина.строка("·") }
        func узел3() throws -> ЗначениеГрафаJSON {
          try машина.применить("массив", [машина.строка("a"), машина.строка("б")])
        }
        func узел4() throws -> ЗначениеГрафаJSON { \(равенство) }
        func узел5() throws -> ЗначениеГрафаJSON { \(соединение) }
        func узел6() throws -> ЗначениеГрафаJSON {
          throw Контроль.выбрана
        }
        return \(выбор)
      }
    }
    """
  let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
  let вывод = try сборка.выполнить(исходник: источникSwift, запуск: """
    print(try выполнить("7"))
    do { _ = try выполнить("8") }
    catch Контроль.выбрана { print("контроль") }
    """, аргументы: [])
  #expect(Data(вывод.utf8) == Data("\"a·б\"\nконтроль\n".utf8))
  #expect(try выпустить(#"{"операция":"соединить-массивы","ссылки":[]}"#)
    == "try машина.узел { try машина.применить(\"соединить-массивы\", []) }")
  func соединениеМассивов(_ число: Int) throws -> String {
    let ссылки = Array(repeating: 0, count: число)
    let вход = try JSONEncoder().encode(["операция": УзелОпределения.строка("соединить-массивы"),
                                         "ссылки": .массив(ссылки.map(УзелОпределения.целое))])
    return try выпустить(String(decoding: вход, as: UTF8.self))
  }
  #expect(try соединениеМассивов(64).components(separatedBy: "try узел0()").count == 65)
  #expect(throws: ОшибкаИсполнения.self) { try соединениеМассивов(65) }
  for неверный in [
    #"{"операция":"сложить","ссылки":[0,1]}"#,
    #"{"операция":"если","ссылки":[0,1]}"#,
    #"{"операция":"соединить","ссылки":[-1]}"#,
    #"{"операция":"соединить","ссылки":[4096]}"#,
    #"{"операция":"соединить","ссылки":["0()"]}"#,
    #"{"операция":"массив","ссылки":""}"#,
  ] {
    #expect(throws: ОшибкаИсполнения.self) { try выпустить(неверный) }
  }
}
