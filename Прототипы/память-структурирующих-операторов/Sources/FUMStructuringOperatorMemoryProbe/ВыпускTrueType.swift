import Foundation
import FUMStructuringOperatorMemory

enum ВыпускTrueType {
  private enum Отказ: Error {
    case аргументыЭкспорта
    case отпечатокСнимка
    case отпечатокОпределений
  }

  static func выполнить(_ аргументы: [String]) throws {
    let изАрхива = аргументы.first == "экспорт-редакции-ttf"
    guard аргументы.count == (изАрхива ? 6 : 5) else {
      throw Отказ.аргументыЭкспорта
    }
    let снимок = try КонечныйВвод.прочитатьШрифт(.standardInput)
    guard sha256Digest(снимок) == аргументы[2] else {
      throw Отказ.отпечатокСнимка
    }
    let экспорт = try ЭкспортШрифтаTTF(каталогОпределений: URL(fileURLWithPath: аргументы[1]))
    guard экспорт.отпечатокОпределений == аргументы[3] else {
      throw Отказ.отпечатокОпределений
    }
    let байты: Data
    if изАрхива {
      let история = try JSONDecoder().decode(ИсторияШрифтаTTF.self, from: снимок)
      байты = try экспорт.данные(редакция: аргументы[5], история: история)
    } else {
      let вход = try JSONDecoder().decode(ЭкспортШрифтаTTF.Вход.self, from: снимок)
      байты = try экспорт.данные(вход)
    }
    let файл = URL(fileURLWithPath: аргументы[4])
    let временный = файл.deletingLastPathComponent().appendingPathComponent(".fum-ttf-" + UUID().uuidString)
    let файлы = FileManager.default
    try файлы.createDirectory(at: временный, withIntermediateDirectories: false,
                               attributes: [.posixPermissions: 0o700])
    defer { try? файлы.removeItem(at: временный) }
    let заготовка = временный.appendingPathComponent("шрифт.ttf")
    try байты.write(to: заготовка, options: .withoutOverwriting)
    try файлы.linkItem(at: заготовка, to: файл)
    print(sha256Digest(байты))
  }
}
