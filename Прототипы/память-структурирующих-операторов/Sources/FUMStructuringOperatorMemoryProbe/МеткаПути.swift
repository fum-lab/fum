import Foundation
import FUMStructuringOperatorMemory
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// Стенд с адресуемым приёмником. Само появление записи у приёмника и есть эффект.
// Чтение и публикация разделены. Повтор никогда не получает вызываемую операцию записи.
private struct СтендМетки {
  let каталог: URL

  func обмен(_ режим: String, ключ: String, пакет: String, граф: (String) throws -> String) throws
    -> (ответ: Data, отпечатокКвитанции: String) {
    let замок = try FUMStructuringOperatorMemoryProbe.закрытыйКаталог(каталог)
    defer { try? замок.close() }
    // Архив и стенд могут быть одним каталогом. Повтор совместим с уже открытым чтением.
    guard flock(замок.fileDescriptor, режим == "шаг" ? LOCK_EX : LOCK_SH) == 0 else {
      throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
    let каналы = [("намерения", "заявить"), ("приёмник", "применить"), ("квитанции", "подтвердить")]
    let файлы = try каналы.map { канал, _ in
      let путь = каталог.appendingPathComponent(канал, isDirectory: true)
      try FUMStructuringOperatorMemoryProbe.закрытыйКаталог(путь).close()
      return путь.appendingPathComponent(ключ)
    }
    let сообщения = каналы.map { _, имя in Data("[\"\(имя)\",\(пакет)]".utf8) }
    let эталон = сообщения.map { sha256Digest($0) }
    func наблюдать() throws -> [String] {
      try файлы.map { файл in
        do { return sha256Digest(try ВоспроизводимыйГраф.байтыЗаписи(файл, ожидается: nil)) }
        catch let ошибка as POSIXError where ошибка.code == .ENOENT { return "" }
      }
    }
    let до = try наблюдать()
    let запрос = "[\(try строкаJSON(режим)),\(try строкаJSON(эталон)),\(try строкаJSON(до))]"
    let ответ = try граф(запрос)
    let решение = try JSONDecoder().decode([String].self, from: Data(ответ.utf8))
    guard решение.count == 2, решение[0] != "отказ" else {
      throw OperatorMemoryError.invalidFixture("Несогласованные записи действия")
    }
    if решение[1] != "читать" {
      guard режим == "шаг", let номер = каналы.firstIndex(where: { $0.1 == решение[1] }) else {
        throw OperatorMemoryError.invalidFixture("Нет права записи в этом режиме")
      }
      try ВоспроизводимыйГраф.опубликоватьБезЗамены(файлы[номер]) { временный in
        _ = try ВоспроизводимыйГраф.байтыЗаписи(временный, ожидается: сообщения[номер])
      }
      guard try ВоспроизводимыйГраф.байтыЗаписи(файлы[номер], ожидается: nil) == сообщения[номер]
      else { throw CocoaError(.fileReadCorruptFile) }
    }
    return (try каноническиеДанные(решение + [ключ]), эталон[2])
  }
}

func строкаJSON<T: Encodable>(_ значение: T) throws -> String {
  String(decoding: try каноническиеДанные(значение), as: UTF8.self)
}

extension FUMStructuringOperatorMemoryProbe {
  // Читаем только уже принятое решение. Не создаём ветвь из переданной на вход квитанции.
  static func меткаПути(_ а: [String]) throws {
    guard а.count == 9, ["шаг", "повтор"].contains(а[1]) else { throw CocoaError(.fileReadInvalidFileName) }
    func правило(_ имя: String) throws -> (String, (String) throws -> String) {
      try граф(URL(fileURLWithPath: а[2]).appendingPathComponent(имя).path, имя)
    }
    let адрес = try кореньВладельца(а[6], путь: а[7], правило: правило)
    let ветвь = try прочитатьВетвь(а[6], корень: адрес, правило: правило) { _ in try вводМетки(а[5]) }
    let итог = try обменМетки(а[1], ветвь: ветвь, программа: а[3], примеры: а[4], каталог: а[8], правило: правило)
    try FileHandle.standardOutput.write(contentsOf: итог.ответ + Data([10]))
  }

  private static func вводМетки(_ путь: String) throws -> Data {
    let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
    defer { try? файл.close() }
    return try КонечныйВвод.прочитать(файл, предел: ПределыИсполнения().байтовВхода)
  }

  static func обменМетки(_ режим: String, ветвь: ПровереннаяВетвь, программа: String,
    примеры файл: String, каталог: String, правило: ПравилоВетви
  ) throws -> (ответ: Data, отпечатокКвитанции: String) {
    let (корень, гость, ответ) = (ветвь.корень, ветвь.гость, ветвь.ответ)
    let основание = try [строкаJSON(корень), поле(гость, "0"), поле(ответ, "0"),
      поле(ответ, "2", "0", "1"), поле(гость, "1", "1")].joined(separator: ",")

    let (выпуск, путь) = try граф(программа, "путь-исправления")
    let примеры = try вводМетки(файл)
    let пример = try одинПример(примеры)
    let вход = try поле(пример, "вход")
    if let запись = ветвь.записьВхода {
      try сверитьВход(запись, ключ: поле(ответ, "2", "0"), вход: вход,
        правило: правило("сверить-вход-запуска").1)
    } else if режим == "шаг" {
      throw OperatorMemoryError.invalidFixture("Для действия нужна ветвь со свидетельством входа")
    }
    let поля = try [строкаJSON([выпуск, sha256Digest(примеры)]), поле(вход, "0"), поле(вход, "3"),
      поле(вход, "4"), поле(пример, "ожидание"), путь(вход)].joined(separator: ",")
    let (версияПрава, проверить) = try правило("право-метки")
    let команда = try проверить("[[\(основание)],\(поля)]")
    guard try поле(команда, "0") == "true" else {
      throw OperatorMemoryError.invalidFixture("Нет подтверждённого предложения метки")
    }
    let право = try JSONDecoder().decode([String].self, from: Data(поле(команда, "1").utf8))
    let ключ = sha256Digest(try каноническиеДанные(право.map { $0.precomposedStringWithCanonicalMapping }))
    let (версияШага, шаг) = try правило("шаг-внешнего-действия")
    let источник = try строкаJSON([корень, версияПрава, версияШага])
    let пакет = "[\(источник),\(команда)]"
    let стенд = СтендМетки(каталог: URL(fileURLWithPath: каталог, isDirectory: true))
    return try стенд.обмен(режим, ключ: ключ, пакет: пакет, граф: шаг)
  }
}
