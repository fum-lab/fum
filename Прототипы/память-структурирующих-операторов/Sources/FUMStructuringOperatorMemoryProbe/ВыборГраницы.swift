import Foundation
import FUMStructuringOperatorMemory
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// Платформенная привязка. У владельца один адрес в отдельном закрытом каталоге.
// Граф FUMA выбирает действие и формирует неизменяемую запись перехода.
final class ВыборГраницы {
  private let архив: URL
  private let версия: String
  private let граф: (String) throws -> String
  private let каталог: FileHandle
  private let основание: String?
  private static let имя = "принято"

  init(путь: String, начать: Bool, архив: URL, версия: String, граф: @escaping (String) throws -> String) throws {
    self.архив = архив
    self.версия = версия
    self.граф = граф
    let fd = open(путь, O_RDONLY | O_CLOEXEC | O_DIRECTORY | O_NOFOLLOW)
    guard fd >= 0 else { throw Self.ошибка() }
    каталог = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    var свойства = stat()
    guard fstat(fd, &свойства) == 0, свойства.st_uid == getuid(), свойства.st_mode & 0o077 == 0 else {
      throw OperatorMemoryError.invalidFixture("Нужен закрытый каталог владельца")
    }
    основание = начать ? nil : try Self.адрес(fd)
    guard начать || основание != nil else {
      throw OperatorMemoryError.invalidFixture("Нет принятой границы ветви")
    }
  }

  private static func ошибка() -> POSIXError { POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }

  private static func адрес(_ каталог: Int32) throws -> String? {
    let fd = openat(каталог, имя, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
    if fd < 0 && errno == ENOENT { return nil }
    guard fd >= 0 else { throw ошибка() }
    let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    defer { try? файл.close() }
    var свойства = stat()
    guard fstat(fd, &свойства) == 0, свойства.st_mode & S_IFMT == S_IFREG,
          свойства.st_uid == getuid(), свойства.st_mode & 0o077 == 0,
          свойства.st_size == 71, let данные = try файл.read(upToCount: 72), данные.count == 71
    else { throw CocoaError(.fileReadCorruptFile) }
    return String(decoding: данные, as: UTF8.self)
  }

  private func решение(_ текущий: String?, _ кандидат: String?) throws -> (String, Data) {
    let запись = try текущий.map { try АрхивЗапросовFUMA.прочитать($0, из: архив) } ?? Data("[]".utf8)
    let поля = try JSONDecoder().decode([String].self, from: запись)
    func код(_ значения: [String]) throws -> String {
      String(decoding: try JSONEncoder().encode(значения), as: UTF8.self)
    }
    let вход = try [код([основание].compactMap { $0 }), код([текущий].compactMap { $0 }),
                    код(поля), код([кандидат].compactMap { $0 })].joined(separator: ",")
    let ответ = try граф("[\"\(версия)\",\(вход)]")
    let части = try ОпределениеОператора.фрагментыJSON(ответ.utf8)
    guard части.count == 2, let команда = части["0"], let тело = части["1"]
    else { throw CocoaError(.fileReadCorruptFile) }
    return (команда, Data(тело.utf8))
  }

  func прочитать() throws -> String? {
    guard let основание else { return nil }
    let (действие, запись) = try решение(основание, nil)
    let поля = try JSONDecoder().decode([String].self, from: запись)
    guard действие == "\"читать\"", поля.count >= 3 else {
      throw OperatorMemoryError.invalidFixture("Не подтверждена версия выбора границы")
    }
    return поля[2]
  }

  func подтвердить(_ кандидат: String) throws {
    // Время ожидания ввода и сверка журнала остаются вне блокировки.
    let fd = каталог.fileDescriptor
    guard flock(fd, LOCK_EX) == 0 else { throw Self.ошибка() }
    defer { _ = flock(fd, LOCK_UN) }
    let текущий = try Self.адрес(fd)
    let (действие, запись) = try решение(текущий, кандидат)
    switch действие {
    case "\"повтор\"": return
    case "\"записать\"": break
    default: throw OperatorMemoryError.invalidFixture("Отклонена смена принятой границы")
    }
    let новый = try АрхивЗапросовFUMA.сохранить(запись, в: архив)
    let имя = ".выбор-\(UUID().uuidString)"
    let дескриптор = openat(fd, имя, O_CREAT | O_EXCL | O_CLOEXEC | O_WRONLY | O_NOFOLLOW, 0o600)
    guard дескриптор >= 0 else { throw Self.ошибка() }
    let файл = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
    defer { _ = unlinkat(fd, имя, 0) }
    try файл.write(contentsOf: Data(новый.utf8))
    try файл.synchronize()
    try файл.close()
    guard renameat(fd, имя, fd, Self.имя) == 0 else { throw Self.ошибка() }
    guard try Self.адрес(fd) == новый else { throw CocoaError(.fileReadCorruptFile) }
  }
}
