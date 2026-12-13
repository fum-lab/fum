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
    let скрытыйВызов = #"["вызвать","часы","сейчас",1,{}]"#
    отказ(граф(скрытыйВызов), "непроверенный-вызов")
    отказ(граф(#"["если",["истина"],1,\#(скрытыйВызов)]"#), "непроверенный-вызов")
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
    let файл = try каталогПродуктов().appendingPathComponent("выбор-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    #expect(throws: (any Error).self) {
      try граф.записать(#"{"выбор":true,"датчик":5}"#, в: файл)
    }
    let запись = try граф.записать(#"{"выбор":true}"#, в: файл)
    #expect(try граф.исполнить(запись) == "7")
  }

  @Test(arguments: [20, 50]) func сечениеДвухИсточников(яркость: Int) throws {
    let путь = пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи/два-источника.json")
    let данные = try Data(contentsOf: путь)
    let граф = try ВоспроизводимыйГраф(данные)
    let файл = try каталогПродуктов().appendingPathComponent("сечение-\(UUID()).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    let вход = #"{"яркость":\#(яркость),"порог":7,"версияПризнака":"v1","прежнийВывод":9}"#
    _ = try граф.записать(вход, в: файл)
    let запись = try ВоспроизводимыйГраф.открыть(файл)
    let отчёт = try запись.повторитьССечением()
    #expect(отчёт.используются == ["порог", "яркость"])
    #expect(отчёт.толькоЗаписаны == ["версияПризнака", "прежнийВывод"])
    #expect(отчёт.неЗаписаны == ["кадр"])
    #expect(отчёт.пересчёт == (яркость == 20 ? "0" : "7"))
    try проверитьОтчёт(["повторить-с-сечением", файл.path], отчёт)
    #expect(отчёт.запись.contains(#""прежнийВывод":9"#))
    var объект = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
    var поля = try #require(объект["входы"] as? [String: [String: String]])
    поля["порог"]?["источник"] = "наблюдение"
    объект["входы"] = поля
    отказ(try JSONSerialization.data(withJSONObject: объект), "нет-записи")
  }

  @Test func сечениеДвухИсточниковПовторяетОтКадра() throws {
    let каталог = пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи")
    let данные = try Data(contentsOf: каталог.appendingPathComponent("кадр-и-датчик.json"))
    let граф = try ВоспроизводимыйГраф(данные)
    let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)
    let исходник = try ПереводГрафаВSwift.исходникИстории(данные)
    let варианты: [(UInt32, Int, String)] = [
      (0xAA00_0032, 50, "1"), (0xAA00_0032, 51, "0"), (0xAA00_0031, 50, "0")
    ]
    let файлы = try варианты.map { _ in
      try каталогПродуктов().appendingPathComponent("кадр-\(UUID().uuidString).json")
    }
    defer { for файл in файлы { try? FileManager.default.removeItem(at: файл) } }
    var байтыАрхивов: [Data] = []
    for ((пиксель, порог, ожидается), файл) in zip(варианты, файлы) {
      let вход = #"{"кадр":\#(пиксель),"порог":\#(порог),"прежнийВывод":9}"#
      _ = try граф.записать(вход, в: файл)
      байтыАрхивов.append(try Data(contentsOf: файл))
      let запись = try ВоспроизводимыйГраф.открыть(файл)
      let отчёт = try запись.повторитьССечением()
      #expect(отчёт.используются == ["кадр", "порог"])
      #expect(отчёт.толькоЗаписаны == ["прежнийВывод"])
      #expect(отчёт.неЗаписаны.isEmpty)
      #expect(отчёт.пересчёт == ожидается)
      #expect(отчёт.запись.contains(#""прежнийВывод":9"#))
      try проверитьОтчёт(["повторить-с-сечением", файл.path], отчёт)
    }
    #expect(try сборка.повторить(исходник, файлы) == варианты.map { $0.2 + "\n" }.joined())
    #expect(try файлы.map { try Data(contentsOf: $0) } == байтыАрхивов)
    for поле in ["кадр", "порог"] {
      var объект = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
      var входы = try #require(объект["входы"] as? [String: [String: String]])
      входы[поле]?["источник"] = "наблюдение"
      объект["входы"] = входы
      отказ(try JSONSerialization.data(withJSONObject: объект), "нет-записи")
    }
    let усечённый = try каталогПродуктов().appendingPathComponent("утраченный-вход-\(UUID().uuidString).json")
    for вход in [#"{"порог":50,"прежнийВывод":9}"#, #"{"кадр":50,"прежнийВывод":9}"#] {
      #expect(throws: ОшибкаИсполнения.self) { try граф.записать(вход, в: усечённый) }
      #expect(!FileManager.default.fileExists(atPath: усечённый.path))
    }
  }

  @Test func доступноеСечениеСравниваетПрограммыБезНовогоНаблюдения() throws {
    let каталог = пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи")
    let кандидатURL = каталог.appendingPathComponent("кадр-и-датчик.json")
    let данныеКандидата = try Data(contentsOf: кандидатURL)
    let кандидат = try ВоспроизводимыйГраф(данныеКандидата)
    let прежний = try ВоспроизводимыйГраф(Data(contentsOf: каталог.appendingPathComponent("два-источника.json")))
    let безКадра = try каталогПродуктов().appendingPathComponent("без-кадра-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: безКадра) }
    _ = try прежний.записать(#"{"яркость":50,"порог":50,"версияПризнака":"v1","прежнийВывод":9}"#, в: безКадра)
    let байты = try Data(contentsOf: безКадра)
    let запись = try ВоспроизводимыйГраф.открыть(безКадра)
    let пробел = try запись.сравнитьСДоступнымСечением(с: кандидат)
    #expect(пробел.отсутствуют == ["кадр"])
    #expect(пробел.доступны == ["порог", "прежнийВывод"])
    #expect(пробел.несовместимы.isEmpty && пробел.сравнение == nil)
    try проверитьОтчёт(["сравнить-с-доступным-сечением", безКадра.path, кандидатURL.path], пробел)
    #expect(try Data(contentsOf: безКадра) == байты)

    var расширенная = try #require(JSONSerialization.jsonObject(with: данныеКандидата) as? [String: Any])
    var поля = try #require(расширенная["входы"] as? [String: [String: String]])
    поля["версияПризнака"] = ["тип": "строка", "источник": "запись"]
    расширенная["входы"] = поля
    let сКадром = try каталогПродуктов().appendingPathComponent("с-кадром-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: сКадром) }
    let пиксель: UInt32 = 0xAA00_0032
    let полныйГраф = try ВоспроизводимыйГраф(JSONSerialization.data(withJSONObject: расширенная))
    _ = try полныйГраф.записать(#"{"кадр":\#(пиксель),"порог":50,"прежнийВывод":9,"версияПризнака":"v1"}"#, в: сКадром)
    let полныеБайты = try Data(contentsOf: сКадром)
    let полная = try ВоспроизводимыйГраф.открыть(сКадром)
    let отчёт = try полная.сравнитьСДоступнымСечением(с: кандидат)
    #expect(отчёт.отсутствуют.isEmpty && отчёт.несовместимы.isEmpty)
    #expect(отчёт.внеСечения == ["версияПризнака"])
    let пара = try #require(отчёт.сравнение)
    #expect(пара.совпадают)
    guard case .ответ("1") = пара.кандидат else {
      Issue.record("Ожидалось решение из сохранённого кадра и порога")
      return
    }
    #expect(throws: ОшибкаИсполнения.self) { try полная.сравнить(с: кандидат) }
    try проверитьОтчёт(["сравнить-с-доступным-сечением", сКадром.path, кандидатURL.path], отчёт)
    поля["прежнийВывод"]?["тип"] = "строка"
    расширенная["входы"] = поля
    let инойТип = try ВоспроизводимыйГраф(JSONSerialization.data(withJSONObject: расширенная))
    let несовпадение = try полная.сравнитьСДоступнымСечением(с: инойТип)
    #expect(несовпадение.отсутствуют.isEmpty && несовпадение.несовместимы == ["прежнийВывод"])
    #expect(несовпадение.сравнение == nil)
    #expect(try Data(contentsOf: сКадром) == полныеБайты)
  }

  @Test func предпросмотрУтратыРазличаетПрограммыПоСохранённымПолям() throws {
    let каталог = пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи")
    let камераURL = каталог.appendingPathComponent("кадр-и-датчик.json")
    let камера = try ВоспроизводимыйГраф(Data(contentsOf: камераURL))
    let датчикJSON = #"{"схема":"fuma.воспроизводимый-граф.1","входы":{"порог":{"тип":"целое","источник":"запись"}},"граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":["путь",["переменная","вход"],"порог"]}}"#
    let датчикДанные = Data((датчикJSON + String(repeating: " ", count: 4096)).utf8)
    let датчик = try ВоспроизводимыйГраф(датчикДанные)
    let файл = try каталогПродуктов().appendingPathComponent("граница-утраты-\(UUID().uuidString).json")
    let список = файл.appendingPathExtension("поля")
    let датчикURL = файл.appendingPathExtension("датчик")
    defer {
      for путь in [файл, список, датчикURL] { try? FileManager.default.removeItem(at: путь) }
    }
    _ = try камера.записать(#"{"кадр":50,"порог":50,"прежнийВывод":9}"#, в: файл)
    let до = try Data(contentsOf: файл)
    let запись = try ВоспроизводимыйГраф.открыть(файл)
    let исключения = ["кадр", "прежнийВывод"]
    let отчёт = try запись.предпросмотрУтраты(исключения, кандидаты: [датчик])
    let точныйОтпечаток = sha256Digest(до)
    #expect(отчёт.отпечатокЗаписи == точныйОтпечаток)
    #expect(отчёт.исключаются == исключения)
    #expect(отчёт.проверки.count == 2)
    #expect(отчёт.проверки.map(\.доступенДо) == [true, true])
    #expect(отчёт.проверки.map(\.доступенПосле) == [false, true])
    #expect(отчёт.проверки[0].утраченныеЧтения == ["кадр"])
    #expect(отчёт.проверки[0].недостаётПосле == исключения)
    #expect(отчёт.проверки[1].недостаётПосле.isEmpty)
    #expect(throws: ОшибкаИсполнения.self) { try запись.предпросмотрУтраты(["нетВАрхиве"], кандидаты: []) }
    try JSONEncoder().encode(исключения).write(to: список, options: .withoutOverwriting)
    try датчикДанные.write(to: датчикURL, options: .withoutOverwriting)
    try проверитьОтчёт(["предпросмотр-утраты", файл.path, список.path, датчикURL.path], отчёт)
    #expect(try Data(contentsOf: файл) == до)
    #expect(try камера.исполнить(запись) == "1")
    let другаяЗапись = try камера.записать(
      #"{"кадр":51,"порог":50,"прежнийВывод":9}"#, в: файл.appendingPathExtension("другая"))
    defer { try? FileManager.default.removeItem(at: файл.appendingPathExtension("другая")) }
    let другойОтчёт = try другаяЗапись.предпросмотрУтраты(исключения, кандидаты: [датчик])
    #expect(другойОтчёт.отпечатокЗаписи != отчёт.отпечатокЗаписи)
    let флаг = "--отпечаток=\(отчёт.отпечатокЗаписи)"
    try FileManager.default.setAttributes([.posixPermissions: 0o400], ofItemAtPath: файл.path)
    try проверитьОтчёт(["предпросмотр-утраты", флаг, файл.path, список.path, датчикURL.path], отчёт)
    let инструмент = try каталогПродуктов().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    let подмена = try ЗапускПроверки(инструмент, [
      "предпросмотр-утраты", флаг, файл.appendingPathExtension("другая").path, список.path, датчикURL.path,
    ], папка: пакет)
    #expect(подмена.код != 0)
    let диагностика = try JSONSerialization.jsonObject(with: подмена.вывод) as? [String: String]
    #expect(диагностика?["код"] == "отпечаток-записи")
    let прежний = try ЗапускПроверки(инструмент, [
      "предпросмотр-утраты", файл.path, список.path, датчикURL.path,
    ], папка: пакет)
    try #require(прежний.код == 0)
    let отпечатокОтчёта = sha256Hex(прежний.вывод)
    let сверка = ["предпросмотр-утраты", "--сверить-отчёт=sha256:\(отпечатокОтчёта)", файл.path, список.path]
    let совпадение = try ЗапускПроверки(инструмент, сверка + [датчикURL.path], папка: пакет)
    #expect(совпадение.код == 0 && совпадение.вывод == прежний.вывод)
    let безКандидата = try ЗапускПроверки(инструмент, сверка, папка: пакет)
    #expect(безКандидата.код != 0)
    let отказСверки = try JSONSerialization.jsonObject(with: безКандидата.вывод) as? [String: String]
    #expect(отказСверки?["код"] == "отпечаток-отчёта")
    #expect(try Data(contentsOf: файл) == до)
    try проверитьУтратуНаСинтетическойКопии(
      исходник: файл, поля: список, кандидат: датчикURL, инструмент: инструмент,
      отчёт: отчёт, отпечатокОтчёта: отпечатокОтчёта, графДатчика: датчик)
  }

  private func проверитьУтратуНаСинтетическойКопии(
    исходник: URL, поля: URL, кандидат: URL, инструмент: URL,
    отчёт: ВоспроизводимыйГраф.ПредпросмотрУтраты, отпечатокОтчёта: String,
    графДатчика: ВоспроизводимыйГраф
  ) throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent("fum-loss-\(UUID())")
    let файлы = FileManager.default
    try файлы.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? файлы.removeItem(at: каталог) }
    let архив = каталог.appendingPathComponent("архив.json")
    let копия = каталог.appendingPathComponent("копия.json")
    try файлы.copyItem(at: исходник, to: архив)
    try файлы.copyItem(at: исходник, to: копия)
    let до = try ВоспроизводимыйГраф.открыть(архив).сравнитьСДоступнымСечением(с: графДатчика)
    let ответДо = try #require(до.сравнение).кандидат
    let остаток = каталог.appendingPathComponent("остаток.json")
    let выпуск = "--выпустить=\(остаток.path)"
    let вход = [архив.path, поля.path, кандидат.path]
    let безСверки = try ЗапускПроверки(инструмент, ["предпросмотр-утраты", выпуск] + вход, папка: пакет)
    #expect(безСверки.код != 0)
    #expect(!файлы.fileExists(atPath: остаток.path))
    let команда = ["предпросмотр-утраты", "--отпечаток=\(отчёт.отпечатокЗаписи)",
      "--сверить-отчёт=sha256:\(отпечатокОтчёта)", выпуск] + вход
    let сбойЗаписи = try ЗапускПроверки(URL(fileURLWithPath: "/bin/sh"), [
      "-c", #"trap '' XFSZ; ulimit -f 1 || exit 99; exec "$@""#, "sh", инструмент.path,
    ] + команда, папка: пакет)
    #expect(сбойЗаписи.код == 1)
    try #require(!файлы.fileExists(atPath: остаток.path))
    #expect(Set(try файлы.contentsOfDirectory(atPath: каталог.path)) == ["архив.json", "копия.json"])
    let сверка = try ЗапускПроверки(инструмент, команда, папка: пакет)
    try #require(сверка.код == 0)
    let байтыОстатка = try Data(contentsOf: остаток)
    #expect(try ЗапускПроверки(инструмент, команда, папка: пакет).код != 0)
    #expect(try Data(contentsOf: остаток) == байтыОстатка)
    // Удаляются две явно перечисленные копии внутри созданного тестом каталога.
    for путь in [архив, копия] {
      try файлы.removeItem(at: путь)
      #expect(throws: (any Error).self) { try ВоспроизводимыйГраф.открыть(путь) }
    }
    #expect(try файлы.contentsOfDirectory(atPath: каталог.path) == ["остаток.json"])
    let после = try ВоспроизводимыйГраф.открыть(остаток)
    let прежнийГраф = try ВоспроизводимыйГраф.открыть(исходник).граф
    let недоступное = try после.сравнитьСДоступнымСечением(с: прежнийГраф)
    #expect(недоступное.отсутствуют == отчёт.проверки[0].недостаётПосле)
    #expect(недоступное.сравнение == nil)
    guard case .ответ(let текст) = ответДо else {
      Issue.record("Ожидался ответ графа датчика до утраты")
      return
    }
    #expect(try графДатчика.исполнить(после) == текст)
  }

  @Test func сравнениеНаЗаписиСохраняетОтказИНеПереписываетИсторию() throws {
    let данные = try программа()
    let исходный = try ВоспроизводимыйГраф(данные)
    let новый = try ВоспроизводимыйГраф(Data(String(decoding: данные, as: UTF8.self)
      .replacingOccurrences(of: "умножить", with: "сложить").utf8))
    let файл = try каталогПродуктов().appendingPathComponent("сравнение-\(UUID()).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    let ширина = Int.max / 2 + 1
    _ = try исходный.записать(вход.replacingOccurrences(of: "320", with: String(ширина)), в: файл)
    let до = try Data(contentsOf: файл)
    let запись = try ВоспроизводимыйГраф.открыть(файл)
    let пара = try запись.сравнить(с: новый)
    guard case .отказ(let ошибка) = пара.исходный, case .ответ(let текст) = пара.кандидат else {
      Issue.record("Ожидались исходное переполнение и успешный альтернативный расчёт")
      return
    }
    #expect(ошибка.код == "переполнение-JSON")
    #expect(текст == #"{"высота":202,"поколение":7,"ширина":\#(ширина + 2)}"#)
    #expect(!пара.совпадают)
    #expect(try запись.сравнить(с: исходный).совпадают)
    let несовместимый = try ВоспроизводимыйГраф(Data(String(decoding: данные, as: UTF8.self)
      .replacingOccurrences(of: "резервная-ширина", with: "другой-датчик").utf8))
    #expect(throws: ОшибкаИсполнения.self) { try запись.сравнить(с: несовместимый) }
    let путь = файл.appendingPathExtension("граф.json")
    try новый.программа.write(to: путь, options: .withoutOverwriting)
    defer { try? FileManager.default.removeItem(at: путь) }
    try проверитьОтчёт(["сравнить-графы", файл.path, путь.path], пара)
    #expect(throws: ОшибкаИсполнения.self) { try новый.исполнить(запись) }
    #expect(try Data(contentsOf: файл) == до)
  }

  private final class ПакетПроверки: NSObject {}

  private func каталогПродуктов() throws -> URL {
    #if os(macOS)
    let продукт = Bundle(for: ПакетПроверки.self).bundleURL
    #else
    let продукт = try #require(Bundle.main.executableURL)
    #endif
    return продукт.deletingLastPathComponent()
  }

  private func проверитьОтчёт(_ команда: [String], _ образец: some Encodable) throws {
    let инструмент = try каталогПродуктов().appendingPathComponent("FUMStructuringOperatorMemoryProbe")
    let запуск = try ЗапускПроверки(инструмент, команда, папка: пакет)
    try #require(запуск.код == 0)
    let отчёт = try JSONSerialization.jsonObject(with: запуск.вывод) as? NSDictionary
    let ожидание = try JSONSerialization.jsonObject(with: каноническиеДанные(образец)) as? NSDictionary
    #expect(try #require(отчёт) == #require(ожидание))
  }

  @Test func записьПовторИПеревод() throws {
    let данные = try программа()
    let граф = try ВоспроизводимыйГраф(данные)
    let файл = try каталогПродуктов().appendingPathComponent("граница-\(UUID().uuidString).json")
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

  @Test func вложенноеСогласованиеСохраняетПозицииВетвей() async throws {
    let первый = ["имя": "первый", "значение": ["путь", ["переменная", "вход"], "а"]] as [String: Any]
    let второй = ["имя": "второй", "значение": ["путь", ["переменная", "вход"], "б"]] as [String: Any]
    let третий = ["имя": "третий", "значение": ["путь", ["переменная", "вход"], "в"]] as [String: Any]
    // У правила порядок операндов меняет результат. Переставляются только вычисления.
    func согласовать(_ левый: String, _ правый: String) -> [Any] {
      ["сложить", ["умножить", ["переменная", левый], 10], ["переменная", правый]]
    }
    let внутренний = ["имя": "внутренний", "значение": согласовать("первый", "второй")] as [String: Any]
    let входы = ["а", "б", "в"].reduce(into: [String: [String: String]]()) {
      $0[$1] = ["тип": "целое", "источник": "запись"]
    }
    let сборка = try КомпиляцияГрафаДляПроверки(пакет: пакет)

    for (номер, порядок) in [[первый, второй, внутренний, третий],
                              [третий, второй, первый, внутренний]].enumerated() {
      let схема: [String: Any] = [
        "схема": "fuma.воспроизводимый-граф.1", "входы": входы,
        "граф": [
          "схема": "fuma.граф-JSON.2", "числа": "целые64-без-дробей", "переменные": порядок,
          "результат": согласовать("внутренний", "третий"),
        ],
      ]
      let данные = try JSONSerialization.data(withJSONObject: схема, options: [.sortedKeys])
      let граф = try ВоспроизводимыйГраф(данные)
      let файл = try каталогПродуктов().appendingPathComponent("согласование-\(UUID().uuidString).json")
      defer { try? FileManager.default.removeItem(at: файл) }
      _ = try граф.записать(#"{"а":2,"б":4,"в":7}"#, в: файл)
      let повтор = try ВоспроизводимыйГраф.открыть(файл)
      #expect(try повтор.граф.исполнить(повтор) == "247", "Порядок \(номер)")
      #expect(try await повтор.граф.исполнитьПараллельно(повтор) == "247", "Порядок \(номер)")
      let исходник = try ПереводГрафаВSwift.исходникИстории(данные)
      #expect(try сборка.повторить(исходник, файл) == "247\n", "Порядок \(номер)")
    }
  }

  @Test func параллельныйГрафСохраняетПервыйОтказИБюджет() async throws {
    let программа = Data(#"""
      {
        "схема": "fuma.воспроизводимый-граф.1", "входы": {},
        "граф": {
          "схема": "fuma.граф-JSON.2", "числа": "целые64-без-дробей",
          "переменные": [
            {"имя": "левый", "значение": "строка длиннее предела результата"},
            {"имя": "правый", "значение": ["сложить", 9223372036854775807, 1]}
          ],
          "результат": ["переменная", "правый"]
        }
      }
      """#.utf8)
    let граф = try ВоспроизводимыйГраф(программа)
    let файл = try каталогПродуктов().appendingPathComponent("отказы-ветвей-\(UUID().uuidString).json")
    defer { try? FileManager.default.removeItem(at: файл) }
    let запись = try граф.записать("{}", в: файл)
    let ограничение = ПределыИсполнения(байтовРезультата: 24)
    let сравнение = await #expect(throws: ОшибкаИсполнения.self) {
      try await граф.исполнитьПараллельно(запись, пределы: ограничение)
    }
    #expect(сравнение?.код == "предел-результата")
    for операций in 1...100 {
      let пределы = ПределыИсполнения(операций: операций)
      let первый = #expect(throws: ОшибкаИсполнения.self) { try граф.исполнить(запись, пределы: пределы) }
      let второй = await #expect(throws: ОшибкаИсполнения.self) {
        try await граф.исполнитьПараллельно(запись, пределы: пределы)
      }
      #expect(первый == второй, "Бюджет \(операций)")
    }
  }

  @Test func повторОтклоняетРазмерОтвергнутыйПриЗаписи() throws {
    let файл = пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи/размер-поверхности.json")
    var описание = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: файл)) as? [String: Any])
    var граф = try #require(описание["граф"] as? [String: Any])
    var результат = try #require(граф["результат"] as? [String: Any])
    результат["ширина"] = 999
    граф["результат"] = результат
    описание["граф"] = граф
    let каталог = try каталогПродуктов().appendingPathComponent("отказ-размера-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: каталог) }
    let журнал = try ЖурналРазмеровFUMA(
      программа: JSONSerialization.data(withJSONObject: описание), каталог: каталог)
    let отказ = #expect(throws: ОшибкаИсполнения.self) {
      try журнал.подтвердить(ширина: 640, высота: 400, масштаб: 2)
    }
    #expect(отказ?.код == "размер-поверхности")
    #expect(журнал.текущий == nil)
    let повтор = #expect(throws: ОшибкаИсполнения.self) {
      try ЖурналРазмеровFUMA.воспроизвести(каталог.appendingPathComponent("размер-1.json"))
    }
    #expect(повтор == отказ)
  }

  @Test func реальныйРазмерТребуетЗаписьИВоспроизводится() throws {
    let данные = try Data(contentsOf: пакет.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fuma/packages/граница-записи/размер-поверхности.json"))
    let каталог = try каталогПродуктов().appendingPathComponent("размеры-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: каталог) }
    let журнал = try ЖурналРазмеровFUMA(программа: данные, каталог: каталог)
    let первый = try журнал.подтвердить(ширина: 1280, высота: 220, масштаб: 2)
    #expect(первый.ширина == 1280 && первый.высота == 220 && первый.поколение == 1)
    #expect(try журнал.подтвердить(ширина: 1280, высота: 220, масштаб: 2) == первый)
    let второй = try журнал.подтвердить(ширина: 1601, высота: 221, масштаб: 1.5)
    #expect(второй.поколение == 2 && второй.масштаб == 1.5)
    #expect(try ЖурналРазмеровFUMA.воспроизвести(каталог.appendingPathComponent("размер-1.json")) == первый)
    #expect(try ЖурналРазмеровFUMA.воспроизвести(каталог.appendingPathComponent("размер-2.json")) == второй)
    let лишний = каталог.appendingPathComponent("незаявленный-вход.json")
    let профиль = try ВоспроизводимыйГраф(данные)
    #expect(throws: (any Error).self) {
      try профиль.записать(
        #"{"ширина":1601,"высота":221,"масштабБиты":"4609434218613702656","поколение":2,"видимость":true}"#,
        в: лишний)
    }
    #expect(!FileManager.default.fileExists(atPath: лишний.path))
    try Data().write(to: каталог.appendingPathComponent("размер-3.json"), options: .withoutOverwriting)
    #expect(throws: (any Error).self) { try журнал.подтвердить(ширина: 1700, высота: 300, масштаб: 2) }
    #expect(журнал.текущий == второй)
    // Возврат к прежней геометрии после пропущенного изменения уже не дубликат.
    #expect(throws: ОшибкаИсполнения.self) {
      try журнал.подтвердить(ширина: 1601, высота: 221, масштаб: 1.5)
    }
    #expect(throws: (any Error).self) { try журнал.подтвердить(ширина: 1800, высота: 300, масштаб: 2) }

    var определение = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
    var граф = try #require(определение["граф"] as? [String: Any])
    граф["результат"] = ["путь", ["переменная", "вход"], "видимость"]
    определение["граф"] = граф
    отказ(try JSONSerialization.data(withJSONObject: определение), "тип-графа")
  }
}

extension ГраницаЗаписи {
  @Test func статическаяСвязь() throws {
    let источник = try ВоспроизводимыйГраф(программа())
    func приёмник(_ тип: String) throws -> ВоспроизводимыйГраф {
      try ВоспроизводимыйГраф(Data(#"""
      {"схема":"fuma.воспроизводимый-граф.1","входы":{"x":{"тип":"\#(тип)","источник":"запись"}},
       "граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],
       "результат":{"x":["путь",["переменная","вход"],"x"]}}}
      """#.utf8))
    }
    let цель = try приёмник("целое")
    let текст = try приёмник("строка")
    for поля in [[:], ["x":"нет"], ["y":"ширина"], ["x":"ширина","y":"высота"]] {
      #expect(throws: ОшибкаИсполнения.self) { try источник.связать(с: цель, поля: поля) }
    }
    #expect(throws: ОшибкаИсполнения.self) { try источник.связать(с: текст, поля: ["x":"ширина"]) }
    let связь = try источник.связать(с: цель, поля: ["x":"ширина"])
    let файл = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let запись = try источник.записать(вход, в: файл)
    defer { try? FileManager.default.removeItem(at: файл) }
    #expect(try связь.следующийВход(запись) == #"{"x":640}"#)
    #expect(try связь.следующийВход(ВоспроизводимыйГраф.открыть(файл)) == #"{"x":640}"#)
    let второй = файл.appendingPathExtension("2")
    let продолжение = try цель.записать(связь.следующийВход(запись), в: второй)
    defer { try? FileManager.default.removeItem(at: второй) }
    #expect(try цель.исполнить(ВоспроизводимыйГраф.открыть(второй)) == #"{"x":640}"#)
    #expect(throws: ОшибкаИсполнения.self) { try связь.следующийВход(продолжение) }
    let память = try источник.записьВПамяти(вход)
    #expect(try память.отпечатокЗаписи == sha256Digest(Data(contentsOf: файл)))
    let итог = try связь.продолжить(память)
    #expect(try итог.отпечатокЗаписи == sha256Digest(Data(contentsOf: второй)))
    #expect(try цель.исполнить(итог) == #"{"x":640}"#)
    #expect(throws: ОшибкаИсполнения.self) { try связь.продолжить(итог) }
  }
}
