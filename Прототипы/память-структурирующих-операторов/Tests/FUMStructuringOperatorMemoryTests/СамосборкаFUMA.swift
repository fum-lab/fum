import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

@Test(.timeLimit(.minutes(10)))
func самосборкаFUMAПовторяетОбразИПоведениеСледующегоЯдра() throws {
  var корень = URL(fileURLWithPath: #filePath)
  for _ in 0..<5 { корень.deleteLastPathComponent() }
  let профиль = корень.appendingPathComponent("fuma/packages/самопоставка-ядра-с-определениями")
  let сборка = корень.appendingPathComponent(
    "Прототипы/память-структурирующих-операторов/.build/самосборка-\(UUID().uuidString)")
  try FileManager.default.createDirectory(at: сборка, withIntermediateDirectories: false)
  defer { try? FileManager.default.removeItem(at: сборка) }

  func прочитать(_ путь: String) throws -> Data {
    try Data(contentsOf: профиль.appendingPathComponent(путь))
  }

  func собрать(_ пакет: УзелОпределения, _ версия: String) throws -> (URL, URL, URL) {
    let поля = try пакет.объект([
      "версия", "исходник", "программа", "способ", "схема", "эффектыРазрешены",
    ])
    let swift = Data(try поля["исходник"]!.строка().utf8)
    #expect(swift == (try прочитать("ожидание-ядра.swift")))
    let исходник = сборка.appendingPathComponent("\(версия).swift")
    try swift.write(to: исходник)
    let бинарник = сборка.appendingPathComponent("ядро-\(версия)")
    #if os(macOS)
    let команда = URL(fileURLWithPath: "/usr/bin/xcrun")
    #else
    let команда = URL(fileURLWithPath: "/usr/bin/env")
    #endif
    let компилятор = try ЗапускПроверки(команда, [
      "swiftc", "-swift-version", "6", "-strict-concurrency=complete", "-warnings-as-errors",
      "-parse-as-library", "-j", "1", исходник.path, "-o", бинарник.path,
    ], папка: сборка)
    try #require(компилятор.код == 0, "\(String(decoding: компилятор.вывод, as: UTF8.self))")

    let программа = try #require(поля["программа"])
    let файлПрограммы = сборка.appendingPathComponent("\(версия)-программа.json")
    try каноническиеДанные(программа).write(to: файлПрограммы)
    let запрос = сборка.appendingPathComponent("\(версия)-запрос.json")
    try каноническиеДанные(УзелОпределения.объект([
      "схема": .строка("fum.запрос-пакета-интерпретируемого-ядра.2"),
      "программа": программа,
    ])).write(to: запрос)
    return (бинарник, файлПрограммы, запрос)
  }

  let определение = try ОпределениеОператора.разобрать(прочитать("определение.json"))
  let исходныйВход = String(decoding: try прочитать("самовход.json"), as: UTF8.self)
  let первый = try AutomationExecutor.выполнить(определение, вход: .текст(исходныйВход))
  guard case .текст(let выпуск) = первый.результат else {
    throw ОшибкаИсполнения("самосборка", "Ожидался JSON пакета")
  }
  let пакетB = try ВводТекстаFUMA.узел(Data(выпуск.utf8))
  let (ядроB, программаB, запросB) = try собрать(пакетB, "B")

  let второй = try ЗапускПроверки(ядроB, [программаB.path, запросB.path], папка: сборка)
  try #require(второй.код == 0, "\(String(decoding: второй.вывод.prefix(512), as: UTF8.self))")
  let пакетC = try ВводТекстаFUMA.узел(второй.вывод)
  #expect(try каноническиеДанные(пакетB) == каноническиеДанные(пакетC))
  let (ядроC, программаC, запросC) = try собрать(пакетC, "C")

  let третий = try ЗапускПроверки(ядроC, [программаC.path, запросC.path], папка: сборка)
  try #require(третий.код == 0)
  #expect(третий.вывод == второй.вывод)

  for номер in 1...14 {
    let префикс = "проверки/runtime/\(String(format: "%02d", номер))"
    let пути = ["программа", "вход"].map { профиль.appendingPathComponent("\(префикс).\($0).json").path }
    let эталон = try каноническиеДанные(ВводТекстаFUMA.узел(прочитать("\(префикс).ожидание.json")))
    for ядро in [ядроB, ядроC] {
      let результат = try ЗапускПроверки(ядро, пути, папка: сборка)
      #expect(результат.код == (номер <= 3 ? 0 : 1), "Случай \(номер)")
      let наблюдение = try каноническиеДанные(ВводТекстаFUMA.узел(результат.вывод))
      #expect(наблюдение == эталон, "Случай \(номер)")
    }
  }
}
