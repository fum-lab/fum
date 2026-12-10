import Foundation

public enum ВосстановлениеСтраницыFUMA {
  private struct Профиль: Decodable {
    let схема: String
    let размерСтраницы: Int
    let рецепты: [Рецепт]
  }

  private struct Рецепт: Decodable {
    let адресРезультата: UInt64
    let граф, графSHA256, страницаSHA256: String
    let вход, смещение, начало: Int64
  }

  public struct Результат: Sendable {
    public let байты: Data
    public let sha256: String
    public let вычислений: Int
  }

  private enum Отказ: Error {
    case неверныйПрофиль, неизвестныйАдрес, неверныйГраф, невернаяСтраница
  }

  public static func прочитать(
    адрес: UInt64, профиль: Data, отпечатокПрофиля: String, кэш: Data?,
    прочитатьГраф: (String) throws -> Data
  ) throws -> Результат {
    guard sha256Digest(профиль) == "sha256:" + отпечатокПрофиля else { throw Отказ.неверныйПрофиль }
    let данные = try JSONDecoder().decode(Профиль.self, from: профиль)
    guard данные.схема == "fum.эталон-восстановления-страницы.1", данные.размерСтраницы == 4096,
          Set(данные.рецепты.map(\.адресРезультата)).count == данные.рецепты.count
    else { throw Отказ.неверныйПрофиль }
    guard let рецепт = данные.рецепты.first(where: { $0.адресРезультата == адрес })
    else { throw Отказ.неизвестныйАдрес }
    let правило = try ОпределениеОператора.разобрать(
      РесурсыОпределений.прочитать("выбор-восстановления-страницы"))
    if let кэш, try проверитьСтраницу(кэш, по: рецепт, размер: данные.размерСтраницы, правилом: правило) {
      return .init(байты: кэш, sha256: рецепт.страницаSHA256, вычислений: 0)
    }
    let страница = try пересчитать(рецепт, данные: прочитатьГраф(рецепт.граф))
    guard try проверитьСтраницу(страница, по: рецепт, размер: данные.размерСтраницы, правилом: правило)
    else { throw Отказ.невернаяСтраница }
    return .init(байты: страница, sha256: рецепт.страницаSHA256, вычислений: 8)
  }

  private static func проверитьСтраницу(
    _ байты: Data, по рецепт: Рецепт, размер: Int, правилом правило: ОпределениеОператора
  ) throws -> Bool {
    struct Вход: Encodable {
      let длина, размерСтраницы: Int
      let фактическийSHA256, ожидаемыйSHA256: String
    }
    let вход = Вход(длина: байты.count, размерСтраницы: размер,
      фактическийSHA256: sha256Digest(байты), ожидаемыйSHA256: "sha256:" + рецепт.страницаSHA256)
    let json = String(decoding: try каноническиеДанные(вход), as: UTF8.self)
    guard case .текст(let ответ) = try AutomationExecutor.выполнить(правило, вход: .текст(json)).результат,
          let принят = Bool(ответ)
    else { throw Отказ.невернаяСтраница }
    return принят
  }

  private static func пересчитать(_ рецепт: Рецепт, данные: Data) throws -> Data {
    guard рецепт.начало <= Int64.max - 7, sha256Digest(данные) == "sha256:" + рецепт.графSHA256
    else { throw Отказ.неверныйГраф }
    let граф = try ОпределениеОператора.разобрать(данные)
    var страница = Data(capacity: 4096)
    for сектор in 0..<8 {
      let вход = "[\(рецепт.вход),\(рецепт.смещение),\(рецепт.начало + Int64(сектор))]"
      guard case .текст(let ответ) = try AutomationExecutor.выполнить(граф, вход: .текст(вход)).результат,
            let число = Int64(ответ)
      else { throw Отказ.невернаяСтраница }
      var слово = число.littleEndian
      withUnsafeBytes(of: &слово) { страница.append(contentsOf: $0) }
      страница.append(Data(repeating: UInt8(0x20 + сектор), count: 504))
    }
    return страница
  }
}
