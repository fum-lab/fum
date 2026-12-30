import Foundation
import FUMStructuringOperatorMemory
#if canImport(CryptoKit)
import CryptoKit
#endif
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

extension FUMStructuringOperatorMemoryProbe {
  static func закрытыйКаталог(_ путь: URL) throws -> FileHandle {
    let fd = open(путь.path, O_RDONLY | O_CLOEXEC | O_DIRECTORY | O_NOFOLLOW)
    guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
    let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    var свойства = stat()
    guard fstat(fd, &свойства) == 0, свойства.st_uid == getuid(), свойства.st_mode & 0o077 == 0
    else { throw OperatorMemoryError.invalidFixture("Нужен закрытый каталог владельца") }
    return файл
  }

  static func поле(_ запись: String, _ индексы: String...) throws -> String {
    try индексы.reduce(запись) { текст, индекс in
      guard let часть = try ОпределениеОператора.фрагментыJSON(текст.utf8)[индекс]
      else { throw CocoaError(.fileReadCorruptFile) }
      return часть
    }
  }

  static func ответВетви(_ адрес: String, _ свидетельство: String, _ ответ: String) -> String {
    "[\"\(адрес)\",\(свидетельство),\(ответ)]"
  }

  typealias ПравилоВетви = (String) throws -> (String, (String) throws -> String)
  typealias ПровереннаяВетвь = (корень: String, гость: String, ответ: String, цепь: String,
                                хост: ГраницаВызовов, адрес: String, ввод: Data, записьВхода: Data?)

  // Сохранение и действие всегда получают адрес от владельца.
  static func кореньВладельца(_ каталог: String, путь: String, правило: ПравилоВетви) throws -> String {
    let архив = URL(fileURLWithPath: каталог, isDirectory: true)
    let (версия, выбор) = try правило("выбор-границы-вызовов")
    let владелец = try ВыборГраницы(путь: путь, начать: false, архив: архив, версия: версия, граф: выбор)
    guard let корень = try владелец.прочитать() else { throw CocoaError(.fileReadCorruptFile) }
    return корень
  }

  static func прочитатьВетвь(_ каталог: String, корень: String, правило: ПравилоВетви,
    начало: (String) throws -> Data
  ) throws -> ПровереннаяВетвь {
    let архив = URL(fileURLWithPath: каталог, isDirectory: true)
    // Адрес из внешней записи сверяется до построения пути к началу.
    _ = try АрхивЗапросовFUMA.прочитать(корень, из: архив)
    let (допуск, проверка) = try правило("допуск-границы-вызовов")
    let версии = try [правило("продолжить-вызовы").0, правило("граница-чтения-вызовов").0, допуск]
    let ввод = try начало(корень)
    _ = try ОпределениеОператора.фрагментыJSON(ввод)
    let хост = try ГраницаВызовов(каталог: каталог, начало: String(decoding: ввод, as: UTF8.self),
      версии: версии, граф: проверка)
    let связь = try ГраницаГостя(архив: архив, хост: хост, проверка: правило("связать-границу-гостя"))
    let адрес = try связь.прочитать(корень)
    guard let гость = связь.свидетельство else { throw CocoaError(.fileReadCorruptFile) }
    let итог = try хост.прочитать(адрес)
    let номер = try поле(итог.ответ, "2", "0", "0")
    let запуск = try JSONDecoder().decode(String.self, from: Data(номер.utf8))
    return (корень, гость, итог.ответ, итог.цепь, хост, адрес, ввод, try записьВхода(запуск, архив: архив))
  }
}

extension FUMStructuringOperatorMemoryProbe {
  // Источники могут быть больше одного входа FUMA. Сверяем по частям и не заменяем
  // уже изданные файлы. У следа свой адрес — цепь строк вместе с LF.
  private static func материал(_ файл: URL, из входа: String?, проверка: (FileHandle) throws -> Void) throws {
    func открыть(_ путь: URL) throws -> FileHandle {
      let fd = open(путь.path, O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW)
      guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
      let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
      var ст = stat()
      guard fstat(fd, &ст) == 0, ст.st_mode & S_IFMT == S_IFREG else { throw CocoaError(.fileReadCorruptFile) }
      return файл
    }
    let источник = try входа.map { try открыть(URL(fileURLWithPath: $0)) }
    defer { try? источник?.close() }
    let прежний: FileHandle
    do { прежний = try открыть(файл) }
    catch let ошибка as POSIXError where ошибка.code == .ENOENT {
      guard let источник else { throw ошибка }
      try ВоспроизводимыйГраф.опубликоватьБезЗамены(файл) { адрес in
        let fd = open(адрес.path, O_CREAT | O_EXCL | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let новый = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        while let часть = try источник.read(upToCount: 65536), !часть.isEmpty {
          try новый.write(contentsOf: часть)
        }
        try новый.synchronize()
        try новый.seek(toOffset: 0)
        try проверка(новый)
        try новый.close()
      }
      return
    }
    defer { try? прежний.close() }
    try проверка(прежний)
    if let источник {
      try прежний.seek(toOffset: 0)
      while let часть = try источник.read(upToCount: 65536), !часть.isEmpty {
        guard try прежний.read(upToCount: часть.count) == часть else { throw CocoaError(.fileReadCorruptFile) }
      }
      guard try прежний.read(upToCount: 1) == nil else { throw CocoaError(.fileReadCorruptFile) }
    }
  }

  static func материалыВетви(_ а: [String]) throws {
    #if canImport(CryptoKit)
    let запись = а.count == 13 && а[1] == "сохранить"
    let поОтвету = а.count == 6 && а[1] == "по-результату"
    let поМетке = а.count == 7 && а[1] == "по-метке"
    let связать = а.count == 7 && а[1] == "связать-ответ"
    let поЗначению = а.count == 6 && а[1] == "по-ответу"
    guard запись || поОтвету || поМетке || связать || поЗначению || (а.count == 6 && а[1] == "сверить")
    else { throw CocoaError(.fileReadInvalidFileName) }
    func правило(_ имя: String) throws -> (String, (String) throws -> String) {
      try граф(URL(fileURLWithPath: а[2]).appendingPathComponent(имя).path, имя)
    }
    let каталог = URL(fileURLWithPath: а[5], isDirectory: true)
    let замок = try закрытыйКаталог(каталог)
    defer { try? замок.close() }
    guard flock(замок.fileDescriptor, запись ? LOCK_EX : LOCK_SH) == 0 else {
      throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
    func начало(_ корень: String) -> URL {
      каталог.appendingPathComponent("начало-" + корень)
    }
    let источник: Data?
    let корень: String
    let результат = (связать || поЗначению) ? try ОтветВетви(а[связать ? 6 : 4], связан: поЗначению) : nil
    if поЗначению, let результат {
      корень = результат.ссылка[1]
      источник = nil
    } else if поОтвету || поМетке {
      let данные = try ВоспроизводимыйГраф.байтыЗаписи(URL(fileURLWithPath: а[4]), ожидается: nil)
      let текст = String(decoding: данные, as: UTF8.self)
      let адрес = try поОтвету ? поле(текст, "0") : поле(текст, "1", "0", "0")
      корень = try JSONDecoder().decode(String.self, from: Data(адрес.utf8))
      источник = данные
    } else {
      корень = try кореньВладельца(а[3], путь: а[4], правило: правило)
      источник = nil
    }
    let ветвь = try прочитатьВетвь(а[3], корень: корень, правило: правило) { корень in
      try ВоспроизводимыйГраф.байтыЗаписи(запись ? URL(fileURLWithPath: а[6]) : начало(корень), ожидается: nil)
    }
    let запрос = try [строкаJSON(ветвь.корень), поле(ветвь.гость, "0"), поле(ветвь.гость, "1"),
      поле(ветвь.ответ, "0"), поле(ветвь.ответ, "2", "0"), строкаJSON(ветвь.цепь)].joined(separator: ",")
    let (_, состав) = try правило("материалы-ветви")
    let решение = try состав("[\(запрос)]")
    guard try поле(решение, "0") == "true" else {
      throw OperatorMemoryError.invalidFixture("Нет полной ветви для сохранения материалов")
    }
    let опись = try поле(решение, "1")
    let поля = try JSONDecoder().decode([String].self, from: Data(опись.utf8))
    guard поля.count == 10, поля[0] == "fum.материалы-ветви.1" else { throw CocoaError(.fileReadCorruptFile) }
    var ожидание: String?
    for (номер, ключ) in поля.dropFirst(4).enumerated() {
      let имя = try АрхивЗаписейFUMA.файл(ключ, в: каталог)
      let след = номер == 5
      let файл = след ? каталог.appendingPathComponent("цепь-" + имя.lastPathComponent) : имя
      try материал(файл, из: запись ? а[7 + номер] : nil) { поток in
        if след {
          _ = try ветвь.хост.восстановить(ветвь.адрес, из: поток, сБайта: nil)
          guard try поток.read(upToCount: 1) == nil else { throw CocoaError(.fileReadCorruptFile) }
        } else {
          var хеш = SHA256()
          while let блок = try поток.read(upToCount: 65536), !блок.isEmpty { хеш.update(data: блок) }
          let факт = "sha256:" + хеш.finalize().map { String(format: "%02x", $0) }.joined()
          guard факт == ключ else { throw OperatorMemoryError.invalidFixture("Другой отпечаток материала") }
          if номер == 3, let запись = ветвь.записьВхода {
            try поток.seek(toOffset: 0)
            let данные = try КонечныйВвод.прочитать(поток, предел: ПределыИсполнения().байтовВхода)
            let пример = try одинПример(данные)
            try сверитьВход(запись, ключ: поле(ветвь.ответ, "2", "0"), вход: поле(пример, "вход"),
              правило: правило("сверить-вход-запуска").1)
            if результат != nil { ожидание = sha256Digest(Data(try поле(пример, "ожидание").utf8)) }
          }
        }
      }
    }

    if let результат {
      let данные = try результат.сверить(а[1], опись: поля, ожидание: ожидание,
        правило: правило("связать-ответ").1)
      if связать {
        try FileHandle.standardOutput.write(contentsOf: данные)
        return
      }
    }
    if let источник {
      let эталон: String
      let состояние: String
      if поМетке {
        let программа = try АрхивЗаписейFUMA.файл(поля[4], в: каталог)
        let примеры = try АрхивЗаписейFUMA.файл(поля[7], в: каталог)
        let итог = try обменМетки("повтор", ветвь: ветвь, программа: программа.path,
          примеры: примеры.path, каталог: а[6], правило: правило)
        эталон = итог.отпечатокКвитанции
        состояние = String(decoding: итог.ответ, as: UTF8.self)
      } else {
        let строка = ответВетви(корень, ветвь.гость, ветвь.ответ)
        эталон = sha256Digest(Data((строка + "\n").utf8))
        состояние = "[]"
      }
      let (_, сверить) = try правило("основание-материалов")
      let вход = try [а[1], корень, поля[1], sha256Digest(источник), эталон].map { try строкаJSON($0) }
      guard try сверить("[\(вход.joined(separator: ",")),\(состояние)]") == "true" else {
        throw OperatorMemoryError.invalidFixture("Нет подтверждения результата по материалам ветви")
      }
    }

    // Начало служит последней записью публикации. Читатель всё равно сверяет каждый материал.
    if запись {
      let файл = начало(ветвь.корень)
      do {
        guard try ВоспроизводимыйГраф.байтыЗаписи(файл, ожидается: nil) == ветвь.ввод
        else { throw CocoaError(.fileReadCorruptFile) }
      } catch let ошибка as POSIXError where ошибка.code == .ENOENT {
        try ВоспроизводимыйГраф.опубликоватьБезЗамены(файл) { путь in
          _ = try ВоспроизводимыйГраф.байтыЗаписи(путь, ожидается: ветвь.ввод)
        }
      }
    }
    try FileHandle.standardOutput.write(contentsOf: Data((опись + "\n").utf8))
    #else
    throw OperatorMemoryError.invalidFixture("Для сверки материалов требуется CryptoKit")
    #endif
  }
}
