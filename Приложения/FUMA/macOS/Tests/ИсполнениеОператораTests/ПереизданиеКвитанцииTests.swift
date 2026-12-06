import Darwin
import Foundation
import FUMStructuringOperatorMemory
import КонтейнерНаблюдений
import Testing
@testable import ИсполнениеОператора

@Test func восстановлениеКвитанцииПроверяетВидимостьИСинхронизацию() throws {
    let временный = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: временный, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временный) }
    let физический = try #require(realpath(временный.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический))
    let файл = каталог.appendingPathComponent("сегмент.fumobs")
    let определение = каталог.appendingPathComponent("определение.json")
    let вход = каталог.appendingPathComponent("вход.txt")
    try РесурсыОпределений.прочитать("нормализация").write(to: определение)
    try Data("  ПРИВЕТ\n  ЁЖ  ".utf8).write(to: вход)
    let запрос = UUID().uuidString.lowercased()
    let аргументы = ["--выполнить-оператор", "--определение", определение.path,
        "--вход", вход.path, "--тип-входа", "текст", "--журнал", каталог.path,
        "--идентификатор-запроса", запрос]
    let прочитать = ["--состояние-запроса", запрос, "--журнал", каталог.path]
    let выдать = ["--переиздать-квитанцию", запрос, "--журнал", каталог.path]

    func состояние(_ команда: [String] = прочитать) throws -> String? {
        let ответ = try КомандноеИсполнениеОператора.выполнить(аргументы: команда)
        return (try JSONSerialization.jsonObject(with: ответ) as? [String: String])?["состояние"]
    }
    #expect(try состояние() == "отсутствует")
    #expect(!FileManager.default.fileExists(atPath: файл.path))
    #expect(throws: ОшибкаКонтейнера.нетЗаписи) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: выдать)
    }

    try Сегмент(кореньДанных: каталог, запись: true).закрыть()
    let отказСинхронизации = ФайловыеОперации(запись: ФайловыеОперации.системные.запись,
        синхронизация: { _ in throw ОшибкаКонтейнера.система(EIO) })
    #expect(throws: ОшибкаКонтейнера.система(EIO)) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы, операции: отказСинхронизации)
    }
    let до = try Data(contentsOf: файл)
    #expect(try состояние() == "запись-видима")
    #expect(throws: ОшибкаКонтейнера.система(EIO)) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: выдать, операции: отказСинхронизации)
    }
    #expect(try Data(contentsOf: файл) == до)
    let повтор = try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы) {
        #expect($0.стадия != "исполнение")
    }
    try Data("Другой вход".utf8).write(to: вход)
    #expect(throws: ОшибкаКонтейнера.конфликтИдентификатора) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы)
    }
    try FileManager.default.removeItem(at: определение)
    try FileManager.default.removeItem(at: вход)
    #expect(try КомандноеИсполнениеОператора.выполнить(аргументы: выдать) == повтор)
    #expect(try Data(contentsOf: файл) == до)

    let хвост = до + Data([0])
    try хвост.write(to: файл)
    #expect(try состояние() == "неполный-хвост")
    #expect(throws: ОшибкаКонтейнера.неполныйХвост) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: выдать)
    }
    #expect(try Data(contentsOf: файл) == хвост)
}
