import Foundation

/// Общий канал проверки вызовов. Версии относятся к байтам, разобранным этим же вызовом.
public struct ПотокВызовов {
  public enum Режим: String, Sendable {
    case граница = "--граница-вызовов"
    case версия = "--версия-вызовов"
    case источники = "--источники-вызовов"
    case происхождение = "--происхождение"
    case дерево = "--дерево-источников"
    case места = "--места-вызовов"
    case местаСВходом = "--места-с-входом"

    case местаСОтветом = "--места-с-ответом"

    var сВходом: Bool { self == .местаСВходом || self == .местаСОтветом }
    var сМестами: Bool { self == .места || сВходом }
    var сДеревом: Bool { self == .дерево || сМестами }
    public var сПроисхождением: Bool { self == .происхождение || сДеревом }
  }

  // Поля оставлены раздельными. Их склейка неоднозначна для допустимых имён.
  static func отпечатокМеста(_ место: String, _ определение: String, _ версия: Int) throws -> String {
    sha256Digest(try каноническиеДанные([место, определение, String(версия)]))
  }

  // Один алгоритм для записи исполнения, проверки архива и продолжения с границы.
  package static let началоЦепи = sha256Digest(Data("fum.строки-вызовов.1".utf8))
  package static func продолжитьЦепь(_ адрес: String, строкаСLF: Data) -> String {
    var данные = Data(адрес.utf8)
    данные.append(строкаСLF)
    return sha256Digest(данные)
  }

  private let режим: Режим
  private let граница: ОпределениеОператора
  private let версияГраницы: String?
  private let программа: ПодготовленныйГрафJSON?

  public init(_ режим: Режим, наблюдатель: Data) throws {
    self.режим = режим
    граница = try ОпределениеОператора.разобрать(наблюдатель)
    программа = try ПодготовленныйГрафJSON(граница)
    if режим.сПроисхождением {
      // Допуск наблюдателя не зависит от того, какие графы умеет готовить исполнитель.
      guard граница.идентификатор == "граница-вызовов", граница.версия == 1,
            граница.определения.isEmpty, программа != nil else {
        throw OperatorMemoryError.invalidFixture("Нужен чистый граф границы вызовов версии 1")
      }
    }
    версияГраницы = режим == .граница ? nil : sha256Digest(наблюдатель)
  }

  public enum Назначение: String, Decodable, Sendable {
    case общий, свёртка
    case местоСвёртки = "место-свёртки"
    case кореньЭкстремума = "корень-экстремума"
  }

  public static func назначениеПлана(_ контракт: String, образец: String, запрос: Назначение) throws -> Назначение {
    guard let адрес = Bundle.module.resourceURL?.appendingPathComponent("Определения/назначение-контракта-свёртки.fuma")
    else { throw OperatorMemoryError.invalidFixture("Нет правила назначения контракта") }
    let правило = try ОпределениеОператора.разобрать(Data(contentsOf: адрес))
    let режим = String(decoding: try JSONEncoder().encode(запрос.rawValue), as: UTF8.self)
    let ответ = try AutomationExecutor.выполнить(правило, вход: .текст("[\(контракт),\(образец),\(режим)]"))
    guard case .текст(let текст) = ответ.результат
    else { throw OperatorMemoryError.invalidFixture("Нет назначения контракта") }
    return try JSONDecoder().decode(Назначение.self, from: Data(текст.utf8))
  }

  public static func проверитьДопускВыпуска(имя: String, вложенные: [String], отпечаток: String, назначение: Назначение) throws {
    guard let адрес = Bundle.module.url(forResource: "допуск-готового-выпуска", withExtension: "fuma", subdirectory: "Определения")
    else { throw OperatorMemoryError.invalidFixture("Нет правила допуска готового выпуска") }
    let допуск = try ОпределениеОператора.разобрать(Data(contentsOf: адрес))
    let запрос = try JSONSerialization.data(withJSONObject: [
      имя.precomposedStringWithCanonicalMapping, отпечаток,
      вложенные.map { $0.precomposedStringWithCanonicalMapping }, назначение.rawValue
    ])
    let ответ = try AutomationExecutor.выполнить(допуск, вход: .текст(String(decoding: запрос, as: UTF8.self)))
    guard case .текст("true") = ответ.результат
    else { throw OperatorMemoryError.invalidFixture("Нет допуска готового выпуска") }
  }

  public static func проверитьВыпуск(_ данные: Data, _ определение: ОпределениеОператора, назначение: Назначение) throws {
    try проверитьДопускВыпуска(имя: определение.идентификатор,
      вложенные: определение.определения.map { $0.идентификатор }, отпечаток: sha256Digest(данные), назначение: назначение)
  }

  public static func проверенноеОпределение(_ данные: Data, назначение: Назначение = .общий, правило: (String) throws -> Data) throws -> ОпределениеОператора {
    let определение = try ОпределениеОператора.разобрать(данные)
    try проверитьВыпуск(данные, определение, назначение: назначение)
    try определение.проверитьОперанды(
      бинарная: правило("тип-бинарной-операции"), допуск: правило("допуск-операндов"),
      ветви: правило("тип-ветвей"), индекс: правило("совместимость-индекса-пути"))
    return определение
  }

  public func выполнить(_ данные: Data, вход: ЗначениеОператора, канал: FileHandle,
                        передачи: FileHandle? = nil, назначение: Назначение = .общий, правило: (String) throws -> Data) throws -> НаблюдениеОператора {
    let определение = try Self.проверенноеОпределение(данные, назначение: назначение, правило: правило)
    return try наблюдать(версия: sha256Digest(данные), вход: вход, канал: канал, передачи: передачи, значение: { (итог: НаблюдениеОператора) in
      guard case .текст(let ответ) = итог.результат else { throw CocoaError(.coderInvalidValue) }
      return ответ
    }) { приёмник in
      if режим.сПроисхождением {
        return try AutomationExecutor.выполнитьСМестами(определение, вход: вход, дерево: режим.сДеревом,
          источники: { n, источник, части, точка in
            let адрес = режим.сМестами
              ? try Self.отпечатокМеста(точка.место, точка.определение, точка.версия) : nil
            try приёмник.источники(n, источник, части, адрес)
          }, события: приёмник.событие)
      }
      return try AutomationExecutor.выполнитьСобытия(определение, вход: вход,
        источники: режим == .источники ? приёмник.номера : nil, события: приёмник.событие)
    }
  }

  struct Приёмник {
    let номера: (Int, Int?, [Int?]?) throws -> Void
    let источники: (Int, ИсточникГрафа?, [ИсточникГрафа?]?, String?) throws -> Void
    let событие: (AutomationExecutor.СобытиеВызова) throws -> Void
  }

  private func наблюдать<Ответ>(версия: @autoclosure () -> String, вход: ЗначениеОператора, канал: FileHandle,
                                передачи: FileHandle? = nil,
                                значение: (Ответ) throws -> String,
                                _ исполнить: (Приёмник) throws -> Ответ) throws -> Ответ {
    let выпуск = версияГраницы.map { _ in версия() }
    var запуск = версияГраницы.map { _ in UUID().uuidString }
    var цепь = режим == .местаСОтветом ? Self.началоЦепи : nil
    func вывести(_ данные: Data) throws {
      try канал.write(contentsOf: данные)
      if let адрес = цепь { цепь = Self.продолжитьЦепь(адрес, строкаСLF: данные) }
    }
    if режим.сВходом {
      guard case .текст(let текст) = вход, let номер = запуск, let выпуск, let версияГраницы else {
        throw OperatorMemoryError.invalidFixture("Для привязки входа нужен текст JSON")
      }
      // Отпечаток вычисляется из того же значения, которое получает граф.
      let запись = try каноническиеДанные(["fum.вход-запуска.1", номер, выпуск, версияГраницы,
                                         sha256Digest(Data(текст.utf8))]) + Data([10])
      try FileHandle(fileDescriptor: 4, closeOnDealloc: false).write(contentsOf: запись)
      запуск = sha256Digest(запись)
    }
    if let запуск, let версияГраницы, let выпуск {
      let схема = switch режим {
      case .граница, .версия: "fum.вызовы.1"
      case .источники: "fum.вызовы.2"
      case .происхождение: "fum.вызовы.3"
      case .дерево: "fum.вызовы.4"
      case .места, .местаСВходом, .местаСОтветом: "fum.вызовы.5"
      }
      let шапка = ["схема": схема, "запуск": запуск,
                   "программа": выпуск, "наблюдатель": версияГраницы]
      try вывести(каноническиеДанные(шапка) + Data("\n".utf8))
    }
    func кадр(_ запись: String) -> Data {
      let строка = запуск.map { "[\"\($0)\",\(запись)]" } ?? запись
      return Data((строка + "\n").utf8)
    }
    func записать(_ запись: String) throws {
      try вывести(кадр(запись))
    }
    var номер = 0
    var стек = [Int]()
    func передать<T>(_ вызов: Int, _ источник: T?, _ части: [T?]?, _ место: String?) throws {
      let поля: [String: Any] = ["вызов": вызов, "источник": источник as Any, "части": части as Any]
      let запись: [String: Any]
      if режим.сМестами {
        guard let место, !место.isEmpty else { throw CocoaError(.coderInvalidValue) }
        запись = ["место": место, "передача": поля]
      } else {
        запись = поля
      }
      let строка = String(decoding: try JSONSerialization.data(withJSONObject: запись, options: .sortedKeys), as: UTF8.self)
      try записать(строка)
      if let передачи {
        // Граф границы возвращает текущего родителя в голове стека до входа.
        try передачи.write(contentsOf: Data("[\(стек.first ?? 0),\(строка)]\n".utf8))
      }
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
    func метка(_ источник: ИсточникГрафа) -> Any {
      switch источник {
      case .вход: return "вход"
      case .вызов(let номер): return номер
      case .части(let части): return части.map { $0.map(метка) }
      }
    }
    let наблюдение = try исполнить(Приёмник(номера: { try передать($0, $1, $2, nil) }, источники: { n, источник, части, место in
      try передать(n, источник.map(метка), части?.map { $0.map(метка) }, место)
    }, событие: принять))
    guard стек.isEmpty else { throw CocoaError(.coderInvalidValue) }
    // Сначала выдаём ответ с адресом будущей цепи. При отказе записи в истории
    // нет конца. Сам ответ можно принять только вместе с завершённой ветвью.
    let конец = кадр("{\"завершено\":\(номер)}")
    if let цепь, let запуск {
      let адрес = Self.продолжитьЦепь(цепь, строкаСLF: конец)
      let шапка = try каноническиеДанные(["fum.ответ-запуска.1", запуск, адрес])
      let итог = try значение(наблюдение)
      let запись = Data("[\(String(decoding: шапка, as: UTF8.self)),\(итог)]\n".utf8)
      try FileHandle(fileDescriptor: 5, closeOnDealloc: false).write(contentsOf: запись)
    }
    try канал.write(contentsOf: конец)
    return наблюдение
  }

  /// Точка входа выпущенного исполняемого файла. Тело уже скомпилировано.
  public static func запуститьПеревод(_ версия: String,
    _ тело: (МашинаГрафаSwift, ЗначениеГрафаJSON) throws -> ЗначениеГрафаJSON
  ) -> Int32 {
    do {
      let параметры = CommandLine.arguments
      let режим = параметры.count == 3 ? Режим(rawValue: параметры[1]) : nil
      guard параметры.count == 1 || режим?.сПроисхождением == true
      else { throw CocoaError(.fileReadInvalidFileName) }
      let пределы = ПределыИсполнения()
      let данные = try КонечныйВвод.прочитать(.standardInput, предел: пределы.байтовВхода)
      guard let вход = String(data: данные, encoding: .utf8) else { throw CocoaError(.fileReadInapplicableStringEncoding) }
      let ответ: String
      if let режим {
        let поток = try Self(режим, наблюдатель: КонечныйВвод.определение(параметры[2]))
        let канал = FileHandle(fileDescriptor: 3, closeOnDealloc: false)
        ответ = try поток.наблюдать(версия: версия, вход: .текст(вход), канал: канал, значение: { $0 }) { приёмник in
          try МашинаГрафаSwift.исполнить(вход, пределы: пределы) { машина, значение in
            var привязка = машина
            var аргумент = значение
            привязка.наблюдательПеревода = НаблюдательПеревода(приёмник)
            привязка.переноситьМетки = true
            привязка.деревоИсточников = режим.сДеревом
            аргумент.производитель = .вход
            return try тело(привязка, аргумент)
          }
        }
      } else {
        ответ = try МашинаГрафаSwift.исполнить(вход, пределы: пределы, тело)
      }
      try FileHandle.standardOutput.write(contentsOf: Data(ответ.utf8))
      return 0
    } catch {
      let код = (error as? ОшибкаИсполнения)?.код ?? "ошибка-привязки"
      FileHandle.standardError.write(Data((код + "\n").utf8))
      return 1
    }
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

/// Один счётчик на исполнение, в том числе при вложении функций перевода.
final class НаблюдательПеревода: НаблюдениеПеревода {
  private let приёмник: ПотокВызовов.Приёмник
  private var номер = 0

  init(_ приёмник: ПотокВызовов.Приёмник) { self.приёмник = приёмник }

  func открыть(_ вход: ЗначениеГрафаJSON, место: String?) throws -> Int {
    номер += 1
    try приёмник.источники(номер, вход.производитель, вход.производителиЧастей, место)
    try приёмник.событие(.вход(номер))
    return номер
  }

  func вернуть(_ вызов: Int) throws {
    try приёмник.событие(.возврат(вызов))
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
