private enum ПродолжениеЗаписиJSON {
  case массив([УзелОпределения], Int)
  case объект([String: УзелОпределения], [String], Int)
}

func байтыЗакрытогоJSON(_ узел: УзелОпределения) -> [UInt8] {
  var байты: [UInt8] = []
  var стек: [ПродолжениеЗаписиJSON] = []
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
      switch кадр {
      case .массив(let значения, let индекс):
        guard индекс < значения.count else {
          байты.append(93)
          continue
        }
        if индекс != 0 { байты.append(44) }
        стек.append(.массив(значения, индекс + 1))
        текущий = значения[индекс]
      case .объект(let поля, let ключи, let индекс):
        guard индекс < ключи.count else {
          байты.append(125)
          continue
        }
        if индекс != 0 { байты.append(44) }
        let ключ = ключи[индекс]
        записатьСтрокуJSON(ключ, в: &байты)
        байты.append(58)
        стек.append(.объект(поля, ключи, индекс + 1))
        текущий = поля[ключ]!
      }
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
