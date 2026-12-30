import Foundation
import FUMStructuringOperatorMemory

// Привязка FMR3 к секторам VirtIO. Решение о границе принимает проверить-порцию.fuma.
final class ПорцииГостя {
  private let снимок: Data
  private let запуск: String
  private let граф: (String) throws -> String
  private let версия: String
  private var предыдущая = "sha256:" + String(repeating: "0", count: 64)
  private var номер = 0

  init(_ снимок: Data, запуск: UUID, проверка: (String, (String) throws -> String)) {
    self.снимок = снимок
    self.запуск = запуск.uuidString
    (версия, граф) = проверка
  }

  private var страница: Data { снимок[(номер * 4096)..<((номер + 1) * 4096)] }

  private func адрес(_ начало: Int) -> String {
    "sha256:" + страница.dropFirst(начало).prefix(32).map { String(format: "%02x", $0) }.joined()
  }

  func прочитать() throws -> Data {
    let блок = страница
    let запись = блок.dropFirst(512)
    let конец = запись.firstIndex(of: 0) ?? запись.endIndex
    guard блок.starts(with: "FMR3".utf8),
          блок.dropFirst(106).prefix(374).allSatisfy({ $0 == 0 }),
          запись[..<конец].last == 10, запись[конец...].allSatisfy({ $0 == 0 })
    else { throw CocoaError(.fileReadCorruptFile) }
    return запись[..<конец]
  }

  private var хвост: String {
    let далее = снимок[страница.endIndex...]
    if далее.isEmpty { return "пусто" }
    if !далее.prefix(512).allSatisfy({ $0 == 0 }) { return "страница" }
    if !далее.dropFirst(4096).allSatisfy({ $0 == 0 }) { return "пропуск" }
    return далее.dropFirst(512).allSatisfy({ $0 == 0 }) ? "пусто" : "тело"
  }

  func сверить(_ состояние: String, источники: String, закончен: Bool) throws -> String {
    let блок = страница
    func поле(_ начало: Int, _ длина: Int) -> Data { блок.dropFirst(начало).prefix(длина) }
    guard let имя = String(data: поле(4, 36), encoding: .ascii),
          let позиция = поле(104, 1).first,
          let гость = UUID(uuidString: имя), гость.uuidString == имя,
          let шаг = try ОпределениеОператора.фрагментыJSON(состояние.utf8)["1"]
    else { throw CocoaError(.fileReadCorruptFile) }
    let фаза = try ОпределениеОператора.фрагментыJSON(шаг.utf8)
    guard let передача = фаза["4"], let конец = фаза["5"] else { throw CocoaError(.fileReadCorruptFile) }
    let вид = String(decoding: try каноническиеДанные(String(decoding: поле(105, 1), as: UTF8.self)), as: UTF8.self)
    let сумма = sha256Digest(блок.prefix(480) + блок.dropFirst(512))
    let ожидание = "[\"\(запуск)\",\(номер),\"\(предыдущая)\",\"\(сумма)\",\"\(источники)\"]"
    let факт = "[\"\(имя)\",\(позиция),\"\(адрес(40))\",\"\(адрес(480))\",\"\(адрес(72))\"]"
    let ответ = try граф("[\(ожидание),\(факт),\(вид),\"\(хвост)\",\(передача),\(конец),\(закончен)]")
    if ответ == "\"дальше\"" {
      guard номер + 1 < снимок.count / 4096 else { throw CocoaError(.fileReadCorruptFile) }
      предыдущая = сумма
      номер += 1
    }
    return ответ
  }

  var привязка: [String] {
    [версия, String(номер + 1), адрес(480)]
  }
}
