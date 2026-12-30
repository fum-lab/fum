import Foundation
import FUMStructuringOperatorMemory

// В архиве хранится одно неизменное свидетельство FMR3 для всей ветви.
// Состав и допустимость корня определяет связать-границу-гостя.fuma.
final class ГраницаГостя {
  private let архив: URL
  private let хост: ГраницаВызовов
  private let версия: String
  private let граф: (String) throws -> String
  private(set) var свидетельство: String?

  init(архив: URL, хост: ГраницаВызовов, проверка: (String, (String) throws -> String)) {
    self.архив = архив
    self.хост = хост
    (версия, граф) = проверка
  }

  private func связать(_ запись: String, хеш: String, текущий: String) throws -> Data {
    let поля = try ОпределениеОператора.фрагментыJSON(запись.utf8)
    guard let ссылка = поля["2"] else { throw CocoaError(.fileReadCorruptFile) }
    let основание = try JSONDecoder().decode(String.self, from: Data(ссылка.utf8))
    let начало = try хост.прочитать(основание).ответ
    let итог = try основание == текущий ? начало : хост.прочитать(текущий).ответ
    let ответ = try граф("[\"\(версия)\",\"\(хеш)\",\(запись),\(начало),\"\(текущий)\",\(итог)]")
    let части = try ОпределениеОператора.фрагментыJSON(ответ.utf8)
    guard части.count == 2, части["0"] == "true", let корень = части["1"] else {
      throw OperatorMemoryError.invalidFixture("Граф отклонил связь границ гостя и хоста")
    }
    return Data(корень.utf8)
  }

  func прочитать(_ адрес: String) throws -> String {
    let данные = try АрхивЗапросовFUMA.прочитать(адрес, из: архив)
    let поля = try JSONDecoder().decode([String].self, from: данные)
    guard поля.count == 4 else { throw CocoaError(.fileReadCorruptFile) }
    let запись = try АрхивЗаписейFUMA.прочитать(поля[2], из: архив)
    let исходная = String(decoding: запись, as: UTF8.self)
    guard try связать(исходная, хеш: поля[2], текущий: поля[3]) == данные else {
      throw OperatorMemoryError.invalidFixture("Не совпала версия связи границ")
    }
    свидетельство = исходная
    return поля[3]
  }

  func сохранить(_ корень: String, гость: МестаГостя?) throws -> (адрес: String, свидетельство: String) {
    guard let запись = try гость?.свидетельство(корень) ?? свидетельство else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let хеш = try АрхивЗаписейFUMA.сохранить(Data(запись.utf8), в: архив)
    let данные = try связать(запись, хеш: хеш, текущий: корень)
    return (try АрхивЗапросовFUMA.сохранить(данные, в: архив), запись)
  }
}
