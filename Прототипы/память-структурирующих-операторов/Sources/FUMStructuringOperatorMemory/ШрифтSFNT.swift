import Foundation

public struct ПолеSFNT: Equatable, Sendable {
  public let значение: UInt64
  public let диапазонИсходныхБайтов: Range<Int>
}

public struct ТаблицаSFNT: Equatable, Sendable {
  public let тег: String
  public let контрольнаяСумма: ПолеSFNT
  public let смещение: ПолеSFNT
  public let длина: ПолеSFNT

  /// Полуоткрытый диапазон исходных байтов; его границы проверены при разборе каталога.
  public var диапазонДанных: Range<UInt64> {
    смещение.значение..<(смещение.значение + длина.значение)
  }
}

public struct ЗаголовокSFNT: Equatable, Sendable {
  public let версия: ПолеSFNT
  public let числоТаблиц: ПолеSFNT
  public let таблицы: [ТаблицаSFNT]
}

public enum ОшибкаSFNT: Error, Equatable, Sendable {
  case невернаяПодпись
  case невернаяВерсия(значение: UInt64)
  case недопустимоеЧислоТаблиц(значение: UInt64)
  case обрезанКаталог(требуетсяДоБайта: Int, размерВхода: Int)
  case переполнениеТаблицы(тег: String, смещение: UInt64, длина: UInt64)
  case таблицаВЗаголовке(тег: String)
  case повторТега(String)
}

/// Разбирает только заголовок и каталог SFNT TrueType.
public enum ОператорРазбораSFNT {
  private static let программа = Result {
    try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("каталог-sfnt"))
  }

  private struct ВходЗаголовка: Encodable {
    let префикс: [UInt8]
    let размер: Int
  }

  private struct Заголовок: Decodable {
    let версия, число: UInt64
    let конец, отказ: Int
  }

  private struct ВходЗаписей: Encodable {
    let записи: [[UInt8]]
    let размер, конец: Int
  }

  private struct Запись: Decodable {
    let тег: [UInt8]
    let контрольнаяСумма, смещение, длина: UInt64
    let отказ: Int
  }

  public static func выполнить(_ байты: [UInt8]) throws -> ЗаголовокSFNT {
    let заголовок: Заголовок = try разобрать(
      ВходЗаголовка(префикс: Array(байты.prefix(12)), размер: байты.count))
    switch заголовок.отказ {
    case 0: break
    case 1: throw ошибкаЧтения(0, 4, байты.count)
    case 2: throw ОшибкаSFNT.невернаяПодпись
    case 3: throw ошибкаЧтения(4, 2, байты.count)
    case 4: throw ОшибкаSFNT.недопустимоеЧислоТаблиц(значение: заголовок.число)
    case 5: throw ошибкаЧтения(6, 6, байты.count)
    case 6:
      throw ОшибкаSFNT.обрезанКаталог(требуетсяДоБайта: заголовок.конец, размерВхода: байты.count)
    default: throw ОшибкаИсполнения("sfnt", "Неизвестный отказ заголовка")
    }

    var таблицы: [ТаблицаSFNT] = []
    var теги: Set<String> = []
    for началоПорции in stride(from: 12, to: заголовок.конец, by: 16 * 32) {
      let конецПорции = min(началоПорции + 16 * 32, заголовок.конец)
      let записи = stride(from: началоПорции, to: конецПорции, by: 16).map {
        Array(байты[$0..<($0 + 16)])
      }
      let поля: [Запись] = try разобрать(
        ВходЗаписей(записи: записи, размер: байты.count, конец: заголовок.конец))
      for (индекс, запись) in поля.enumerated() {
        let начало = началоПорции + 16 * индекс
        guard запись.тег.allSatisfy({ (0x20...0x7e).contains($0) }),
          let тег = String(bytes: запись.тег, encoding: .ascii)
        else { throw ОшибкаSFNT.невернаяПодпись }
        guard теги.insert(тег).inserted else { throw ОшибкаSFNT.повторТега(тег) }
        switch запись.отказ {
        case 0: break
        case 1:
          throw ОшибкаSFNT.переполнениеТаблицы(тег: тег, смещение: запись.смещение, длина: запись.длина)
        case 2: throw ОшибкаSFNT.таблицаВЗаголовке(тег: тег)
        default: throw ОшибкаИсполнения("sfnt", "Неизвестный отказ записи")
        }
        таблицы.append(.init(
          тег: тег,
          контрольнаяСумма: поле(запись.контрольнаяСумма, начало + 4, 4),
          смещение: поле(запись.смещение, начало + 8, 4),
          длина: поле(запись.длина, начало + 12, 4)))
      }
    }
    return .init(версия: поле(заголовок.версия, 0, 4), числоТаблиц: поле(заголовок.число, 4, 2),
      таблицы: таблицы)
  }

  private static func разобрать<Вход: Encodable, Выход: Decodable>(_ вход: Вход) throws -> Выход {
    let данные = try каноническиеДанные(вход)
    let ответ = try AutomationExecutor.выполнить(программа.get(),
      вход: .текст(String(decoding: данные, as: UTF8.self)))
    guard case .текст(let текст) = ответ.результат else {
      throw ОшибкаИсполнения("sfnt", "Не получен ответ графа каталога")
    }
    return try JSONDecoder().decode(Выход.self, from: Data(текст.utf8))
  }

  private static func ошибкаЧтения(_ смещение: Int, _ длина: Int, _ размер: Int) -> ОшибкаЧтенияБайтов {
    .внеВхода(смещение: смещение, числоБайтов: длина, размерВхода: размер)
  }

  private static func поле(_ значение: UInt64, _ смещение: Int, _ длина: Int) -> ПолеSFNT {
    .init(значение: значение, диапазонИсходныхБайтов: смещение..<(смещение + длина))
  }
}
