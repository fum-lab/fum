import Foundation
import FUMStructuringOperatorMemory

// Привязка диска VirtIO. Все решения о соответствии двух потоков принимает граф FUMA.
final class МестаГостя {
  private let граф: (String) throws -> String
  private let шапка: String
  private let привязка: String
  private var диск: Data
  private var закончен = false

  init(_ путь: String, запуск: String, пример: String, проверка: (String, (String) throws -> String)) throws {
    func байты(_ путь: String) throws -> Data {
      let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
      defer { try? файл.close() }
      return try КонечныйВвод.прочитать(файл, предел: ПределыИсполнения().байтовВхода)
    }
    let снимок = try байты(путь)
    guard снимок.count.isMultiple(of: 4096), снимок.count >= 4096,
          снимок.starts(with: "FMR1".utf8), снимок[40] == 10,
          let факт = String(data: снимок[4..<40], encoding: .ascii),
          let номер = UUID(uuidString: факт), номер.uuidString == факт,
          let заказ = UUID(uuidString: запуск), заказ.uuidString == запуск
    else { throw OperatorMemoryError.invalidFixture("Нужна запись FMR1 и два корректных идентификатора") }
    let вход = sha256Digest(try байты(пример))
    var остаток = снимок.dropFirst(41)
    let заголовок = try Self.строка(остаток)
    остаток = остаток.dropFirst(заголовок.utf8.count + 1)
    шапка = "[[\"\(запуск)\",\"\(вход)\"],\"\(факт)\",\(заголовок)"
    привязка = String(decoding: try каноническиеДанные([факт, вход, sha256Digest(снимок), проверка.0]), as: UTF8.self)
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
    guard !закончен else { throw CocoaError(.fileReadCorruptFile) }
    let окно = try Self.строка(диск)
    // Из уже проверенного кадра версии 5 передаём только поле места и признак входа.
    let строка = try кадр.flatMap { try ОпределениеОператора.фрагментыJSON($0.utf8)["1"] }
    let поля = try строка.map { try ОпределениеОператора.фрагментыJSON($0.utf8) }
    let столбцы = "[[\(поля?["место"] ?? "")],[\(поля?["0"] ?? "")]]"
    let шаг = try граф("\(шапка),\(состояние),\(столбцы),{\"строка\":\(окно)}]")
    switch шаг {
    case "\"оставить\"": return
    case "\"прочитать\"", "\"закончить\"":
      диск = диск.dropFirst(окно.utf8.count + 1)
      закончен = шаг == "\"закончить\""
    default:
      throw OperatorMemoryError.invalidFixture("Граф отклонил поток мест гостя")
    }
  }

  func квитанция(_ ответ: String) throws -> String {
    guard закончен, диск.allSatisfy({ $0 == 0 }) else {
      throw OperatorMemoryError.invalidFixture("Нет конца потока мест или остался непроверенный хвост")
    }
    return "[\(привязка),\(ответ)]"
  }
}
