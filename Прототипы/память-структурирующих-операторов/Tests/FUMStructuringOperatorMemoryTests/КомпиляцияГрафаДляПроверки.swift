import Foundation
@testable import FUMStructuringOperatorMemory

/// Генерирует вход компилятора SwiftPM в каталоге артефактов сборки.
final class КомпиляцияГрафаДляПроверки {
  private let папка: URL
  private let граф: URL
  private var каталогСборки: URL?
  private var исполняемые: [(ОпределениеОператора, URL)] = []

  init(пакет: URL) throws {
    папка = FileManager.default.temporaryDirectory.appendingPathComponent("проверка-графа-\(UUID().uuidString)")
    граф = папка.appendingPathComponent("Sources/Проверка/Граф.swift")
    try FileManager.default.createDirectory(at: граф.deletingLastPathComponent(), withIntermediateDirectories: true)
    do {
      try """
      // swift-tools-version: 6.0
      import PackageDescription
      let package = Package(
        name: "ПроверкаГрафа",
        platforms: [.macOS(.v14)],
        dependencies: [.package(name: "FUMStructuringOperatorMemory", path: \(String(reflecting: пакет.path)))],
        targets: [.executableTarget(
          name: "Проверка",
          dependencies: [.product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory")]
        )]
      )

      """.write(to: папка.appendingPathComponent("Package.swift"), atomically: true, encoding: .utf8)
      try Self.запуск.write(
        to: граф.deletingLastPathComponent().appendingPathComponent("main.swift"),
        atomically: true, encoding: .utf8)
    } catch {
      try? FileManager.default.removeItem(at: папка)
      throw error
    }
  }

  deinit {
    try? FileManager.default.removeItem(at: папка)
  }

  func выполнить(
    _ определение: ОпределениеОператора, _ вход: String,
    пределы: ПределыИсполнения = .init()
  ) throws -> String {
    let номер: Int
    let файл: URL
    if let сохранённый = исполняемые.firstIndex(where: { $0.0 == определение }) {
      номер = сохранённый
      файл = исполняемые[номер].1
    } else {
      номер = исполняемые.count
      let исходник = try ПереводГрафаВSwift.исходник(определение)
        + "\nlet номерПроверяемогоГрафа = \(номер)\n"
      try исходник.write(to: граф, atomically: true, encoding: .utf8)
      _ = try swift(["build", "--jobs", "3", "-Xswiftc", "-strict-concurrency=complete",
                     "-Xswiftc", "-warnings-as-errors"])
      let каталог = try каталогСборки ?? URL(fileURLWithPath:
        swift(["build", "--show-bin-path"]).trimmingCharacters(in: .newlines))
      каталогСборки = каталог
      файл = каталог.appendingPathComponent("граф-\(исполняемые.count)")
      try FileManager.default.copyItem(at: каталог.appendingPathComponent("Проверка"), to: файл)
      исполняемые.append((определение, файл))
    }
    // Foundation на macOS может нормализовать Unicode в argv. Передаём вход как байты.
    let ответ = try запустить(файл, [
      Data(вход.utf8).base64EncodedString(), String(пределы.байтовВхода),
      String(пределы.байтовРезультата), String(пределы.операций),
    ])
    let метка = "\(номер)\n"
    guard ответ.hasPrefix(метка) else {
      throw ОшибкаИсполнения("проверка-Swift", "У \(определение.идентификатор) ожидалась метка \(номер). Получено: \(ответ.prefix(140))")
    }
    return String(ответ.dropFirst(метка.count))
  }

  func повторить(_ исходник: String, _ запись: URL) throws -> String {
    try повторить(исходник, [запись])
  }

  func повторить(_ исходник: String, _ записи: [URL]) throws -> String {
    try выполнить(исходник: исходник, запуск: """
    import Foundation
    import FUMStructuringOperatorMemory
    for путь in CommandLine.arguments.dropFirst() {
      let запись = try ВоспроизводимыйГраф.открыть(URL(fileURLWithPath: путь))
      print(try выполнитьГраф(запись))
    }
    """, аргументы: записи.map(\.path))
  }

  func выполнить(исходник: String, запуск: String, аргументы: [String]) throws -> String {
    try исходник.write(to: граф, atomically: true, encoding: .utf8)
    try запуск.write(to: граф.deletingLastPathComponent().appendingPathComponent("main.swift"),
              atomically: true, encoding: .utf8)
    _ = try swift(["build", "--jobs", "3", "-Xswiftc", "-strict-concurrency=complete",
                   "-Xswiftc", "-warnings-as-errors"])
    let путь = try swift(["build", "--show-bin-path"]).trimmingCharacters(in: .newlines)
    return try запустить(URL(fileURLWithPath: путь).appendingPathComponent("Проверка"), аргументы)
  }

  private func swift(_ аргументы: [String]) throws -> String {
    #if os(macOS)
    let путь = "/usr/bin/xcrun"
    let команда = ["swift"]
    #else
    let путь = "/usr/bin/env"
    let команда = ["swift"]
    #endif
    return try запустить(URL(fileURLWithPath: путь), команда + аргументы)
  }

  private func запустить(_ файл: URL, _ аргументы: [String]) throws -> String {
    let запуск = try ЗапускПроверки(файл, аргументы, папка: папка)
    let ответ = String(decoding: запуск.вывод, as: UTF8.self)
    guard запуск.код == 0 else {
      throw ОшибкаИсполнения("проверка-Swift", String(ответ.suffix(6000)))
    }
    return ответ
  }

  private static let запуск = """
    import Foundation
    import FUMStructuringOperatorMemory

    let аргументы = CommandLine.arguments
    guard аргументы.count == 5, let вход = Data(base64Encoded: аргументы[1]),
      let байтовВхода = Int(аргументы[2]), let байтовРезультата = Int(аргументы[3]),
      let операций = Int(аргументы[4])
    else { exit(64) }
    let пределы = ПределыИсполнения(
      байтовВхода: байтовВхода, байтовРезультата: байтовРезультата, операций: операций)
    print(номерПроверяемогоГрафа)
    do {
      let результат = try выполнитьГраф(String(decoding: вход, as: UTF8.self), пределы: пределы)
      print("значение")
      print(результат)
    } catch let ошибка as ОшибкаИсполнения {
      print("диагностика")
      print(String(decoding: try каноническиеДанные(ошибка), as: UTF8.self))
    }

    """
}

struct ЗапускПроверки {
  let код: Int32
  let вывод: Data

  init(_ файл: URL, _ аргументы: [String], папка: URL) throws {
    let процесс = Process()
    процесс.executableURL = файл
    процесс.currentDirectoryURL = папка
    процесс.arguments = аргументы
    let выход = Pipe()
    процесс.standardOutput = выход
    процесс.standardError = выход
    try процесс.run()
    let байты = выход.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit else {
      throw ОшибкаИсполнения("проверка-Swift", "Процесс завершился сигналом \(процесс.terminationStatus)")
    }
    код = процесс.terminationStatus
    вывод = байты
  }
}
