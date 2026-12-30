import Foundation
import FUMStructuringOperatorMemory

extension FUMStructuringOperatorMemoryProbe {
  // Читается только внешняя форма. Допустимость пары устанавливает FUMA по проверенной описи.
  struct ОтветВетви {
    let ссылка: [String]
    let запуск: [String]
    let значение: String

    init(_ файл: String, связан: Bool) throws {
      let данные = try ВоспроизводимыйГраф.байтыЗаписи(URL(fileURLWithPath: файл), ожидается: nil)
      let текст = String(decoding: данные, as: UTF8.self)
      func шапка(_ запись: String) throws -> [String] {
        let заголовок = try поле(запись, "0")
        return try JSONDecoder().decode([String].self, from: Data(заголовок.utf8))
      }
      ссылка = связан ? try шапка(текст) : []
      let запись = связан ? try поле(текст, "1") : текст
      запуск = try шапка(запись)
      значение = try поле(запись, "1")
      let ответ = try "[\(строкаJSON(запуск)),\(значение)]"
      let исходная = связан ? try "[\(строкаJSON(ссылка)),\(ответ)]" : ответ
      guard Data((исходная + "\n").utf8) == данные, !связан || ссылка.count == 3 else {
        throw CocoaError(.fileReadCorruptFile)
      }
    }

    func сверить(_ режим: String, опись: [String], ожидание: String?,
                  правило: (String) throws -> String) throws -> Data {
      guard let ожидание else { throw OperatorMemoryError.invalidFixture("Нет сверенного входа запуска") }
      let ветвь = [опись[1], опись[3], опись[2], опись[9], ожидание]
      let получено = sha256Digest(Data(значение.utf8))
      let поля = try [строкаJSON(режим), строкаJSON(запуск), строкаJSON(ветвь),
                      строкаJSON(получено), строкаJSON(ссылка)].joined(separator: ",")
      let решение = try правило("[\(поля)]")
      guard try поле(решение, "0") == "true" else {
        throw OperatorMemoryError.invalidFixture("Ответ не соответствует запуску или ветви")
      }
      let адрес = try поле(решение, "1")
      return Data("[\(адрес),[\(try строкаJSON(запуск)),\(значение)]]\n".utf8)
    }
  }
}
