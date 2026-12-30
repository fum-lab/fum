import Foundation
import FUMStructuringOperatorMemory

// Привязка архива и входного потока. Допуск и точное содержимое записи определяет граф.
final class ГраницаВызовов {
  private let каталог: URL
  private let начало: String
  private let версии: String
  private let граф: (String) throws -> String
  private var цепь = sha256Digest(Data("fum.строки-вызовов.1".utf8))
  private var позиция = 0

  init(каталог: String, начало: String, версии: [String], граф: @escaping (String) throws -> String) throws {
    self.каталог = URL(fileURLWithPath: каталог, isDirectory: true)
    self.начало = начало
    self.версии = String(decoding: try JSONEncoder().encode(версии), as: UTF8.self)
    self.граф = граф
  }

  // В каждом звене ровно один предыдущий адрес и одна принятая строка, включая LF.
  func добавить(_ строка: Data) {
    var данные = Data(цепь.utf8)
    данные.append(строка)
    данные.append(10)
    цепь = sha256Digest(данные)
    позиция += строка.count + 1
  }

  private func запись(_ ответ: String, цепь: String, позиция: Int) throws
    -> (связь: String, состояние: Data, шапка: String)? {
    let хеш = String(decoding: try JSONEncoder().encode(цепь), as: UTF8.self)
    let результат = try граф("[\(начало),\(ответ),\(версии),\(хеш),\(позиция)]")
    let поля = try ОпределениеОператора.фрагментыJSON(результат.utf8)
    guard поля.count == 4, let допуск = поля["0"], let связь = поля["1"],
          let тело = поля["2"], let шапка = поля["3"],
          допуск == "true" || допуск == "false" else { throw CocoaError(.fileReadCorruptFile) }
    return допуск == "true" ? (связь, Data(тело.utf8), шапка) : nil
  }

  private func корень(_ адрес: String, _ связь: String) -> Data {
    Data("[\"\(адрес)\",\(связь)]".utf8)
  }

  func сохранить(_ ответ: String) throws -> String? {
    guard let данные = try запись(ответ, цепь: цепь, позиция: позиция) else { return nil }
    // Состояние может превышать сектор. Корневая ссылка записывается последней.
    let ключ = try АрхивЗаписейFUMA.сохранить(данные.состояние, в: каталог)
    return try АрхивЗапросовFUMA.сохранить(корень(ключ, данные.связь), в: каталог)
  }

  private func проверитьПрефикс(_ источник: FileHandle, до конец: Int) throws {
    var остаток = конец
    var строка = Data()
    let предел = ПределыИсполнения().байтовВхода
    while остаток > 0 {
      guard let блок = try источник.read(upToCount: min(8192, остаток)), !блок.isEmpty
      else { throw CocoaError(.fileReadCorruptFile) }
      остаток -= блок.count
      for байт in блок {
        if байт == 10 {
          добавить(строка)
          строка.removeAll(keepingCapacity: true)
        } else {
          guard строка.count < предел else { throw CocoaError(.fileReadTooLarge) }
          строка.append(байт)
        }
      }
    }
    guard строка.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
  }

  // Чтение по уже принятому адресу не меняет ни цепь, ни позицию живого потока.
  func прочитать(_ адрес: String) throws
    -> (ответ: String, цепь: String, байт: Int, шапка: String, состояние: String) {
    let данные = try АрхивЗапросовFUMA.прочитать(адрес, из: каталог)
    let поля = try ОпределениеОператора.фрагментыJSON(данные)
    guard let ссылка = поля["0"], let связь = поля["1"],
          let хеш = try ОпределениеОператора.фрагментыJSON(связь.utf8)["2"]
    else { throw CocoaError(.fileReadCorruptFile) }
    let ключ = try JSONDecoder().decode(String.self, from: Data(ссылка.utf8))
    let тело = try АрхивЗаписейFUMA.прочитать(ключ, из: каталог)
    let итог = try ОпределениеОператора.фрагментыJSON(тело)
    guard let байт = итог["1"].flatMap(Int.init), байт > 0, let состояние = итог["2"] else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let отпечаток = try JSONDecoder().decode(String.self, from: Data(хеш.utf8))
    let ответ = String(decoding: тело, as: UTF8.self)
    guard let проверено = try запись(ответ, цепь: отпечаток, позиция: байт),
          проверено.состояние == тело, корень(ключ, проверено.связь) == данные else {
      throw OperatorMemoryError.invalidFixture("Граница не соответствует входу или версии проверки")
    }
    return (ответ, отпечаток, байт, проверено.шапка, состояние)
  }

  func восстановить(_ адрес: String, из источник: FileHandle, сБайта смещение: Int?) throws
    -> (байт: Int, заголовок: String, состояние: String, записей: Int, строк: Int) {
    let принято = try прочитать(адрес)
    if let смещение {
      // Поставщик отдал только хвост. Предыдущий адрес уже подтверждён владельцем.
      цепь = принято.цепь
      позиция = смещение
    } else {
      try проверитьПрефикс(источник, до: принято.байт)
    }
    guard цепь == принято.цепь, позиция == принято.байт else {
      throw OperatorMemoryError.invalidFixture("Граница не соответствует входу или версии проверки")
    }
    guard let шаг = try ОпределениеОператора.фрагментыJSON(принято.состояние.utf8)["1"]
    else { throw CocoaError(.fileReadCorruptFile) }
    let счётчики = try ОпределениеОператора.фрагментыJSON(шаг.utf8)
    guard let записей = счётчики["1"].flatMap(Int.init), let строк = счётчики["2"].flatMap(Int.init)
    else { throw CocoaError(.fileReadCorruptFile) }
    return (принято.байт, принято.шапка, принято.состояние, записей, строк)
  }
}
