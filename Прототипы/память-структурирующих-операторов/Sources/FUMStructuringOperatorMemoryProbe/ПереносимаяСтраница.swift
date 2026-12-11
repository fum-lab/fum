import Foundation
import FUMStructuringOperatorMemory

enum ПереносимаяСтраница {
  private struct Рецепт: Decodable, Equatable {
    let схема: String
    let архитектура: ПереносимыйОбразFUMOS.Архитектура
    let цель: String
    let флаги: [String]
    let выравнивание: Int
  }

  private enum Отказ: Error {
    case неверныйИндекс, неизвестныйРецепт, сбойВыпуска(Int32)
  }

  static func выполнить(_ аргументы: [String]) throws {
    guard аргументы.count == 7, аргументы[5].hasPrefix("/"), аргументы[6].hasPrefix("/") else {
      throw CocoaError(.fileReadInvalidFileName)
    }
    let папка = URL(filePath: аргументы[1], directoryHint: .isDirectory)
    let индекс = try КонечныйВвод.определение(папка.appending(path: "образ.json").path)
    guard sha256Digest(индекс) == аргументы[2] else { throw Отказ.неверныйИндекс }
    let декодировщик = JSONDecoder()
    let образ = try декодировщик.decode(ПереносимыйОбразFUMOS.self, from: индекс)
    let узел = try декодировщик.decode(ПереносимыйОбразFUMOS.Профиль.self, from: Data(аргументы[3].utf8))
    let адрес = try декодировщик.decode(ЛогическийАдресFUMOS.self, from: Data(аргументы[4].utf8))
    let объекты = папка.appending(path: "objects", directoryHint: .isDirectory)
    let байты = try образ.прочитать(адрес, для: узел) { хэш in
      let путь = объекты.appending(path: хэш).path
      guard FileManager.default.fileExists(atPath: путь) else { return nil }
      return try КонечныйВвод.определение(путь)
    } восстановить: { вариант, данные, входы in
      let рецепт = try декодировщик.decode(Рецепт.self, from: данные)
      let arm = вариант.профиль.архитектура == .aarch64
      let ожидаемый = Рецепт(схема: "fum.рецепт-арифметической-страницы.1",
        архитектура: вариант.профиль.архитектура, цель: arm ? "aarch64-none-elf" : "riscv64-none-elf",
        флаги: arm ? ["-march=armv8-a"] : ["-march=rv64im", "-mabi=lp64", "-mno-relax"], выравнивание: 4096)
      guard рецепт == ожидаемый, входы.count == (arm ? 3 : 4),
            вариант.профиль.abi == (arm ? "aapcs64" : "lp64"),
            вариант.профиль.возможности == (arm ? ["a64"] : ["i", "m"]) else {
        throw Отказ.неизвестныйРецепт
      }
      return try выпустить(архитектура: рецепт.архитектура, входы: входы.dropLast(), сценарий: аргументы[5])
    }
    try байты.write(to: URL(filePath: аргументы[6]), options: .withoutOverwriting)
  }

  private static func выпустить(
    архитектура: ПереносимыйОбразFUMOS.Архитектура, входы: ArraySlice<Data>, сценарий: String
  ) throws -> Data {
    let файлы = FileManager.default
    let папка = файлы.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
    defer { try? файлы.removeItem(at: папка) }
    let входныеПути = try входы.enumerated().map { номер, байты in
      let путь = папка.appending(path: "вход-\(номер).json")
      try байты.write(to: путь)
      return путь.path
    }
    let выход = папка.appending(path: "страница.bin")
    let команда = Process()
    команда.executableURL = URL(filePath: "/bin/bash")
    команда.arguments = [сценарий, URL(filePath: CommandLine.arguments[0]).path,
                         архитектура.rawValue, выход.path] + входныеПути
    try команда.run()
    команда.waitUntilExit()
    guard команда.terminationStatus == 0 else { throw Отказ.сбойВыпуска(команда.terminationStatus) }
    return try КонечныйВвод.определение(выход.path)
  }
}
