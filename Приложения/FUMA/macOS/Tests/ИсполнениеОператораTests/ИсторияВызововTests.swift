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

    func команда(_ действие: String, _ файл: URL, программа: URL? = nil, типВхода: String? = nil) throws -> Data {
        let аргументы = ["--история-вызовов", действие, каталог.path, файл.path] +
            (программа.map { [$0.path] } ?? []) + (типВхода.map { ["--тип-входа", $0] } ?? [])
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
    let сбойное = String(decoding: исходное, as: UTF8.self)
        .replacingOccurrences(of: "\"версия\":1", with: "\"версия\":3")
        .replacingOccurrences(of: "\"вход\"],2", with: "\"вход\"],-2")
    try Data(сбойное.utf8).write(to: источник)
    let крайнийВход = Data("9223372036854775807".utf8)
    try крайнийВход.write(to: вход)
    _ = try команда("сохранить", источник)
    let сбой = каталог.appendingPathComponent("ссылка-сбой.json")
    try команда("вызвать-с-записью-отказа", вход).write(to: сбой)
    _ = try команда("преобразовать", сбой, программа: преобразователь)
    let исправление = каталог.appendingPathComponent("ссылка-исправление.json")
    try команда("вызвать", вход).write(to: исправление)
    try FileManager.default.removeItem(at: источник)
    try FileManager.default.removeItem(at: вход)

    let сегмент = каталог.appendingPathComponent("сегмент.fumobs")
    let доПовторов = try Data(contentsOf: сегмент)
    struct Отказ: Decodable { let код: String }
    #expect(try JSONDecoder().decode(Отказ.self, from: команда("повторить", сбой)).код == "переполнение-JSON")
    let наблюдение = try #require(JSONSerialization.jsonObject(with: команда("повторить", исправление)) as? [String: Any])
    let результат = try #require(наблюдение["результат"] as? [String: Any])
    #expect(наблюдение["версияОпределения"] as? Int == 4)
    #expect(результат["значение"] as? String == "-9223372036854775807")
    #expect(try Data(contentsOf: сегмент) == доПовторов)

    let utf32 = корень.appendingPathComponent(
        "Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/Определения/UTF-8-в-UTF-32LE.json")
    let le = каталог.appendingPathComponent("ссылка-le.json")
    let be = каталог.appendingPathComponent("ссылка-be.json")
    let неверныйUTF8 = каталог.appendingPathComponent("ссылка-utf8-отказ.json")
    try FileManager.default.copyItem(at: utf32, to: источник)
    _ = try команда("сохранить", источник)
    try Data([0xD1, 0x91]).write(to: вход)
    try команда("вызвать", вход, типВхода: "байты").write(to: le)
    let другоеОпределение = try String(contentsOf: источник, encoding: .utf8)
        .replacingOccurrences(of: "\"порядок\": \"LE\"", with: "\"порядок\": \"BE\"")
        .replacingOccurrences(of: "\"версия\": 1", with: "\"версия\": 2")
    try Data(другоеОпределение.utf8).write(to: источник)
    _ = try команда("сохранить", источник)
    try команда("вызвать", вход, типВхода: "байты").write(to: be)
    try Data([0x41, 0xC2, 0x42]).write(to: вход)
    try команда("вызвать-с-записью-отказа", вход, типВхода: "байты").write(to: неверныйUTF8)
    try FileManager.default.removeItem(at: вход)
    try FileManager.default.removeItem(at: источник)

    let доПовторовБайт = try Data(contentsOf: сегмент)
    for (ссылка, байты) in [(le, [81, 4, 0, 0]), (be, [0, 0, 4, 81])] {
        let наблюдение = try #require(JSONSerialization.jsonObject(with: команда("повторить", ссылка)) as? [String: Any])
        let результат = try #require(наблюдение["результат"] as? [String: Any])
        #expect(результат["тип"] as? String == "байты")
        #expect(результат["значение"] as? [Int] == байты)
        #expect(наблюдение["скаляры"] as? [Int] == [1105])
    }
    let отказ = try #require(JSONSerialization.jsonObject(with: команда("повторить", неверныйUTF8)) as? [String: Any])
    #expect(отказ["позицияБайта"] as? Int == 2)
    #expect(отказ["началоПоследовательности"] as? Int == 1)
    #expect(try Data(contentsOf: сегмент) == доПовторовБайт)

    let ссылкаНаПромежуток = каталог.appendingPathComponent("ссылка-на-промежуток.json")
    let ссылкаСкаляр = каталог.appendingPathComponent("ссылка-скаляры.json")
    let ссылкаСуррогат = каталог.appendingPathComponent("ссылка-суррогат.json")
    try Data(#"""
    {"схема":"fum.определение-оператора.1","идентификатор":"сериализация-скаляров","версия":1,
     "правила":[],"шаги":[{"идентификатор":"упаковка","оператор":"упаковать-слова",
       "аргументы":{"ширина":4,"порядок":"LE"}}]}
    """#.utf8).write(to: источник)
    _ = try команда("сохранить", источник)
    let доНедоступногоИсточника = try Data(contentsOf: сегмент)
    #expect(throws: (any Error).self) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: [
            "--история-вызовов", "вызвать-с-записью-отказа", каталог.path,
            неверныйUTF8.path, "--тип-входа", "скаляры-из-вызова",
        ])
    }
    #expect(try Data(contentsOf: сегмент) == доНедоступногоИсточника)

    try команда("вызвать", be, типВхода: "скаляры-из-вызова").write(to: ссылкаНаПромежуток)
    let прямойВход = каталог.appendingPathComponent("ссылка-на-прямые-скаляры.json")
    try Data("[1105]".utf8).write(to: вход)
    try команда("вызвать", вход, типВхода: "скаляры").write(to: прямойВход)
    try Data("[101,769,128578]".utf8).write(to: вход)
    try команда("вызвать", вход, типВхода: "скаляры").write(to: ссылкаСкаляр)
    try Data("[55296]".utf8).write(to: вход)
    try команда("вызвать-с-записью-отказа", вход, типВхода: "скаляры").write(to: ссылкаСуррогат)
    try FileManager.default.removeItem(at: вход)
    try FileManager.default.removeItem(at: источник)

    let доПовторовСкаляров = try Data(contentsOf: сегмент)
    let изАрхива = try #require(JSONSerialization.jsonObject(with: команда("повторить", ссылкаНаПромежуток)) as? [String: Any])
    #expect(try команда("повторить", ссылкаНаПромежуток) == команда("повторить", прямойВход))
    let собранныеБайты = try #require(изАрхива["результат"] as? [String: Any])
    #expect(собранныеБайты["значение"] as? [Int] == [81, 4, 0, 0])
    let причиныПромежутка = try #require(JSONSerialization.jsonObject(with: команда("причины", ссылкаНаПромежуток)) as? [String: Any])
    let достигнуты = try #require(причиныПромежутка["достигнуты"] as? [String])
    let исходныйАдрес = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: be)) as? [String: Any])
    let номер = try #require(исходныйАдрес["номер"] as? Int)
    let хэш = try #require(исходныйАдрес["хэшЗаписи"] as? String)
    #expect(достигнуты.contains("версия:\(номер):\(хэш)"))
    let упаковка = try #require(JSONSerialization.jsonObject(with: команда("повторить", ссылкаСкаляр)) as? [String: Any])
    let упаковано = try #require(упаковка["результат"] as? [String: Any])
    #expect(упаковано["значение"] as? [Int] == [101, 0, 0, 0, 1, 3, 0, 0, 66, 246, 1, 0])
    #expect(try JSONDecoder().decode(Отказ.self, from: команда("повторить", ссылкаСуррогат)).код == "скаляр")
    #expect(try Data(contentsOf: сегмент) == доПовторовСкаляров)

}
