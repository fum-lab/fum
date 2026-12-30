// Собственный закрытый JSON: целые числа, строки, массивы и объекты.
// true/false/null разрешены только отдельным профилем входных данных графа.
// Схема определения по-прежнему не допускает их и дроби.
enum УзелОпределения: Equatable, Sendable {
  case объект([String: УзелОпределения])
  case массив([УзелОпределения])
  indirect case строка(String)
  case целое(Int)
  case логическое(Bool)
  case пусто

  // Привязка Equatable: форма и ключи однозначно задают границы поддеревьев
  // при синхронном прямом обходе. Строки сохраняют семантику Swift.
  static func == (левый: Self, правый: Self) -> Bool {
    var слева = КадрОбходаJSON.Обход(левый)
    var справа = КадрОбходаJSON.Обход(правый)
    while let а = слева.следующий() {
      guard let б = справа.следующий() else { return false }
      switch (а, б) {
      case (.пусто, .пусто): break
      case (.строка(let x), .строка(let y)) where x == y: break
      case (.целое(let x), .целое(let y)) where x == y: break
      case (.логическое(let x), .логическое(let y)) where x == y: break
      case (.массив(let x), .массив(let y)) where x.count == y.count: break
      case (.объект(let x), .объект(let y)) where x.keys == y.keys: break
      default: return false
      }
    }
    return справа.следующий() == nil
  }

  func объект(_ ключи: Set<String>) throws(ОшибкаИсполнения) -> [String: УзелОпределения] {
    guard case .объект(let поля) = self, Set(поля.keys) == ключи else {
      throw ОшибкаИсполнения("схема", "Неизвестные, отсутствующие поля или неверный тип объекта")
    }
    return поля
  }

  func массив() throws(ОшибкаИсполнения) -> [УзелОпределения] {
    guard case .массив(let элементы) = self else {
      throw ОшибкаИсполнения("схема", "Ожидался массив")
    }
    return элементы
  }

  func строка() throws(ОшибкаИсполнения) -> String {
    guard case .строка(let строка) = self else {
      throw ОшибкаИсполнения("схема", "Ожидалась строка")
    }
    return строка
  }

  func целое() throws(ОшибкаИсполнения) -> Int {
    guard case .целое(let число) = self else {
      throw ОшибкаИсполнения("схема", "Ожидалось целое число")
    }
    return число
  }
}

struct УдержаниеКонтейнеровJSON {
  fileprivate var контейнеры: [УзелОпределения] = []

  init() {}

  // При обходе готового дерева родитель встречается раньше потомков.
  init(_ корень: УзелОпределения, потомки: consuming [УзелОпределения]) {
    контейнеры = consume потомки
    контейнеры.reverse()
    контейнеры.append(корень)
  }

  var корень: УзелОпределения { контейнеры.last! }

  mutating func освободить() {
    while !контейнеры.isEmpty { контейнеры.removeLast() }
  }
}

// После инициализации разрешено только чтение. Единственная запись — в deinit,
// когда ARC уже исключил остальных владельцев. Массив наружу не выдаётся.
final class ВладелецВложенияJSON: @unchecked Sendable {
  private var удержание: УдержаниеКонтейнеровJSON

  init(_ корень: УзелОпределения, потомки: consuming [УзелОпределения]) {
    удержание = УдержаниеКонтейнеровJSON(корень, потомки: consume потомки)
  }

  // Разбор добавляет непустой корень последним. Лист владельца ещё не имеет.
  init(чтение: inout РазборОпределения) throws(ОшибкаИсполнения) {
    var ссылки = УдержаниеКонтейнеровJSON()
    do {
      let узел = try чтение.разобрать(удержание: &ссылки)
      if ссылки.контейнеры.isEmpty { ссылки.контейнеры.append(узел) }
    } catch {
      ссылки.освободить()
      throw error
    }
    удержание = consume ссылки
  }

  var корень: УзелОпределения { удержание.корень }
  var числоПотомков: Int { удержание.контейнеры.count - 1 }

  deinit { удержание.освободить() }
}

struct РазборОпределения {
  private let байты: [UInt8]
  private var позиция = 0
  private var узлов = 0
  private let входJSON: Bool
#if !hasFeature(Embedded)
  private var диапазоны: [String: Range<Int>]?

  /// Границы непосредственных полей объекта или элементов массива в исходном UTF-8.
  static func фрагменты(_ данные: some Collection<UInt8>) throws(ОшибкаИсполнения) -> [String: String] {
    var чтение = try РазборОпределения(данные, входJSON: true)
    чтение.диапазоны = [:]
    var удержание = УдержаниеКонтейнеровJSON()
    defer { удержание.освободить() }
    _ = try чтение.разобрать(удержание: &удержание)
    return чтение.диапазоны!.mapValues { String(decoding: чтение.байты[$0], as: UTF8.self) }
  }
#endif

  init(_ данные: some Collection<UInt8>, входJSON: Bool = false) throws(ОшибкаИсполнения) {
    let предел = входJSON ? 262_144 : 65_536
    guard данные.count <= предел else {
      throw ОшибкаИсполнения("предел-определения", "Превышен размер выбранного профиля JSON")
    }
    let байты = Array(данные)
    guard String(decoding: байты, as: UTF8.self).utf8.elementsEqual(байты) else {
      throw ОшибкаИсполнения("схема", "Определение должно быть строгим UTF-8")
    }
    self.байты = байты
    self.входJSON = входJSON
  }

  mutating func разобрать(удержание: inout УдержаниеКонтейнеровJSON) throws(ОшибкаИсполнения) -> УзелОпределения {
    let результат = try значение(контейнеры: &удержание.контейнеры)
    пропуститьПробелы()
    guard позиция == байты.count else { throw отказ() }
    return результат
  }

  private func отказ() -> ОшибкаИсполнения {
    ОшибкаИсполнения("схема", "Некорректный закрытый JSON", позицияБайта: позиция)
  }

  private struct КадрЧтения {
    var ключ: String?
    var начало: Int
    var поля: [String: УзелОпределения] = [:]
    var элементы: [УзелОпределения] = []
  }

  private mutating func ключПоля(_ поля: [String: УзелОпределения]) throws(ОшибкаИсполнения) -> String {
    пропуститьПробелы()
    let ключ = try строка()
    guard поля[ключ] == nil else {
      throw ОшибкаИсполнения("повтор-поля", "Повторное имя поля JSON", позицияБайта: позиция)
    }
    пропуститьПробелы()
    guard принять(58) else { throw отказ() }
    return ключ
  }

  private mutating func значение(контейнеры: inout [УзелОпределения]) throws(ОшибкаИсполнения) -> УзелОпределения {
    var стек: [КадрЧтения] = []
    чтение: while true {
      guard стек.count <= 16, узлов < 8192 else {
        throw ОшибкаИсполнения("предел-структуры", "Превышены глубина или число узлов JSON")
      }
      узлов += 1
      пропуститьПробелы()
      guard позиция < байты.count else { throw отказ() }
      var узел: УзелОпределения
      if принять(123) {
        пропуститьПробелы()
        if !принять(125) {
          let ключ = try ключПоля([:])
          стек.append(КадрЧтения(ключ: ключ, начало: позиция))
          continue
        }
        узел = .объект([:])
      } else if принять(91) {
        пропуститьПробелы()
        if !принять(93) {
          стек.append(КадрЧтения(ключ: nil, начало: позиция))
          continue
        }
        узел = .массив([])
      } else {
        узел = try скаляр()
      }

      while let i = стек.indices.last {
        let ключ = стек[i].ключ
#if !hasFeature(Embedded)
        if i == 0 { диапазоны?[ключ ?? String(стек[i].элементы.count)] = стек[i].начало..<позиция }
#endif
        if let ключ {
          стек[i].поля[ключ] = узел
        } else {
          стек[i].элементы.append(узел)
        }
        пропуститьПробелы()
        if принять(ключ == nil ? 93 : 125) {
          let кадр = стек.removeLast()
          узел = ключ == nil ? .массив(кадр.элементы) : .объект(кадр.поля)
          контейнеры.append(узел)
          continue
        }
        guard принять(44) else { throw отказ() }
        if ключ != nil {
          let следующий = try ключПоля(стек[i].поля)
          стек[i].ключ = следующий
        }
        стек[i].начало = позиция
        continue чтение
      }
      return узел
    }
  }

  private mutating func скаляр() throws(ОшибкаИсполнения) -> УзелОпределения {
    if байты[позиция] == 34 { return .строка(try строка()) }
    if входJSON {
      for (слово, узел): (String, УзелОпределения) in [
        ("true", .логическое(true)), ("false", .логическое(false)), ("null", .пусто)
      ] {
        let часть = Array(слово.utf8)
        if байты[позиция...].starts(with: часть) {
          позиция += часть.count
          return узел
        }
      }
    }
    let начало = позиция
    _ = принять(45)
    guard позиция < байты.count else { throw отказ() }
    if !принять(48) {
      guard (49...57).contains(байты[позиция]) else { throw отказ() }
      while позиция < байты.count, (48...57).contains(байты[позиция]) { позиция += 1 }
    }
    guard let число = Int(String(decoding: байты[начало..<позиция], as: UTF8.self)) else {
      throw отказ()
    }
    return .целое(число)
  }

  private mutating func строка() throws(ОшибкаИсполнения) -> String {
    guard принять(34) else { throw отказ() }
    let начало = позиция
    while позиция < байты.count {
      let байт = байты[позиция]
      позиция += 1
      if байт == 34 {
        return try разобратьЭкранирование(байты[начало..<(позиция - 1)])
      }
      guard байт >= 32 else { throw отказ() }
      if байт == 92 {
        guard позиция < байты.count else { throw отказ() }
        позиция += 1
      }
    }
    throw отказ()
  }

  private func разобратьЭкранирование(_ строка: ArraySlice<UInt8>) throws(ОшибкаИсполнения) -> String {
    var вход = строка.makeIterator()
    var выход: [UInt8] = []
    выход.reserveCapacity(строка.count)
    func прочитатьКодUTF16() throws(ОшибкаИсполнения) -> UInt32 {
      var код: UInt32 = 0
      for _ in 0..<4 {
        guard let цифра = вход.next() else { throw отказ() }
        let значение: UInt8
        switch цифра {
        case 48...57: значение = цифра - 48
        case 65...70: значение = цифра - 55
        case 97...102: значение = цифра - 87
        default: throw отказ()
        }
        код = (код << 4) | UInt32(значение)
      }
      return код
    }

    while let байт = вход.next() {
      if байт != 92 {
        выход.append(байт)
        continue
      }
      guard let знак = вход.next() else { throw отказ() }
      switch знак {
      case 34, 47, 92: выход.append(знак)
      case 98: выход.append(8)
      case 102: выход.append(12)
      case 110: выход.append(10)
      case 114: выход.append(13)
      case 116: выход.append(9)
      case 117:
        var код = try прочитатьКодUTF16()
        if (0xd800...0xdbff).contains(код) {
          guard вход.next() == 92, вход.next() == 117 else { throw отказ() }
          let младший = try прочитатьКодUTF16()
          guard (0xdc00...0xdfff).contains(младший) else { throw отказ() }
          код = 0x10000 + ((код - 0xd800) << 10) + младший - 0xdc00
        }
        guard let скаляр = Unicode.Scalar(код) else { throw отказ() }
        выход.append(contentsOf: скаляр.utf8)
      default: throw отказ()
      }
    }
    return String(decoding: выход, as: UTF8.self)
  }

  private mutating func принять(_ байт: UInt8) -> Bool {
    guard позиция < байты.count, байты[позиция] == байт else { return false }
    позиция += 1
    return true
  }

  private mutating func пропуститьПробелы() {
    while позиция < байты.count, [9, 10, 13, 32].contains(байты[позиция]) { позиция += 1 }
  }
}
