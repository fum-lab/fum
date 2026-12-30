import Foundation
import FUMStructuringOperatorMemory
#if canImport(CryptoKit)
import CryptoKit
#endif

// Привязка диска VirtIO. Все решения о соответствии двух потоков принимает граф FUMA.
final class МестаГостя {
  private let граф: (String) throws -> String
  private let запрос: String
  private let шапка: String
  private var привязка: [String]
  #if canImport(CryptoKit)
  private var передачи: SHA256?
  #endif
  let примеры: Data
  private var диск: Data
  private var закончен = false
  private let порции: ПорцииГостя?
  private(set) var префикс = false

  init(_ путь: String, запуск: String, пример: String, источники: Bool,
       страницы: (String, (String) throws -> String)?,
       проверка: (String, (String) throws -> String)) throws {
    func байты(_ путь: String) throws -> Data {
      let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
      defer { try? файл.close() }
      return try КонечныйВвод.прочитать(файл, предел: ПределыИсполнения().байтовВхода)
    }
    let снимок = try байты(путь)
    let формат = страницы != nil ? "FMR3" : (источники ? "FMR2" : "FMR1")
    guard снимок.count.isMultiple(of: 4096), снимок.count >= 4096,
          снимок.starts(with: формат.utf8), страницы != nil || снимок[40] == 10,
          let факт = String(data: снимок[4..<40], encoding: .ascii),
          let номер = UUID(uuidString: факт), номер.uuidString == факт,
          let заказ = UUID(uuidString: запуск), заказ.uuidString == запуск
    else { throw OperatorMemoryError.invalidFixture("Нужна запись \(формат) и два корректных идентификатора") }
    примеры = try байты(пример)
    let вход = sha256Digest(примеры)
    порции = страницы.map { ПорцииГостя(снимок, запуск: заказ, проверка: $0) }
    var остаток = try порции?.прочитать() ?? снимок.dropFirst(41)
    let заголовок = try Self.строка(остаток)
    остаток = остаток.dropFirst(заголовок.utf8.count + 1)
    guard порции == nil || !остаток.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
    запрос = "[[\"\(запуск)\",\"\(вход)\""
    шапка = "],\"\(факт)\",\(заголовок)"
    привязка = [факт, вход, sha256Digest(снимок), проверка.0]
    if источники {
      #if canImport(CryptoKit)
      передачи = SHA256()
      #else
      throw OperatorMemoryError.invalidFixture("Для сверки источников требуется CryptoKit")
      #endif
    }
    диск = остаток
    граф = проверка.1
  }

  private static func строка(_ данные: Data) throws -> String {
    guard let lf = данные.firstIndex(of: 10) else { throw CocoaError(.fileReadCorruptFile) }
    let часть = данные[..<lf]
    _ = try ОпределениеОператора.фрагментыJSON(часть)
    return String(decoding: часть, as: UTF8.self)
  }

  func принять(_ кадр: String?, состояние: String) throws {
    guard !закончен, !префикс else { throw CocoaError(.fileReadCorruptFile) }
    // У последнего входа на странице передача и вход хоста занимают два кадра.
    // В ожидании второго кадра новых байтов с диска не берём.
    let окно = порции != nil && диск.isEmpty ? "null" : try Self.строка(диск)
    // Учитываем только подтверждённые кадры версии 5. Хешируем байты передачи с LF.
    let строка = try кадр.flatMap { try ОпределениеОператора.фрагментыJSON($0.utf8)["1"] }
    let поля = try строка.map { try ОпределениеОператора.фрагментыJSON($0.utf8) }
    let столбцы = "[[\(поля?["место"] ?? "")],[\(поля?["0"] ?? "")]]"
    var дополнение = ""
    #if canImport(CryptoKit)
    if передачи != nil {
      if let запись = поля?["передача"] {
        передачи?.update(data: Data((запись + "\n").utf8))
      }
      дополнение = ",\"\""
      if поля?["завершено"] != nil, let итог = передачи?.finalize() {
        let отпечаток = "sha256:" + итог.map { String(format: "%02x", $0) }.joined()
        дополнение = ",\"\(отпечаток)\""
        привязка.append(отпечаток)
      }
    }
    #endif
    let шаг = try граф("\(запрос)\(дополнение)\(шапка),\(состояние),\(столбцы),{\"строка\":\(окно)}]")
    switch шаг {
    case "\"оставить\"": break
    case "\"прочитать\"", "\"закончить\"":
      guard !диск.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
      диск = диск.dropFirst(окно.utf8.count + 1)
      закончен = шаг == "\"закончить\""
    default:
      throw OperatorMemoryError.invalidFixture("Граф отклонил поток мест гостя")
    }
    #if canImport(CryptoKit)
    if let порции, диск.isEmpty, let итог = передачи?.finalize() {
      let сумма = "sha256:" + итог.map { String(format: "%02x", $0) }.joined()
      switch try порции.сверить(состояние, источники: сумма, закончен: закончен) {
      case "\"дождаться\"": break
      case "\"дальше\"": диск = try порции.прочитать()
      case "\"закончить\"": привязка += порции.привязка
      case "\"префикс\"":
        префикс = true
        привязка += [сумма] + порции.привязка
      default: throw OperatorMemoryError.invalidFixture("Граф отклонил порцию мест гостя")
      }
    }
    #endif
  }

  private func отпечатки() throws -> String {
    guard закончен || префикс, диск.allSatisfy({ $0 == 0 }) else {
      throw OperatorMemoryError.invalidFixture("Нет конца потока мест или остался непроверенный хвост")
    }
    return String(decoding: try каноническиеДанные(привязка), as: UTF8.self)
  }

  func свидетельство(_ корень: String) throws -> String {
    let статус = префикс ? "префикс" : "завершено"
    return "[\"\(статус)\",\(try отпечатки()),\"\(корень)\"]"
  }

  func квитанция(_ ответ: String) throws -> String {
    let данные = try отпечатки()
    return префикс ? "[\"префикс\",\(данные),\(ответ)]" : "[\(данные),\(ответ)]"
  }
}
