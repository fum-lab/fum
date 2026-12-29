import CryptoKit
import Darwin
import Foundation
import Testing
@testable import ПланировщикПроцессов

@Test func замокСохраняетсяПриСменеИмени() throws {
    let фс = FileManager.default
    let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString).resolvingSymlinksInPath()
    try фс.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? фс.removeItem(at: каталог) }
    let снимок = каталог.appendingPathComponent("начало.json")
    let журнал = каталог.appendingPathComponent("переходы.jsonl")
    try JSONEncoder().encode(Планировщик(политика: .очередь)).write(to: снимок)
    let замок = try FileHandle(forReadingFrom: снимок)
    defer { try? замок.close() }
    try Data().write(to: журнал)
    try #require(flock(замок.fileDescriptor, LOCK_EX | LOCK_NB) == 0)
    try Data().write(to: журнал, options: .atomic)
    let запрос = (СистемныйВызов.создать(блок("task"), []), UInt64(0))
    #expect(throws: Отказ.занято) { try ИсторияДиспетчера.выполнить(каталог.path, запрос: запрос) }
    #expect(try Data(contentsOf: журнал).isEmpty)
    try #require(flock(замок.fileDescriptor, LOCK_UN) == 0)
    #expect(try ИсторияДиспетчера.выполнить(каталог.path, запрос: запрос).поколение == 1)
}

@Test func триЧастиСПрерыванием() throws {
    let начало = Планировщик(политика: .очередь)
    var история = try ИсторияДиспетчера(начало: начало, переходы: Data())
    let запуск = UUID()
    let а = try история.добавить(.создать(блок("task"), []), поколение: 0)
    let б = try история.добавить(.диспетчеризовать, поколение: 1)
    let в = try история.добавить(.начатьКоманду("task", запуск), поколение: 2)
    let г = try история.добавить(.прервать(блок("dialog", обработчик: true)), поколение: 3)
    func имя(_ строка: Data) -> String {
        "переходы-" + SHA256.hash(data: строка.dropLast()).map { String(format: "%02x", $0) }.joined() + ".jsonl"
    }
    let первый = имя(б), второй = имя(в)
    func открыть(_ части: [String: Data]) throws -> Планировщик {
        try ИсторияДиспетчера(начало: начало, переходы: г, имена: { Array(части.keys) }) { имя in
            guard let данные = части[имя] else { throw Отказ.недопустимыйФайл }
            return данные
        }.снимок
    }
    let итог = try открыть([первый: а + б, второй: в])
    #expect(итог == история.снимок)
    #expect(итог.стекПрерываний == ["task"])
    #expect(итог.процессорныйСлот == "dialog")
    #expect(итог.процессы.first { $0.блок.номерПроцесса == "task" }?.начатаяКоманда == запуск)
    for части in [[первый: в, второй: а + б], [второй: в], [первый: а + б],
                  [первый: а, второй: в], [первый: б + а, второй: в],
                  [первый: а + б, второй: в + в], [первый: а + б, второй: Data()]] {
        #expect(throws: (any Error).self) { try открыть(части) }
    }
}

// Привязка диска. Порог и решения о переходе проверяются в продолжить-журнал.fuma.
@Test func продолжениеДиспетчераНаДиске() throws {
    let фс = FileManager.default
    let каталог = фс.temporaryDirectory.appendingPathComponent(UUID().uuidString).resolvingSymlinksInPath()
    try фс.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? фс.removeItem(at: каталог) }
    let путь = каталог.path
    let начало = Планировщик(политика: .очередь)
    try JSONEncoder().encode(начало).write(to: каталог.appendingPathComponent("начало.json"))
    let файл = каталог.appendingPathComponent("переходы.jsonl")
    let команда = UUID()
    var эталон = try ИсторияДиспетчера(начало: начало, переходы: Data())
    let часть = String(repeating: "а ", count: 700_000)
    var до = Data()
    for вызов in [СистемныйВызов.создать(блок("task"), []), .диспетчеризовать,
                  .начатьКоманду("task", команда), .сохранитьКонтекст("task", часть)] {
        до.append(try эталон.добавить(вызов, поколение: эталон.снимок.поколение))
    }
    try до.write(to: файл)
    let вызов = СистемныйВызов.сохранитьКонтекст("task", часть + "б")
    let после = try эталон.добавить(вызов, поколение: 4)
    #expect(до.count + после.count > ИсторияДиспетчера.пределБайтов)
    let итог = try ИсторияДиспетчера.выполнить(путь, запрос: (вызов, 4))
    #expect(итог == эталон.снимок)
    #expect(try Data(contentsOf: файл) == после)
    let имена = try фс.contentsOfDirectory(at: каталог, includingPropertiesForKeys: nil)
    let архив = try #require(имена.first { $0.lastPathComponent.hasPrefix("переходы-") })
    #expect(try Data(contentsOf: архив) == до)
    #expect(try ИсторияДиспетчера.выполнить(путь) == итог)
    #expect(throws: (any Error).self) { try ИсторияДиспетчера.выполнить(путь, запрос: (вызов, 4)) }
    #expect(try Data(contentsOf: файл) == после)
    // Прерывание после сохранения копии, до замены активного имени.
    try до.write(to: файл, options: .atomic)
    #expect(try ИсторияДиспетчера.выполнить(путь).поколение == 4)
    try Data("подмена".utf8).write(to: архив, options: .atomic)
    #expect(throws: (any Error).self) { try ИсторияДиспетчера.выполнить(путь, запрос: (вызов, 4)) }
    #expect(try Data(contentsOf: файл) == до)
    try до.write(to: архив, options: .atomic)
    #expect(try ИсторияДиспетчера.выполнить(путь, запрос: (вызов, 4)) == итог)
    try Data().write(to: файл, options: .atomic)
    #expect(throws: (any Error).self) { try ИсторияДиспетчера.выполнить(путь) }
    try после.write(to: файл, options: .atomic)
    try до.dropLast().write(to: архив, options: .atomic)
    #expect(throws: (any Error).self) { try ИсторияДиспетчера.выполнить(путь) }
    try фс.removeItem(at: архив)
    #expect(throws: (any Error).self) { try ИсторияДиспетчера.выполнить(путь) }
}
