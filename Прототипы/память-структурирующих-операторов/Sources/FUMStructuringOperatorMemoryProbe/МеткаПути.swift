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

  private func открыть(_ путь: URL) throws -> FileHandle {
    let fd = open(путь.path, O_RDONLY | O_CLOEXEC | O_DIRECTORY | O_NOFOLLOW)
    guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
    let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    var свойства = stat()
    guard fstat(fd, &свойства) == 0, свойства.st_uid == getuid(), свойства.st_mode & 0o077 == 0
    else { throw OperatorMemoryError.invalidFixture("Нужен закрытый каталог стенда") }
    return файл
  }

  func обмен(_ режим: String, ключ: String, пакет: String, граф: (String) throws -> String) throws -> Data {
    let замок = try открыть(каталог)
    defer { try? замок.close() }
    guard flock(замок.fileDescriptor, LOCK_EX) == 0 else {
      throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
    let каналы = [("намерения", "заявить"), ("приёмник", "применить"), ("квитанции", "подтвердить")]
    let файлы = try каналы.map { канал, _ in
      let путь = каталог.appendingPathComponent(канал, isDirectory: true)
      try открыть(путь).close()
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
    return try каноническиеДанные(решение + [ключ])
  }
}

private func строкаJSON<T: Encodable>(_ значение: T) throws -> String {
  String(decoding: try каноническиеДанные(значение), as: UTF8.self)
}

extension FUMStructuringOperatorMemoryProbe {
  // Читаем только уже принятое решение. Не создаём ветвь из переданной на вход квитанции.
  static func меткаПути(_ а: [String]) throws {
    guard а.count == 9, ["шаг", "повтор"].contains(а[1]) else { throw CocoaError(.fileReadInvalidFileName) }
    func правило(_ имя: String) throws -> (String, (String) throws -> String) {
      try граф(URL(fileURLWithPath: а[2]).appendingPathComponent(имя).path, имя)
    }
    func прочитать(_ путь: String) throws -> Data {
      let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
      defer { try? файл.close() }
      return try КонечныйВвод.прочитать(файл, предел: ПределыИсполнения().байтовВхода)
    }
    func поле(_ запись: String, _ индексы: String...) throws -> String {
      try индексы.reduce(запись) { текст, индекс in
        guard let часть = try ОпределениеОператора.фрагментыJSON(текст.utf8)[индекс]
        else { throw CocoaError(.fileReadCorruptFile) }
        return часть
      }
    }

    let архив = URL(fileURLWithPath: а[6], isDirectory: true)
    let (версия, выбор) = try правило("выбор-границы-вызовов")
    let владелец = try ВыборГраницы(путь: а[7], начать: false, архив: архив, версия: версия, граф: выбор)
    guard let корень = try владелец.прочитать() else { throw CocoaError(.fileReadCorruptFile) }
    let (допуск, проверка) = try правило("допуск-границы-вызовов")
    let версии = try [правило("продолжить-вызовы").0, правило("граница-чтения-вызовов").0, допуск]
    let начало = try прочитать(а[5])
    _ = try ОпределениеОператора.фрагментыJSON(начало)
    let хост = try ГраницаВызовов(каталог: а[6], начало: String(decoding: начало, as: UTF8.self),
      версии: версии, граф: проверка)
    let связь = try ГраницаГостя(архив: архив, хост: хост, проверка: правило("связать-границу-гостя"))
    let адрес = try связь.прочитать(корень)
    guard let гость = связь.свидетельство else { throw CocoaError(.fileReadCorruptFile) }
    let ответ = try хост.прочитать(адрес).ответ
    let основание = try [строкаJSON(корень), поле(гость, "0"), поле(ответ, "0"),
      поле(ответ, "2", "0", "1"), поле(гость, "1", "1")].joined(separator: ",")

    let (выпуск, путь) = try граф(а[3], "путь-исправления")
    let примеры = try прочитать(а[4])
    guard String(decoding: примеры, as: UTF8.self).drop(while: { $0.isWhitespace }).first == "[",
          try ОпределениеОператора.фрагментыJSON(примеры).count == 1
    else { throw OperatorMemoryError.invalidFixture("Нужен один пример пути") }
    let пример = try поле(String(decoding: примеры, as: UTF8.self), "0")
    let вход = try поле(пример, "вход")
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
    let стенд = СтендМетки(каталог: URL(fileURLWithPath: а[8], isDirectory: true))
    let итог = try стенд.обмен(а[1], ключ: ключ, пакет: пакет, граф: шаг)
    try FileHandle.standardOutput.write(contentsOf: итог + Data([10]))
  }
}
