import Foundation

/// Общий канал проверки вызовов. Версии относятся к байтам, разобранным этим же вызовом.
public struct ПотокВызовов {
  public enum Режим: String, Sendable {
    case граница = "--граница-вызовов"
    case версия = "--версия-вызовов"
    case источники = "--источники-вызовов"
    case происхождение = "--происхождение"
  }

  private let режим: Режим
  private let граница: ОпределениеОператора
  private let версияГраницы: String?
  private let программа: ПодготовленныйГрафJSON?

  public init(_ режим: Режим, наблюдатель: Data) throws {
    self.режим = режим
    граница = try ОпределениеОператора.разобрать(наблюдатель)
    программа = try ПодготовленныйГрафJSON(граница)
    if режим == .происхождение {
      guard граница.идентификатор == "граница-вызовов", граница.версия == 1, программа != nil else {
        throw OperatorMemoryError.invalidFixture("Нужен чистый граф границы вызовов версии 1")
      }
    }
    версияГраницы = режим == .граница ? nil : sha256Digest(наблюдатель)
  }

  public static func проверенноеОпределение(_ данные: Data, правило: (String) throws -> Data) throws -> ОпределениеОператора {
    let определение = try ОпределениеОператора.разобрать(данные)
    try определение.проверитьОперанды(
      бинарная: правило("тип-бинарной-операции"), допуск: правило("допуск-операндов"),
      ветви: правило("тип-ветвей"))
    return определение
  }

  public func выполнить(_ данные: Data, вход: ЗначениеОператора, канал: FileHandle,
                        правило: (String) throws -> Data) throws -> НаблюдениеОператора {
    let определение = try Self.проверенноеОпределение(данные, правило: правило)
    let происхождение = режим == .происхождение
    let сИсточниками = режим == .источники
    let наблюдение: НаблюдениеОператора
    let запуск = версияГраницы.map { _ in UUID().uuidString }
    if let запуск, let версияГраницы {
      let схема = происхождение ? "fum.вызовы.3" : (сИсточниками ? "fum.вызовы.2" : "fum.вызовы.1")
      let шапка = ["схема": схема, "запуск": запуск,
                   "программа": sha256Digest(данные), "наблюдатель": версияГраницы]
      try канал.write(contentsOf: каноническиеДанные(шапка) + Data("\n".utf8))
    }
    func записать(_ запись: String) throws {
      let строка = запуск.map { "[\"\($0)\",\(запись)]" } ?? запись
      try канал.write(contentsOf: Data((строка + "\n").utf8))
    }
    var номер = 0
    var стек = [Int]()
    func передать<T>(_ вызов: Int, _ источник: T?, _ части: [T?]?) throws {
      let поля: [String: Any] = ["вызов": вызов, "источник": источник as Any, "части": части as Any]
      try записать(String(decoding: JSONSerialization.data(withJSONObject: поля, options: .sortedKeys), as: UTF8.self))
    }
    func принять(_ событие: AutomationExecutor.СобытиеВызова) throws {
      let открыть: Bool
      let ход: Int
      switch событие {
      case .вход(let n): открыть = true; ход = n
      case .возврат(let n): открыть = false; ход = n
      }
      let байты = try JSONSerialization.data(withJSONObject: [номер, стек, открыть, ход] as [Any])
      let строка = try граница.ответГрафа(программа, вход: String(decoding: байты, as: UTF8.self))
      let ответ = try JSONDecoder().decode(ОтветГраницы.self, from: Data(строка.utf8))
      try записать("[\(открыть),\(ход),\(строка)]")
      номер = ответ.номер
      стек = ответ.стек
    }
    if происхождение {
      func метка(_ источник: ИсточникГрафа) -> Any {
        switch источник {
        case .вход: return "вход"
        case .вызов(let номер): return номер
        }
      }
      наблюдение = try AutomationExecutor.выполнитьПроисхождение(определение, вход: вход,
        источники: { n, источник, части in
          try передать(n, источник.map(метка), части?.map { $0.map(метка) })
        }, события: принять)
    } else {
      наблюдение = try AutomationExecutor.выполнитьСобытия(определение, вход: вход,
        источники: сИсточниками ? передать : nil, события: принять)
    }
    guard стек.isEmpty else { throw CocoaError(.coderInvalidValue) }
    try записать("{\"завершено\":\(номер)}")
    return наблюдение
  }

  private struct ОтветГраницы: Decodable {
    let номер: Int
    let стек: [Int]
    init(from decoder: Decoder) throws {
      var поля = try decoder.unkeyedContainer()
      guard try поля.decode(Bool.self) else { throw CocoaError(.coderInvalidValue) }
      номер = try поля.decode(Int.self)
      стек = try поля.decode([Int].self)
      guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
    }
  }
}

extension ОпределениеОператора {
  package func ответГрафа(_ программа: ПодготовленныйГрафJSON?, вход: String) throws -> String {
    if let программа { return try программа.ответ(вход) }
    let шаг = try AutomationExecutor.выполнить(self, вход: .текст(вход))
    guard case .текст(let значение) = шаг.результат else { throw CocoaError(.fileReadCorruptFile) }
    return значение
  }
}
