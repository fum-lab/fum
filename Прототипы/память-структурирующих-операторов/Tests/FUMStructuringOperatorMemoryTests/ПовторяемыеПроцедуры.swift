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

  @Test func хранитРедакцииВызоваБезПерезаписи() async throws {
    let правило = try ОпределениеОператора.разобрать(файл("привязать.json"))
    let память = try ПамятьВызововFUMA(проверка: правило)
    let первая = #"{"версия":1,"тело":["сложить",["?",0],2],"входы":[7]}"#
    let вторая = #"{"версия":1,"тело":["вычесть",["?",0],2],"входы":[7]}"#
    let адрес = try await память.добавить(первая)
    let копия = try JSONDecoder().decode(ПамятьВызововFUMA.Адрес.self, from: JSONEncoder().encode(адрес))
    let другой = try await память.добавить(вторая)
    #expect(адрес != другой)
    #expect(try await память.добавить(первая) == адрес)
    #expect(try await память.прочитать(копия) == #"[["сложить",["?",0],2],[7]]"#)
    #expect(try await память.прочитать(другой) == #"[["вычесть",["?",0],2],[7]]"#)
    await #expect(throws: ОшибкаИсполнения.self) {
      try await память.прочитать(копия, сверяя: вторая)
    }
    let пустая = try ПамятьВызововFUMA(проверка: правило)
    await #expect(throws: ОшибкаИсполнения.self) { try await пустая.прочитать(копия) }
    await #expect(throws: ОшибкаИсполнения.self) {
      try await память.добавить(#"{"версия":1,"тело":["массив",["?",1]],"входы":[0]}"#)
    }
    await #expect(throws: ОшибкаИсполнения.self) {
      try await память.добавить(первая + "," + вторая)
    }
    #expect(await память.числоЗаписей == 2)
  }

  @Test func переноситПоНезависимоПолученномуАдресу() async throws {
    let правило = try ОпределениеОператора.разобрать(файл("привязать.json"))
    let источник = try ПамятьВызововFUMA(проверка: правило)
    let приёмник = try ПамятьВызововFUMA(проверка: правило)
    let запись = #"{"версия":1,"тело":[["собрать","запустить"],[[0,1]]],"входы":["А"]}"#
    let адрес = try await источник.добавить(запись)
    let копия = try await источник.экспортировать(адрес)
    await #expect(throws: ОшибкаИсполнения.self) {
      try await приёмник.принять(копия.replacingOccurrences(of: "А", with: "Б"), по: адрес)
    }
    #expect(await приёмник.числоЗаписей == 0)
    let изменённое = String(decoding: try файл("привязать.json"), as: UTF8.self)
      .replacingOccurrences(of: "арность", with: "размер")
    let иная = try ПамятьВызововFUMA(проверка: .разобрать(Data(изменённое.utf8)))
    await #expect(throws: ОшибкаИсполнения.self) {
      try await иная.принять(копия, по: адрес)
    }
    #expect(await иная.числоЗаписей == 0)
    try await приёмник.принять(копия, по: адрес)
    let результат = try await приёмник.прочитать(адрес)
    #expect(результат == #"[[["собрать","запустить"],[[0,1]]],["А"]]"#)
  }

  #if !os(Windows)
  @Test func архивЗапросовСохраняетБайтыИОтвергаетПодмену() throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let архив = АрхивЗапросовFUMA.self
    let запрос = Data("{}".utf8)
    let ключ = try архив.сохранить(запрос, в: каталог)
    #expect(try архив.сохранить(запрос, в: каталог) == ключ)
    #expect(try архив.сохранить(Data("{} ".utf8), в: каталог) != ключ)
    #expect(try архив.прочитать(ключ, из: каталог) == запрос)
    for размер in [0, 505] {
      #expect(throws: ОшибкаИсполнения.self) {
        try архив.сохранить(Data(repeating: 32, count: размер), в: каталог)
      }
    }
    #expect(throws: ОшибкаИсполнения.self) { try архив.прочитать("../файл", из: каталог) }
    let путь = каталог.appendingPathComponent(String(ключ.dropFirst(7)))
    let подмена = Data("[]".utf8)
    try подмена.write(to: путь)
    #expect(throws: ОшибкаИсполнения.self) { try архив.прочитать(ключ, из: каталог) }
    #expect(throws: ОшибкаИсполнения.self) { try архив.сохранить(запрос, в: каталог) }
    #expect(try Data(contentsOf: путь) == подмена)
  }

  @Test func восстанавливаетПослеЗакрытияИПроверяетБайты() async throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let файл = каталог.appendingPathComponent("вызов")
    let правило = try ОпределениеОператора.разобрать(self.файл("привязать.json"))
    let запись = #"{"версия":1,"тело":["сложить",["?",0],2],"входы":[7]}"#
    let ссылка: Data
    do {
      let память = try ПамятьВызововFUMA(проверка: правило)
      let адрес = try await память.добавить(запись)
      try await память.сохранить(адрес, в: файл)
      ссылка = try JSONEncoder().encode(адрес)
      let другая = try await память.добавить(запись.replacingOccurrences(of: "7", with: "8"))
      await #expect(throws: POSIXError.self) { try await память.сохранить(другая, в: файл) }
    }
    let адрес = try JSONDecoder().decode(ПамятьВызововFUMA.Адрес.self, from: ссылка)
    let читатель = try ПамятьВызововFUMA(проверка: правило)
    try await читатель.восстановить(адрес, из: файл)
    #expect(try await читатель.прочитать(адрес) == #"[["сложить",["?",0],2],[7]]"#)
    let ссылкаНаФайл = каталог.appendingPathComponent("ссылка")
    try FileManager.default.createSymbolicLink(at: ссылкаНаФайл, withDestinationURL: файл)
    await #expect(throws: POSIXError.self) { try await читатель.восстановить(адрес, из: ссылкаНаФайл) }
    let данные = try Data(contentsOf: файл)
    let новая = try ПамятьВызововFUMA(проверка: правило)
    for подмена in [данные + Data([32]), Data(данные.dropLast()), Data(запись.replacingOccurrences(of: "7", with: "8").utf8)] {
      try подмена.write(to: файл)
      await #expect(throws: ОшибкаИсполнения.self) { try await новая.восстановить(адрес, из: файл) }
    }
    #expect(await новая.числоЗаписей == 0)
  }
  #endif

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
