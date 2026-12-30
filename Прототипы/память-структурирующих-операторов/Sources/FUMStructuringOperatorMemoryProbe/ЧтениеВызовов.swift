import Foundation
import FUMStructuringOperatorMemory
#if canImport(CryptoKit)
import CryptoKit
#endif

// Привязка последовательного файла. Позицию для чтения возвращает граф.
private final class СтрокиЭталона {
  let версия: String
  private let файл: FileHandle
  private var блок = Data()
  private var позиция = 0
  private var текущая: String?
  private var конец = false
  #if canImport(CryptoKit)
  private var хеш = SHA256()
  #endif

  init(_ путь: String, версия: String) throws {
    #if canImport(CryptoKit)
    self.версия = версия
    файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
    #else
    throw OperatorMemoryError.invalidFixture("Для потоковой сверки требуется CryptoKit")
    #endif
  }

  deinit { try? файл.close() }

  private func следующая() throws -> String? {
    var строка = Data()
    let предел = ПределыИсполнения().байтовВхода
    while !конец {
      if блок.isEmpty {
        guard let данные = try файл.read(upToCount: 8192), !данные.isEmpty else {
          guard строка.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
          конец = true
          break
        }
        #if canImport(CryptoKit)
        хеш.update(data: данные)
        #endif
        блок = данные
      }
      let lf = блок.firstIndex(of: 10) ?? блок.endIndex
      let часть = блок[..<lf]
      guard часть.count <= предел - строка.count else { throw CocoaError(.fileReadTooLarge) }
      строка.append(часть)
      if lf < блок.endIndex {
        блок = блок[блок.index(after: lf)...]
        _ = try ОпределениеОператора.фрагментыJSON(строка)
        return String(decoding: строка, as: UTF8.self)
      }
      блок = Data()
    }
    return nil
  }

  func окно(_ номер: Int) throws -> String {
    if номер != позиция {
      guard номер == позиция + 1, текущая != nil else { throw CocoaError(.fileReadCorruptFile) }
      позиция = номер
      текущая = nil
    }
    if текущая == nil { текущая = try следующая() }
    return текущая.map { "[\($0)]" } ?? "[]"
  }

  func пропустить(_ число: Int) throws {
    guard число >= 0, позиция == 0, текущая == nil else { throw CocoaError(.fileReadCorruptFile) }
    while позиция < число {
      guard try следующая() != nil else { throw CocoaError(.fileReadCorruptFile) }
      позиция += 1
    }
  }

  func сверитьФайл() throws {
    // Даже при обрыве журнала подтверждаем версию до выдачи границы.
    while try следующая() != nil {}
    #if canImport(CryptoKit)
    let факт = "sha256:" + хеш.finalize().map { String(format: "%02x", $0) }.joined()
    guard факт == версия else { throw OperatorMemoryError.invalidFixture("Не совпала версия эталона") }
    #endif
  }
}

extension FUMStructuringOperatorMemoryProbe {
  static func граф(_ путь: String, _ имя: String) throws -> (String, (String) throws -> String) {
    let данные = try КонечныйВвод.определение(путь)
    let описание = try проверенноеОпределение(данные)
    guard описание.идентификатор == имя, описание.версия == 1,
          описание.правила.isEmpty, описание.шаги.count == 1,
          case .вычислитьJSON = описание.шаги[0].действие else {
      throw OperatorMemoryError.invalidFixture("Ожидается чистый граф «\(имя)» версии 1")
    }
    let программа = try ПодготовленныйГрафJSON(описание)
    return (sha256Digest(данные), { try описание.ответГрафа(программа, вход: $0) })
  }

  // Один физический кадр на порцию. Обе границы и решение о продолжении задают графы FUMA.
  static func восстановитьВызовы(_ все: [String]) throws {
    let сВходом = все.count >= 3 && все[все.count - 3] == "--сверить-вход"
    let аргументы = сВходом ? Array(все.dropLast(3)) : все
    // Сверка от начала. Только FMR3 допускает подтверждённую границу до конца.
    let первый = аргументы.count == 20 && аргументы[9] == "--начать-ветвь" &&
      аргументы[12] == "--связать-гостя" && аргументы[14] == "--порции-мест"
    let повтор = [14, 16].contains(аргументы.count) && аргументы[9] == "--ветвь" &&
      аргументы[аргументы.count - 2] == "--связать-гостя"
    let толькоГость = (аргументы.count == 12 && аргументы[6] == "--порции-мест") ||
      (аргументы.count == 11 && ["--поток-мест", "--источники-мест"].contains(аргументы[6]))
    let число = первый ? 12 : (повтор ? аргументы.count - 2 : (толькоГость ? 6 : аргументы.count))
    let ветвь = число >= 12 && ["--начать-ветвь", "--ветвь"].contains(аргументы[9])
    let остаток = ветвь ? число == 14 : число == 12
    guard [5, 6, 9, 10, 12, 14].contains(число),
          число == 5 || аргументы[5] == "--строки-эталона",
          число < 9 || аргументы[6] == "--граница",
          число != 14 || аргументы[9] == "--ветвь",
          !остаток || (аргументы[число - 2] == "--с-байта" && Int(аргументы[число - 1]) != nil)
    else { throw CocoaError(.fileReadInvalidFileName) }
    let предел = ПределыИсполнения().байтовВхода
    func фрагмент(_ данные: Data) throws -> String {
      // Проверка одного целого значения до вставки в составной ввод.
      _ = try ОпределениеОператора.фрагментыJSON(данные)
      return String(decoding: данные, as: UTF8.self)
    }
    func прочитать(_ путь: String) throws -> String {
      let файл = try FileHandle(forReadingFrom: URL(fileURLWithPath: путь))
      defer { try? файл.close() }
      return try фрагмент(КонечныйВвод.прочитать(файл, предел: предел))
    }
    let (версияСверки, сверить) = try граф(аргументы[1], "продолжить-вызовы")
    let (версияЧтения, чтение) = try граф(аргументы[2], "граница-чтения-вызовов")
    let гость: МестаГостя?
    if первый || толькоГость {
      let ввод = Array(аргументы.dropFirst(первый ? 14 : 6))
      гость = try МестаГостя(ввод[2], запуск: ввод[3], пример: ввод[4],
        источники: ввод[0] != "--поток-мест",
        страницы: ввод[0] == "--порции-мест" ? граф(ввод[5], "проверить-порцию") : nil,
        проверка: граф(ввод[1], "сверить-места"))
    } else {
      гость = nil
    }
    var состояние = try прочитать(аргументы[3])
    guard let ключ = try ОпределениеОператора.фрагментыJSON(состояние.utf8)["0"]
    else { throw CocoaError(.fileReadCorruptFile) }
    let части = try JSONDecoder().decode([String].self, from: Data(ключ.utf8))
    let записьВходаХоста: Data?
    if сВходом {
      guard let гость else { throw CocoaError(.fileReadInvalidFileName) }
      let данные = try ВоспроизводимыйГраф.байтыЗаписи(URL(fileURLWithPath: все[все.count - 1]), ожидается: nil)
      let пример = try одинПример(гость.примеры)
      try сверитьВход(данные, ключ: ключ, вход: поле(пример, "вход"),
        правило: граф(все[все.count - 2], "сверить-вход-запуска").1)
      записьВходаХоста = данные
    } else {
      guard гость == nil || части.first?.hasPrefix("sha256:") != true else {
        throw OperatorMemoryError.invalidFixture("Нужна запись входа хоста")
      }
      записьВходаХоста = nil
    }
    let строки: СтрокиЭталона?
    let эталон: String
    if число >= 6 {
      guard части.count == 4 || (части.count == 5 && !части[3].isEmpty) else { throw CocoaError(.fileReadCorruptFile) }
      строки = try СтрокиЭталона(аргументы[4], версия: части[3])
      эталон = String(decoding: try JSONEncoder().encode(части[3]), as: UTF8.self)
    } else {
      guard части.count == 3 || (части.count == 5 && части[3].isEmpty) else { throw CocoaError(.fileReadCorruptFile) }
      строки = nil
      эталон = try прочитать(аргументы[4])
    }
    var заголовок: String?
    var байт = 0, записей = 0
    var строка = Data()
    let граница: ГраницаВызовов?
    if число >= 9 {
      let (версияДопуска, допуск) = try граф(аргументы[7], "допуск-границы-вызовов")
      let версии = [версияСверки, версияЧтения, версияДопуска]
      граница = try ГраницаВызовов(каталог: аргументы[8], начало: состояние, версии: версии, граф: допуск)
    } else {
      граница = nil
    }

    func проверить(_ шапка: String, кадры: String) throws -> String {
      var ввод = шапка
      var строкиВвода = эталон
      if let строки {
        guard let шаг = try ОпределениеОператора.фрагментыJSON(состояние.utf8)["1"],
              let номер = try ОпределениеОператора.фрагментыJSON(шаг.utf8)["2"].flatMap(Int.init)
        else { throw CocoaError(.fileReadCorruptFile) }
        ввод = "{\"заголовок\":\(шапка),\"эталон\":\(эталон),\"прочитано\":\(номер)}"
        строкиВвода = try строки.окно(номер)
      }
      return try сверить("[\(состояние),\(ввод),\(строкиВвода),\(записей),\(кадры)]")
    }

    let выбор: ВыборГраницы?
    let связь: ГраницаГостя?
    let адрес: String?
    if ветвь, let граница {
      let (версия, решить) = try граф(аргументы[10], "выбор-границы-вызовов")
      let архив = URL(fileURLWithPath: аргументы[8], isDirectory: true)
      if повтор, let запуск = части.first { _ = try записьВхода(запуск, архив: архив) }
      выбор = try ВыборГраницы(путь: аргументы[11], начать: аргументы[9] == "--начать-ветвь",
        архив: архив, версия: версия, граф: решить)
      связь = первый || повтор ? try ГраницаГостя(архив: архив, хост: граница,
        проверка: граф(аргументы[число + 1], "связать-границу-гостя")) : nil
      адрес = try выбор?.прочитать().map { try связь?.прочитать($0) ?? $0 }
    } else {
      связь = nil
      выбор = nil
      адрес = число >= 10 ? аргументы[9] : nil
    }
    if let адрес, let граница, let строки {
      let ранее = try граница.восстановить(адрес, из: .standardInput,
        сБайта: остаток ? Int(аргументы[число - 1]) : nil)
      (байт, заголовок, состояние, записей) = (ранее.байт, ранее.заголовок, ранее.состояние, ранее.записей)
      try строки.пропустить(ранее.строк)
      guard try проверить(ранее.заголовок, кадры: "[]") == состояние else {
        throw OperatorMemoryError.invalidFixture("Граф отклонил сохранённое состояние вызовов")
      }
    }

    func завершить(_ ответ: String, команда: String) throws {
      try строки?.сверитьФайл()
      var итог = ответ
      if let гость {
        guard команда == (гость.префикс ? "\"продолжение\"" : "\"завершено\"") else {
          throw OperatorMemoryError.invalidFixture("Нет подтверждения границы гостя")
        }
        итог = try гость.квитанция(гость.префикс ? "[\(байт),\(состояние)]" : ответ)
      }
      if let граница {
        let корень = try граница.сохранить(ответ)
        if let связь, let корень {
          let пара = try связь.сохранить(корень, гость: гость)
          if let записьВходаХоста {
            let архив = URL(fileURLWithPath: аргументы[8], isDirectory: true)
            let адрес = try АрхивЗапросовFUMA.сохранить(записьВходаХоста, в: архив)
            guard адрес == части.first else { throw CocoaError(.fileReadCorruptFile) }
          }
          try выбор?.подтвердить(пара.адрес)
          итог = ответВетви(пара.адрес, пара.свидетельство, ответ)
        } else {
          if let корень { try выбор?.подтвердить(корень) }
          let ссылка = String(decoding: try JSONEncoder().encode(корень), as: UTF8.self)
          итог = "[\(ссылка),\(ответ)]"
        }
      }
      try FileHandle.standardOutput.write(contentsOf: Data((итог + "\n").utf8))
      if команда == "\"отказ\"" { exit(EXIT_FAILURE) }
    }

    func передать(сРазделителем lf: Bool) throws -> Bool {
      let размер = строка.count + (lf ? 1 : 0)
      let значение = lf ? try? фрагмент(строка) : nil
      var проба = состояние
      if let значение {
        let первый = заголовок == nil
        let кадры = первый ? "[]" : "[{\"кадр\":\(значение)}]"
        проба = try проверить(заголовок ?? значение, кадры: кадры)
        if первый { заголовок = значение } else { записей += 1 }
      }
      let ответ = try чтение("[\(байт),\(размер),\(lf),\(значение != nil),\(состояние),\(проба)]")
      let поля = try ОпределениеОператора.фрагментыJSON(ответ.utf8)
      guard поля.count == 3, let команда = поля["0"], let адрес = поля["1"].flatMap(Int.init),
            let перенос = поля["2"] else { throw CocoaError(.fileReadCorruptFile) }
      switch команда {
      case "\"читать\"":
        guard lf else { throw CocoaError(.fileReadCorruptFile) }
        try гость?.принять(байт == 0 ? nil : значение, состояние: перенос)
        граница?.добавить(строка)
        байт = адрес
        состояние = перенос
        if гость?.префикс == true {
          // Подтверждённая порция закончилась точно на LF. Остаток хоста к ней не относится.
          let срез = try чтение("[\(байт),0,false,false,\(состояние),\(состояние)]")
          guard let исход = try ОпределениеОператора.фрагментыJSON(срез.utf8)["0"]
          else { throw CocoaError(.fileReadCorruptFile) }
          try завершить(срез, команда: исход)
          return false
        }
        return true
      case "\"отказ\"", "\"обрыв\"", "\"завершено\"", "\"продолжение\"":
        try завершить(ответ, команда: команда)
        return false
      default:
        throw CocoaError(.fileReadCorruptFile)
      }
    }

    // Не декодируем последний обрывок, в том числе неполный скаляр UTF-8.
    while let часть = try FileHandle.standardInput.read(upToCount: 8192), !часть.isEmpty {
      for символ in часть {
        if символ == 10 {
          guard try передать(сРазделителем: true) else { return }
          строка.removeAll(keepingCapacity: true)
        } else {
          guard строка.count < предел else { throw CocoaError(.fileReadTooLarge) }
          строка.append(символ)
        }
      }
    }
    _ = try передать(сРазделителем: false)
  }
}
