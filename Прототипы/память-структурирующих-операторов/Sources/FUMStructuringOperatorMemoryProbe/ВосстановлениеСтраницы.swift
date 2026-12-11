import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
import FUMStructuringOperatorMemory

enum ВосстановлениеСтраницы {
  private struct Отчёт<Адрес: Encodable>: Encodable {
    let адресРезультата: Адрес
    let страницаSHA256: String
    let вычислений: Int
    let прочитаноНаблюдений: Int?
  }

  private struct КартаПространств: Decodable {
    struct Источник: Decodable {
      let корень: String
      let профиль: String
      let sha256: String
    }

    let схема: String
    let пространства: [String: Источник]
  }

  private enum ОтказЛогическогоАдреса: Error {
    case невернаяКартаПространств
    case неизвестноеПространство(UInt64)
  }

  // Один писатель хранит опубликованные сегменты неизменяемыми.
  static func дописатьКаталог(_ аргументы: [String]) throws {
    let остановка = аргументы.count == 6 ? аргументы[5] : nil
    guard аргументы.count == 5 || остановка == "--остановить-до-замены"
      || остановка == "--остановить-после-замены"
    else { throw CocoaError(.fileReadInvalidFileName) }

    let текущий = URL(filePath: аргументы[1])
    let папка = текущий.deletingLastPathComponent()
    let прежний = try КонечныйВвод.определение(текущий.path)
    let новый = try КонечныйВвод.определение(аргументы[3])
    func прочитатьИСинхронизировать(_ имя: String) throws -> Data {
      let файл = папка.appending(path: имя)
      let байты = try КонечныйВвод.определение(файл.path)
      try синхронизировать(файл)
      return байты
    }
    try ВосстановлениеСтраницыFUMA.проверитьДополнениеКаталога(
      прежний: прежний, отпечатокПрежнего: аргументы[2],
      новый: новый, отпечатокНового: аргументы[4],
      прочитатьНаблюдение: { try прочитатьИСинхронизировать("\($0).bin") },
      прочитатьСегмент: { try прочитатьИСинхронизировать("\($0).json") })

    let временный = папка.appending(path: ".каталог-страниц-\(UUID())")
    try новый.write(to: временный, options: .withoutOverwriting)
    defer { try? FileManager.default.removeItem(at: временный) }
    try синхронизировать(временный)
    try синхронизировать(папка)
    if остановка == "--остановить-до-замены" { _exit(75) }

    guard rename(временный.path, текущий.path) == 0 else { throw ошибкаPOSIX() }
    if остановка == "--остановить-после-замены" { _exit(75) }
    try синхронизировать(папка)
  }

  private static func синхронизировать(_ путь: URL) throws {
    let дескриптор = open(путь.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW)
    guard дескриптор >= 0 else { throw ошибкаPOSIX() }
    defer { _ = close(дескриптор) }
    guard fsync(дескриптор) == 0 else { throw ошибкаPOSIX() }
  }

  private static func ошибкаPOSIX() -> POSIXError {
    POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
  }

  static func вывестиИндексAppleVM(_ аргументы: [String]) throws {
    guard аргументы.count >= 5, let выход = аргументы.last
    else { throw CocoaError(.fileReadInvalidFileName) }
    let каталог = URL(filePath: аргументы[1])
    let папка = каталог.deletingLastPathComponent()
    let байты = try КонечныйВвод.определение(каталог.path)
    func загрузить(_ хэш: String) throws -> Data {
      try КонечныйВвод.определение(папка.appending(path: "\(хэш).json").path)
    }
    func загрузитьНаблюдение(_ хэш: String) throws -> Data {
      try КонечныйВвод.определение(папка.appending(path: "\(хэш).bin").path)
    }
    let секторы: [UInt64: Data]
    if аргументы[0] == "полный-индекс-apple-vm" {
      var размещение: [UInt64: UInt64] = [:]
      for (номер, указание) in аргументы.dropFirst(3).dropLast().enumerated() {
        let части = указание.split(separator: ":", omittingEmptySubsequences: false)
        guard (1...2).contains(части.count), let адрес = части.last.flatMap({ UInt64($0) }),
              let банк = части.count == 1 ? UInt64(номер) : UInt64(части[0]),
              размещение[адрес] == nil
        else { throw CocoaError(.fileReadInvalidFileName) }
        размещение[адрес] = банк
      }
      секторы = try ВосстановлениеСтраницыFUMA.полныйИндексAppleVM(
        каталог: байты, отпечаток: аргументы[2], размещение: размещение,
        прочитатьНаблюдение: загрузитьНаблюдение, загрузить: загрузить)
    } else {
      guard аргументы.count == 6, let адрес = UInt64(аргументы[3]), let банк = UInt64(аргументы[4])
      else { throw CocoaError(.fileReadInvalidFileName) }
      секторы = try ВосстановлениеСтраницыFUMA.проекцияИндексаAppleVM(
        адрес: адрес, банк: банк, каталог: байты, отпечаток: аргументы[2],
        прочитатьНаблюдение: загрузитьНаблюдение, загрузить: загрузить)
    }
    // Отдельный разреженный образ. Исходный диск стенда остаётся входом.
    let путь = URL(filePath: выход)
    try Data().write(to: путь, options: .withoutOverwriting)
    let файл = try FileHandle(forWritingTo: путь)
    defer { try? файл.close() }
    try файл.truncate(atOffset: max(128, (секторы.keys.max() ?? 0) + 1) * 512)
    for (сектор, запись) in секторы.sorted(by: { $0.key < $1.key }) {
      try файл.seek(toOffset: сектор * 512)
      try файл.write(contentsOf: запись)
    }
  }

  static func выполнить(_ аргументы: [String]) throws {
    guard аргументы.count == 6, let адрес = UInt64(аргументы[5])
    else { throw CocoaError(.fileReadInvalidFileName) }
    let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory).resolvingSymlinksInPath()
    let профиль = URL(filePath: аргументы[2])
    let каталогКэша = URL(filePath: аргументы[4], directoryHint: .isDirectory)
    try прочитать(адрес, отчётныйАдрес: адрес, корень: корень, профиль: профиль,
      отпечаток: аргументы[3], каталогКэша: каталогКэша,
      изКаталога: аргументы[0] == "восстановить-страницу-из-каталога")
  }

  static func выполнитьЛогическийАдрес(_ аргументы: [String]) throws {
    guard аргументы.count == 6 else { throw CocoaError(.fileReadInvalidFileName) }
    let адрес = try JSONDecoder().decode(ЛогическийАдресFUMOS.self, from: Data(аргументы[5].utf8))
    let байтыКарты = try КонечныйВвод.определение(аргументы[2])
    guard sha256Digest(байтыКарты) == "sha256:" + аргументы[3] else {
      throw ОтказЛогическогоАдреса.невернаяКартаПространств
    }
    let карта = try JSONDecoder().decode(КартаПространств.self, from: байтыКарты)
    guard карта.схема == "fum.пространства-страниц.1" else {
      throw ОтказЛогическогоАдреса.невернаяКартаПространств
    }
    let ключ = String(адрес.пространство)
    guard let источник = карта.пространства[ключ] else {
      throw ОтказЛогическогоАдреса.неизвестноеПространство(адрес.пространство)
    }
    let основа = URL(filePath: аргументы[1], directoryHint: .isDirectory).resolvingSymlinksInPath()
    let корень = try путьВнутри(основа, имя: источник.корень)
    let профиль = try путьВнутри(корень, имя: источник.профиль)
    let кэш = URL(filePath: аргументы[4], directoryHint: .isDirectory)
    let каталогКэша = адрес.пространство == 0 ? кэш : кэш.appending(path: "пространство-" + ключ)
    try прочитать(адрес.смещение, отчётныйАдрес: адрес, корень: корень, профиль: профиль,
      отпечаток: источник.sha256, каталогКэша: каталогКэша, изКаталога: false, создатьКаталогКэша: true)
  }

  private static func путьВнутри(_ корень: URL, имя: String) throws -> URL {
    let части = имя.split(separator: "/", omittingEmptySubsequences: false)
    guard части.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }) else {
      throw CocoaError(.fileReadInvalidFileName)
    }
    let путь = корень.appending(path: имя).resolvingSymlinksInPath()
    guard путь.path.hasPrefix(корень.path + "/") else { throw CocoaError(.fileReadInvalidFileName) }
    return путь
  }

  private static func прочитать<Адрес: Encodable>(
    _ адрес: UInt64, отчётныйАдрес: Адрес, корень: URL, профиль: URL,
    отпечаток: String, каталогКэша: URL, изКаталога: Bool, создатьКаталогКэша: Bool = false
  ) throws {
    let описание = try КонечныйВвод.определение(профиль.path)
    let путьКэша = каталогКэша.appending(path: "\(адрес).bin")
    let кэш = try? КонечныйВвод.определение(путьКэша.path)
    func прочитатьГраф(_ имя: String) throws -> Data {
      try КонечныйВвод.определение(путьВнутри(корень, имя: имя).path)
    }
    let папкаНаблюдений = профиль.deletingLastPathComponent()
    func прочитатьНаблюдение(_ хэш: String) throws -> Data {
      try КонечныйВвод.определение(папкаНаблюдений.appending(path: "\(хэш).bin").path)
    }
    let результат: ВосстановлениеСтраницыFUMA.Результат
    if изКаталога {
      let каталог = папкаНаблюдений
      результат = try ВосстановлениеСтраницыFUMA.прочитать(
        адрес: адрес, каталог: описание, отпечатокКаталога: отпечаток, кэш: кэш,
        прочитатьСегмент: { хэш in
          try КонечныйВвод.определение(каталог.appending(path: "\(хэш).json").path)
        }, прочитатьНаблюдение: прочитатьНаблюдение, прочитатьГраф: прочитатьГраф)
    } else {
      результат = try ВосстановлениеСтраницыFUMA.прочитать(адрес: адрес, профиль: описание,
        отпечатокПрофиля: отпечаток, кэш: кэш,
        прочитатьНаблюдение: прочитатьНаблюдение, прочитатьГраф: прочитатьГраф)
    }
    if результат.вычислений > 0 || результат.прочитаноНаблюдений > 0 {
      if создатьКаталогКэша {
        try FileManager.default.createDirectory(at: каталогКэша, withIntermediateDirectories: true)
      }
      try результат.байты.write(to: путьКэша, options: .atomic)
    }
    let отчёт = Отчёт(адресРезультата: отчётныйАдрес, страницаSHA256: результат.sha256, вычислений: результат.вычислений,
      прочитаноНаблюдений: результат.прочитаноНаблюдений > 0 ? результат.прочитаноНаблюдений : nil)
    try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(отчёт) + Data([10]))
  }
}
