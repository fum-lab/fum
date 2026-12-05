import Darwin
import Foundation
import Testing
@testable import ИсполнениеОператора

@Test func штатнаяКомандаПовторяетВерсииИзЖурнала() throws {
    let временный = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: временный, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временный) }
    let физический = try #require(realpath(временный.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический))
    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<6 { корень.deleteLastPathComponent() }
    let план = корень.appendingPathComponent("fuma/packages/история-версий/переход.json")
    let источник = каталог.appendingPathComponent("определение.json")
    let вход = каталог.appendingPathComponent("вход")
    try Data("7".utf8).write(to: вход)

    func команда(_ действие: String, _ файл: URL, программа: URL? = nil) throws -> Data {
        let аргументы = ["--история-вызовов", действие, каталог.path, файл.path] + (программа.map { [$0.path] } ?? [])
        #expect(КомандноеИсполнениеОператора.выбран(аргументы: аргументы))
        return try #require(try? КомандноеИсполнениеОператора.выполнить(аргументы: аргументы), "Действие \(действие), вход \(файл.path)")
    }

    _ = try команда("начать", план)
    let исходное = Data("""
    {
      "схема":"fum.определение-оператора.2", "идентификатор":"масштаб", "версия":1,
      "правила":[], "определения":[], "шаги":[{
        "идентификатор":"счёт", "оператор":"вычислить-JSON", "аргументы":{"граф":{
          "схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],
          "результат":["умножить",["переменная","вход"],2]
        }}
      }]
    }
    """.utf8)
    try исходное.write(to: источник)
    _ = try команда("сохранить", источник)
    let первый = каталог.appendingPathComponent("ссылка-1.json")
    try команда("вызвать", вход).write(to: первый)
    let преобразователь = корень.appendingPathComponent("fuma/packages/история-версий/преобразовать-оператор.json")
    _ = try команда("преобразовать", первый, программа: преобразователь)
    try команда("вызвать", вход).write(to: каталог.appendingPathComponent("ссылка-2.json"))
    try FileManager.default.removeItem(at: источник)
    try FileManager.default.removeItem(at: вход)
    for (версия, результат) in [(1, "14"), (2, "21")] {
        let ссылка = каталог.appendingPathComponent("ссылка-\(версия).json")
        let определение = try команда("определение", ссылка)
        struct Определение: Decodable { let версия: Int }
        #expect(try JSONDecoder().decode(Определение.self, from: определение).версия == версия)
        struct Причины: Decodable {
            let достигнуты: [String]
            let недоступны: [String]
        }
        let причины = try JSONDecoder().decode(Причины.self, from: команда("причины", ссылка))
        #expect(причины.достигнуты.count == (версия == 1 ? 3 : 6))
        #expect(причины.недоступны.isEmpty)
        let ответ = try команда("повторить", ссылка)
        struct Результат: Decodable {
            struct Значение: Decodable { let значение: String }
            let версияОпределения: Int
            let результат: Значение
        }
        let наблюдение = try JSONDecoder().decode(Результат.self, from: ответ)
        #expect(наблюдение.версияОпределения == версия)
        #expect(наблюдение.результат.значение == результат)
    }
}
