enum КадрОбходаJSON {
  case массив([УзелОпределения], Int)
  case объект([String: УзелОпределения], [String], Int)

  func следующий() -> (узел: УзелОпределения, ключ: String?, первый: Bool, продолжение: КадрОбходаJSON)? {
    switch self {
    case .массив(let значения, let индекс):
      guard индекс < значения.count else { return nil }
      return (значения[индекс], nil, индекс == 0, .массив(значения, индекс + 1))
    case .объект(let поля, let ключи, let индекс):
      guard индекс < ключи.count else { return nil }
      let ключ = ключи[индекс]
      return (поля[ключ]!, ключ, индекс == 0, .объект(поля, ключи, индекс + 1))
    }
  }

  // Родитель посещается до детей. Ширина массива не увеличивает число кадров.
  static func посетитьУзлы<Отказ: Error>(
    _ корень: УзелОпределения, _ посетить: (УзелОпределения) throws(Отказ) -> Void
  ) throws(Отказ) {
    var обход = Обход(корень)
    while let узел = обход.следующий() { try посетить(узел) }
  }

  struct Обход {
    private var стек: [КадрОбходаJSON] = []
    private var текущий: УзелОпределения
    private var начало = true

    init(_ корень: УзелОпределения) { текущий = корень }

    mutating func следующий() -> УзелОпределения? {
      if начало {
        начало = false
        return текущий
      }
      switch текущий {
      case .массив(let части): стек.append(.массив(части, 0))
      case .объект(let поля): стек.append(.объект(поля, поля.keys.sorted(), 0))
      default: break
      }
      while let кадр = стек.popLast() {
        guard let шаг = кадр.следующий() else { continue }
        стек.append(шаг.продолжение)
        текущий = шаг.узел
        return текущий
      }
      текущий = .пусто
      return nil
    }
  }
}

func байтыЗакрытогоJSON(_ узел: УзелОпределения, резерв: Int = 0) -> [UInt8] {
  var байты: [UInt8] = []
  if резерв > 0 { байты.reserveCapacity(резерв) }
  var стек: [КадрОбходаJSON] = []
  var текущий = узел
  обход: while true {
    switch текущий {
    case .объект(let поля):
      байты.append(123)
      let ключи = поля.keys.sorted { $0.utf8.lexicographicallyPrecedes($1.utf8) }
      стек.append(.объект(поля, ключи, 0))
    case .массив(let значения):
      байты.append(91)
      стек.append(.массив(значения, 0))
    case .строка(let текст): записатьСтрокуJSON(текст, в: &байты)
    case .целое(let число): байты.append(contentsOf: String(число).utf8)
    case .логическое(let значение): байты.append(contentsOf: (значение ? "true" : "false").utf8)
    case .пусто: байты.append(contentsOf: "null".utf8)
    }
    while let кадр = стек.popLast() {
      guard let шаг = кадр.следующий() else {
        switch кадр {
        case .массив: байты.append(93)
        case .объект: байты.append(125)
        }
        continue
      }
      if !шаг.первый { байты.append(44) }
      if let ключ = шаг.ключ {
        записатьСтрокуJSON(ключ, в: &байты)
        байты.append(58)
      }
      стек.append(шаг.продолжение)
      текущий = шаг.узел
      continue обход
    }
    return байты
  }
}

private func записатьСтрокуJSON(_ текст: String, в байты: inout [UInt8]) {
  func цифра(_ значение: UInt8) -> UInt8 {
    значение < 10 ? значение + 48 : значение + 87
  }

  байты.append(34)
  for байт in текст.utf8 {
    switch байт {
    case 34, 92: байты.append(contentsOf: [92, байт])
    case 8: байты.append(contentsOf: [92, 98])
    case 9: байты.append(contentsOf: [92, 116])
    case 10: байты.append(contentsOf: [92, 110])
    case 12: байты.append(contentsOf: [92, 102])
    case 13: байты.append(contentsOf: [92, 114])
    case 0...31: байты.append(contentsOf: [92, 117, 48, 48, цифра(байт >> 4), цифра(байт & 15)])
    default: байты.append(байт)
    }
  }
  байты.append(34)
}
