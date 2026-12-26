// Собственный закрытый JSON: целые числа, строки, массивы и объекты.
// true/false/null разрешены только отдельным профилем входных данных графа.
// Схема определения по-прежнему не допускает их и дроби.
indirect enum УзелОпределения: Equatable, Sendable {
  case объект([String: УзелОпределения])
  case массив([УзелОпределения])
  case строка(String)
  case целое(Int)
  case логическое(Bool)
  case пусто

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
    _ = try чтение.разобрать()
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

  mutating func разобрать() throws(ОшибкаИсполнения) -> УзелОпределения {
    let результат = try значение(глубина: 0)
    пропуститьПробелы()
    guard позиция == байты.count else { throw отказ() }
    return результат
  }

  private func отказ() -> ОшибкаИсполнения {
    ОшибкаИсполнения("схема", "Некорректный закрытый JSON", позицияБайта: позиция)
  }

  private mutating func значение(глубина: Int) throws(ОшибкаИсполнения) -> УзелОпределения {
    guard глубина <= 16, узлов < 8192 else {
      throw ОшибкаИсполнения("предел-структуры", "Превышены глубина или число узлов JSON")
    }
    узлов += 1
    пропуститьПробелы()
    guard позиция < байты.count else { throw отказ() }
    if принять(123) {
      var поля: [String: УзелОпределения] = [:]
      пропуститьПробелы()
      if принять(125) { return .объект(поля) }
      while true {
        пропуститьПробелы()
        let ключ = try строка()
        guard поля[ключ] == nil else {
          throw ОшибкаИсполнения("повтор-поля", "Повторное имя поля JSON", позицияБайта: позиция)
        }
        пропуститьПробелы()
        guard принять(58) else { throw отказ() }
#if !hasFeature(Embedded)
        let начало = позиция
#endif
        поля[ключ] = try значение(глубина: глубина + 1)
#if !hasFeature(Embedded)
        if глубина == 0 { диапазоны?[ключ] = начало..<позиция }
#endif
        пропуститьПробелы()
        if принять(125) { return .объект(поля) }
        guard принять(44) else { throw отказ() }
      }
    }
    if принять(91) {
      var элементы: [УзелОпределения] = []
      пропуститьПробелы()
      if принять(93) { return .массив(элементы) }
      while true {
#if !hasFeature(Embedded)
        let начало = позиция
#endif
        элементы.append(try значение(глубина: глубина + 1))
#if !hasFeature(Embedded)
        if глубина == 0 { диапазоны?[String(элементы.count - 1)] = начало..<позиция }
#endif
        пропуститьПробелы()
        if принять(93) { return .массив(элементы) }
        guard принять(44) else { throw отказ() }
      }
    }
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
