#if canImport(Metal) && canImport(CoreGraphics) && canImport(ImageIO)
import CryptoKit
import Foundation
import FUMStructuringOperatorMemory

private enum ОтказПодписиЧасов: Error {
  case аргументы
  case профиль
  case отпечаток(String)
  case граф(String)
  case подпись(String)
}

private func отпечаток(_ данные: Data) -> String {
  SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
}

private struct ВерсияВходаПодписи: Codable {
  let путь, версия, sha256: String

  func данные(в корень: URL) throws -> Data {
    let данные = try КонечныйВвод.определение(корень.appending(path: путь).path)
    guard отпечаток(данные) == sha256 else { throw ОтказПодписиЧасов.отпечаток(путь) }
    return данные
  }

  func определение(в корень: URL) throws -> ОпределениеОператора {
    try .разобрать(данные(в: корень))
  }
}

private struct ТекстовыйПрофильЧасов: Codable {
  let схема: String
  let числовойГраф, локаль, шрифт, метрики, контур, раскладка, растр: ВерсияВходаПодписи
}

private struct ПоляЛокалиЧасов: Decodable {
  struct Поле: Decodable {
    let файл, вид, ожидание: String
  }

  let версия: String
  let поля: [Поле]
}

private struct РезультатПодписиЧасов: Decodable {
  let подпись, категория, число, отказ: String?
}

func показатьПодписьЧасов(_ аргументы: [String]) throws {
  guard (5...6).contains(аргументы.count), аргументы[1].hasPrefix("/"), let целое = Int(аргументы[2])
  else { throw ОтказПодписиЧасов.аргументы }
  let десятая = Int(аргументы[3])
  guard десятая != nil || аргументы[3] == "-" else { throw ОтказПодписиЧасов.аргументы }

  let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory)
  let манифест = корень.appending(path: "fuma/packages/ограниченный-ldml/текстовый-профиль.json")
  let байтыПрофиля = try КонечныйВвод.определение(манифест.path)
  let профиль = try JSONDecoder().decode(ТекстовыйПрофильЧасов.self, from: байтыПрофиля)
  let локаль = try JSONDecoder().decode(ПоляЛокалиЧасов.self, from: профиль.локаль.данные(в: корень))
  guard профиль.схема == "fum.текстовая-подпись-часов.1", профиль.локаль.версия == "ru@\(локаль.версия)"
  else { throw ОтказПодписиЧасов.профиль }

  var поля: [String: String] = [:]
  for поле in локаль.поля {
    let ключ = поле.файл + ":" + поле.вид
    guard поля.updateValue(поле.ожидание, forKey: ключ) == nil else { throw ОтказПодписиЧасов.профиль }
  }
  if аргументы.count == 6 {
    let извлечённые = try JSONDecoder().decode([String: String].self,
      from: КонечныйВвод.определение(аргументы[5]))
    guard Set(извлечённые.keys) == Set(поля.keys) else { throw ОтказПодписиЧасов.профиль }
    поля = извлечённые
  }
  let вход = try JSONSerialization.data(withJSONObject: [
    "целое": целое, "десятая": десятая.map { $0 as Any } ?? NSNull(), "поля": поля,
  ], options: [.sortedKeys, .withoutEscapingSlashes])
  let числовойГраф = try профиль.числовойГраф.определение(в: корень)
  let ответ = try AutomationExecutor.выполнить(числовойГраф, вход: .текст(String(decoding: вход, as: UTF8.self))).результат
  guard case .текст(let json) = ответ else { throw ОтказПодписиЧасов.граф(профиль.числовойГраф.версия) }
  let итог = try JSONDecoder().decode(РезультатПодписиЧасов.self, from: Data(json.utf8))
  if let отказ = итог.отказ { throw ОтказПодписиЧасов.подпись(отказ) }
  guard let текст = итог.подпись, let категория = итог.категория, let число = итог.число
  else { throw ОтказПодписиЧасов.граф(профиль.числовойГраф.версия) }

  let растр = try РендерСтрокиMetal(шрифт: профиль.шрифт.данные(в: корень),
    метрики: профиль.метрики.определение(в: корень), контур: профиль.контур.определение(в: корень),
    размещение: профиль.раскладка.определение(в: корень), шейдер: профиль.растр.определение(в: корень))
  let ширина = 640, высота = 96
  let кадр = try растр.кадрСтроки(текст, выделение: текст.count..<текст.count,
    ширина: ширина, высота: высота, размер: 36, х: 16, база: 36)
  let маска = try кадр.растр.прочитатьМаску()
  guard маска.contains(255) else { throw CocoaError(.fileWriteUnknown) }
  let изображение = try РастрMetal.изображениеМаски(маска, ширина: ширина, высота: высота)
  try записатьPNG(изображение, аргументы[4])

  struct Квитанция: Encodable {
    let профиль: ТекстовыйПрофильЧасов
    let sha256Профиля, sha256Входа, sha256Маски: String
    let целое: Int
    let десятая: Int?
    let категория, число, подпись: String
    let границыГрафем: [Int]
  }

  let квитанция = Квитанция(профиль: профиль, sha256Профиля: отпечаток(байтыПрофиля),
    sha256Входа: отпечаток(вход), sha256Маски: отпечаток(Data(маска)), целое: целое, десятая: десятая,
    категория: категория, число: число, подпись: текст, границыГрафем: кадр.расположение.границыГрафем)
  try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(квитанция) + Data([10]))
}
#endif
