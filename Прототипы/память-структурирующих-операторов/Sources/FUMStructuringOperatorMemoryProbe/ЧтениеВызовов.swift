import Foundation
import FUMStructuringOperatorMemory

extension FUMStructuringOperatorMemoryProbe {
  // Один физический кадр на порцию. Обе границы и решение о продолжении задают графы FUMA.
  static func восстановитьВызовы(_ аргументы: [String]) throws {
    guard аргументы.count == 5 else { throw CocoaError(.fileReadInvalidFileName) }
    let предел = ПределыИсполнения().байтовВхода
    func граф(_ путь: String, _ имя: String) throws -> (String) throws -> String {
      let описание = try проверенноеОпределение(КонечныйВвод.определение(путь))
      guard описание.идентификатор == имя, описание.версия == 1,
            описание.правила.isEmpty, описание.шаги.count == 1,
            case .вычислитьJSON = описание.шаги[0].действие else {
        throw OperatorMemoryError.invalidFixture("Ожидается чистый граф «\(имя)» версии 1")
      }
      let программа = try ПодготовленныйГрафJSON(описание)
      return { try ответГрафа(описание, программа, вход: $0) }
    }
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
    let сверить = try граф(аргументы[1], "продолжить-вызовы")
    let чтение = try граф(аргументы[2], "граница-чтения-вызовов")
    var состояние = try прочитать(аргументы[3])
    let эталон = try прочитать(аргументы[4])
    var заголовок: String?
    var байт = 0, записей = 0
    var строка = Data()

    func передать(сРазделителем lf: Bool) throws -> Bool {
      let размер = строка.count + (lf ? 1 : 0)
      let значение = lf ? try? фрагмент(строка) : nil
      var проба = состояние
      if let значение {
        if let заголовок {
          проба = try сверить("[\(состояние),\(заголовок),\(эталон),\(записей),[{\"кадр\":\(значение)}]]")
          записей += 1
        } else {
          заголовок = значение
          проба = try сверить("[\(состояние),\(значение),\(эталон),0,[]]")
        }
      }
      let ответ = try чтение("[\(байт),\(размер),\(lf),\(значение != nil),\(состояние),\(проба)]")
      let поля = try ОпределениеОператора.фрагментыJSON(ответ.utf8)
      guard поля.count == 3, let команда = поля["0"], let адрес = поля["1"].flatMap(Int.init),
            let перенос = поля["2"] else { throw CocoaError(.fileReadCorruptFile) }
      switch команда {
      case "\"читать\"":
        guard lf else { throw CocoaError(.fileReadCorruptFile) }
        байт = адрес
        состояние = перенос
        return true
      case "\"отказ\"", "\"обрыв\"", "\"завершено\"", "\"продолжение\"":
        try FileHandle.standardOutput.write(contentsOf: Data((ответ + "\n").utf8))
        if команда == "\"отказ\"" { exit(EXIT_FAILURE) }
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
