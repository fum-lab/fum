import Foundation
import FUMStructuringOperatorMemory

extension FUMStructuringOperatorMemoryProbe {
  // У старых запусков только UUID. У нового запуска адресует запись сам ключ потока.
  static func записьВхода(_ запуск: String, архив: URL) throws -> Data? {
    guard запуск.hasPrefix("sha256:") else { return nil }
    return try АрхивЗапросовFUMA.прочитать(запуск, из: архив)
  }

  static func одинПример(_ данные: Data) throws -> String {
    let текст = String(decoding: данные, as: UTF8.self)
    guard текст.drop(while: { $0.isWhitespace }).first == "[",
          try ОпределениеОператора.фрагментыJSON(данные).count == 1
    else { throw OperatorMemoryError.invalidFixture("Нужен один пример запуска") }
    return try поле(текст, "0")
  }

  static func сверитьВход(_ запись: Data, ключ: String, вход: String,
                          правило: (String) throws -> String) throws {
    // Граф получает только отпечатки и открытые поля ключа. Используются байты
    // фрагмента входа из того же снимка примера, по которому проверяется гость.
    let поля = try JSONDecoder().decode([String].self, from: запись)
    guard запись.count <= 504, поля.count == 5,
          UUID(uuidString: поля[1])?.uuidString == поля[1],
          try каноническиеДанные(поля) + Data([10]) == запись else { throw CocoaError(.fileReadCorruptFile) }
    let адрес = sha256Digest(запись)
    let пример = sha256Digest(Data(вход.utf8))
    let запрос = try [ключ, строкаJSON(поля), строкаJSON(адрес), строкаJSON(пример)].joined(separator: ",")
    guard try правило("[\(запрос)]") == "true" else {
      throw OperatorMemoryError.invalidFixture("Не совпали запись входа хоста и пример гостя")
    }
  }
}
