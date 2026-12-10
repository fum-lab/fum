import CryptoKit
import Darwin
import Foundation
import КонтейнерНаблюдений
import Testing
@testable import ИсполнениеОператора

private let делениеDouble = "Swift.Double./(Double,Double)"
private let часы = "Foundation.Date.timeIntervalSinceReferenceDate()"

@MainActor private func запись(_ шаги: [ШагСобытияFUMA], ответы: [String]? = nil,
                              ошибка: String? = nil, чистыеШаги: [Int]? = nil)
    -> ЖурналСобытийСцены.Наблюдение {
    let событие = "00000000-0000-0000-0000-000000000001"
    return ЖурналСобытийСцены.Наблюдение(неполныйХвост: false,
        состояние: ответы == nil ? "исход-неизвестен" : ошибка == nil ? "выполнено" : "отказ",
        вход: ЖурналСобытийСцены.Вход(событие: событие, элемент: "surface", источник: "pointer", окно: nil,
            поля: ["xFraction": "0.5"], программа: шаги, чистыеШаги: чистыеШаги),
        исход: ответы.map { ЖурналСобытийСцены.Исход(событие: событие,
            ответы: $0.map(ОтветШагаСцены.init), ошибка: ошибка) })
}

@Test @MainActor func сверкаСценыБерётВнешнееЗначениеИзИстории() async throws {
    let шаги: [ШагСобытияFUMA] = [
        .init(операция: часы, аргументы: [:]),
        .init(операция: делениеDouble, аргументы: ["1": "$результат:1", "2": "2"])
    ]
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(запись(шаги, ответы: ["64", "32"]), каталог: .общий)
    #expect(код == 0)
    #expect(отчёт.шаги.map(\.состояние) == [.изИстории, .совпало])
    #expect(отчёт.шаги.first?.текущийОтвет == nil)
    #expect(отчёт.шаги.last?.текущийОтвет?.результат == "32")
}

@Test @MainActor func сверкаСценыВыявляетРасхождениеВОдномШаге() async throws {
    let шаги: [ШагСобытияFUMA] = [
        .init(операция: делениеDouble, аргументы: ["1": "$событие:xFraction", "2": "2"]),
        .init(операция: делениеDouble, аргументы: ["1": "$результат:1", "2": "2"])
    ]
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(запись(шаги, ответы: ["0.4", "0.2"]), каталог: .общий)
    #expect(код == 3)
    #expect(отчёт.шаги.map(\.состояние) == [.расхождение, .совпало])
    #expect(отчёт.шаги.first?.текущийОтвет?.результат == "0.25")
}

@Test @MainActor func сверкаСценыОстанавливаетсяНаЗаписанномОтказе() async throws {
    let шаги: [ШагСобытияFUMA] = [
        .init(операция: делениеDouble, аргументы: ["1": "1", "2": "0"]),
        .init(операция: часы, аргументы: [:])
    ]
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(
        запись(шаги, ответы: [], ошибка: "недопустимый-результат"), каталог: .общий)
    #expect(код == 0)
    #expect(отчёт.шаги.map(\.состояние) == [.совпало])
    #expect(отчёт.шаги.first?.текущаяОшибка == "недопустимый-результат")
}

@Test @MainActor func сверкаСценыПоказываетПропуски() async throws {
    let шаги: [ШагСобытияFUMA] = [
        .init(операция: часы, аргументы: [:]),
        .init(операция: делениеDouble, аргументы: ["1": "$результат:1", "2": "2"]),
        .init(операция: делениеDouble, аргументы: ["1": "@элемент", "2": "2"])
    ]
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(
        запись(шаги, ответы: [String(repeating: "1", count: 65_537), "32", "1"]), каталог: .общий)
    #expect(код == 4)
    #expect(отчёт.шаги.map(\.состояние) == [.изИстории, .нетВхода, .нетВхода])
    #expect(отчёт.шаги.first?.сохранённыйОтвет?.хэш != nil)
    let (неизвестный, кодНеизвестного) = try await СверкаСобытияСцены.выполнить(запись(шаги), каталог: .общий)
    #expect(кодНеизвестного == 4)
    #expect(неизвестный.состояние == "исход-неизвестен")
    #expect(неизвестный.шаги.isEmpty)
}

@Test @MainActor func сверкаСценыПроверяетОснованиеДляПересчёта() {
    typealias Эффект = КаталогAPI.Эффект
    #expect(КаталогAPI.общий.допускаетПересчёт(делениеDouble))
    #expect(!КаталогAPI.общий.допускаетПересчёт(часы))
    #expect(!КаталогAPI.общий.допускаетПересчёт("Swift.Int.advanced(Int,Int)"))
    #expect(!КаталогAPI.общий.допускаетПересчёт("Swift.UInt64.distance(UInt64,UInt64)"))
    let подмена = "{ $0 + $1 } as @Sendable (Double, Double) -> Double"
    #expect(Эффект.определить(делениеDouble, "Double", подмена, изменяет: false) == .неизвестен)
}

@Test func сверкаСценыСравниваетБайтыОтвета() {
    #expect(ОтветШагаСцены("\u{00E9}\u{0065}\u{0301}").совпадает("e\u{0301}\u{00E9}") == false)
    let ответ = String(repeating: "ё", count: 33_000)
    #expect(ОтветШагаСцены(ответ).совпадает(ответ))
    #expect(!ОтветШагаСцены(ответ).совпадает(String(repeating: "ю", count: 33_000)))
}

@Test @MainActor func лентаСценыЧитаетПодтверждённыйПрефиксПрерванногоСобытия() async throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("fum-сцена-\(UUID())", isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    let событие: UUID
    do {
        let журнал = try ЖурналСобытийСцены(каталог: каталог)
        let вход = try журнал.начать(элемент: "surface", источник: "pointer", окно: nil, поля: [:],
            программа: [.init(операция: делениеDouble, аргументы: ["1": "64", "2": "2"]),
                        .init(операция: часы, аргументы: [:])])
        событие = try #require(UUID(uuidString: вход.событие))
        try журнал.сохранитьВызов(вход, номер: 1, аргументы: ["1": "64", "2": "2"])
        try журнал.сохранитьОтвет(вход, номер: 1, ответ: ОтветШагаСцены("32"))
        try журнал.сохранитьВызов(вход, номер: 2, аргументы: [:])
    }
    let файл = каталог.appendingPathComponent("сегмент.fumobs")
    let байты = try Data(contentsOf: файл)
    let лента = try ЖурналСобытийСцены.прочитатьЛенту(каталог: каталог, событие: событие)
    let объект = try #require(JSONSerialization.jsonObject(with: лента) as? [String: Any])
    let строки = try #require(объект["строки"] as? [[String: Any]])
    #expect(строки.map { $0.keys.first } == ["вход", "шаг", "ответ", "шаг", "исход"])
    #expect((строки.last?["исход"] as? [String: Any])?["состояние"] as? String == "исход-неизвестен")
    let проверка = try await ЖурналСобытийСцены.сверить(каталог: каталог, событие: событие)
    #expect(проверка.код == 4)
    let отчёт = try #require(JSONSerialization.jsonObject(with: проверка.данные) as? [String: Any])
    let шаги = try #require(отчёт["шаги"] as? [[String: Any]])
    #expect(шаги.compactMap { $0["состояние"] as? String } == ["совпало", "исход-неизвестен"])
    #expect(шаги.last?["текущийОтвет"] == nil)
    let наблюдение = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: событие)
    var вызовы: [String] = []
    let (сверка, код) = try await СверкаСобытияСцены.выполнить(наблюдение, каталог: .общий) { операция, аргументы, память in
        вызовы.append(операция)
        return try await КаталогAPI.общий.вызвать(операция, аргументы: аргументы, память: &память)
    }
    #expect(код == 4)
    #expect(вызовы == [делениеDouble])
    #expect(сверка.шаги.map(\.состояние) == [.совпало, .нетИсхода])
    #expect(try Data(contentsOf: файл) == байты)
}

@Test @MainActor func сверкаСценыОтклоняетПодменуАргументовПриТомЖеОтвете() async throws {
    let шаги: [ШагСобытияFUMA] = [
        .init(операция: делениеDouble, аргументы: ["1": "64", "2": "2"]),
        .init(операция: часы, аргументы: [:])
    ]
    var запись = запись(шаги, ответы: ["32", "1"])
    запись.след = [
        .init(аргументы: try ОтветШагаСцены(аргументы: ["1": "32", "2": "1"]), ответ: ОтветШагаСцены("32")),
        .init(аргументы: try ОтветШагаСцены(аргументы: ["лишний": "1"]), ответ: ОтветШагаСцены("1"))
    ]
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(запись, каталог: .общий)
    #expect(код == 3)
    #expect(отчёт.шаги.map(\.состояние) == [.расхождение, .расхождение])
    #expect(отчёт.шаги.allSatisfy { $0.текущийОтвет == nil })
}

@Test @MainActor func сверкаСценыУчитываетАрхивныйДопускПересчёта() async throws {
    let шаг = ШагСобытияFUMA(операция: делениеDouble, аргументы: ["1": "64", "2": "2"])
    let тоЧтоБыло = запись([шаг], ответы: ["32"], чистыеШаги: [])
    let (отчёт, код) = try await СверкаСобытияСцены.выполнить(тоЧтоБыло, каталог: .общий)
    #expect(код == 4)
    #expect(отчёт.шаги.map(\.состояние) == [.изИстории])
    #expect(отчёт.шаги.first?.текущийОтвет == nil)
}

@Test @MainActor func сверкаСценыЧитаетИтогПоСсылкамНаОтветы() async throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("fum-сцена-\(UUID())", isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    let id: String
    do {
        let журнал = try ЖурналСобытийСцены(каталог: каталог)
        let вход = try журнал.начать(элемент: "surface", источник: "pointer", окно: nil, поля: [:],
            программа: [.init(операция: делениеDouble, аргументы: ["1": "64", "2": "2"])])
        id = вход.событие
        let ответ = ОтветШагаСцены("32")
        try журнал.сохранитьВызов(вход, номер: 1, аргументы: ["1": "64", "2": "2"])
        try журнал.сохранитьОтвет(вход, номер: 1, ответ: ответ)
        _ = try журнал.завершить(вход, ответы: [ответ], ошибка: nil)
    }

    let безОтвета = каталог.appendingPathComponent("нет-ответа", isDirectory: true)
    try FileManager.default.createDirectory(at: безОтвета, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    let итог: Data
    do {
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false)
        let неполнаяКопия = try Сегмент(кореньДанных: безОтвета, запись: true)
        итог = try сегмент.извлечь(id + ":исход")
        for запись in сегмент.записи where запись.описание.идентификатор != id + ":ответ-1" {
            let описание = запись.описание
            _ = try неполнаяКопия.добавить(описание, данные: сегмент.извлечь(описание.идентификатор))
        }
    }
    let поля = try #require(JSONSerialization.jsonObject(with: итог) as? [String: Any])
    #expect(поля["ответы"] == nil)
    #expect(поля["ответовИзШагов"] as? Int == 1)
    let прежнийИтог = try JSONEncoder().encode(ЖурналСобытийСцены.Исход(
        событие: id, ответы: [ОтветШагаСцены("32")], ошибка: nil))
    #expect(итог.count < прежнийИтог.count)
    let событие = try #require(UUID(uuidString: id))
    #expect(throws: ОшибкаКонтейнера.повреждение) {
        try ЖурналСобытийСцены.наблюдение(каталог: безОтвета, событие: событие)
    }
    let наблюдение = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: событие)
    #expect(наблюдение.исход?.ответы.first?.результат == "32")
    let сверка = try await ЖурналСобытийСцены.сверить(каталог: каталог, событие: событие)
    #expect(сверка.код == 0)
}

@Test @MainActor func сверкаСценыВосстанавливаетПромежуточныйОтветИзИстории() async throws {
    let путь = FileManager.default.temporaryDirectory
        .appendingPathComponent("fum-сцена-\(UUID())", isDirectory: true)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: путь) }
    let физический = try #require(realpath(путь.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический), isDirectory: true)
    func отпечаток(_ текст: String) throws -> ОтветШагаСцены {
        let хэш = SHA256.hash(data: Data(текст.utf8)).map { String(format: "%02x", $0) }.joined()
        let данные = try JSONSerialization.data(withJSONObject: ["байтов": текст.utf8.count, "хэш": хэш])
        return try JSONDecoder().decode(ОтветШагаСцены.self, from: данные)
    }
    let программа: [ШагСобытияFUMA] = [
        .init(операция: часы, аргументы: [:]),
        .init(операция: делениеDouble, аргументы: ["1": "$результат:1", "2": "2"]),
        .init(операция: делениеDouble, аргументы: ["1": "$результат:2", "2": "2"])
    ]
    let события: [UUID]
    do {
        let журнал = try ЖурналСобытийСцены(каталог: каталог)
        события = try [ОтветШагаСцены("64"), отпечаток("64"), отпечаток("63")].map { промежуточный in
            let вход = try журнал.начать(элемент: "surface", источник: "pointer", окно: nil,
                поля: [:], программа: программа)
            let ответы = [ОтветШагаСцены("128"), промежуточный, ОтветШагаСцены("32")]
            let аргументы = [[:], ["1": "128", "2": "2"], ["1": "64", "2": "2"]]
            for (индекс, ответ) in ответы.enumerated() {
                try журнал.сохранитьВызов(вход, номер: индекс + 1, аргументы: аргументы[индекс])
                try журнал.сохранитьОтвет(вход, номер: индекс + 1, ответ: ответ)
            }
            _ = try журнал.завершить(вход, ответы: ответы, ошибка: nil)
            return try #require(UUID(uuidString: вход.событие))
        }
    }

    let файл = каталог.appendingPathComponent("сегмент.fumobs")
    let байты = try Data(contentsOf: файл)
    for (индекс, событие) in события.enumerated() {
        let наблюдение = try ЖурналСобытийСцены.наблюдение(каталог: каталог, событие: событие)
        #expect(наблюдение.исход?.ответы[1].результат == (индекс == 0 ? "64" : nil))
        let (отчёт, код) = try await СверкаСобытияСцены.выполнить(наблюдение, каталог: .общий)
        #expect(отчёт.шаги.first?.состояние == .изИстории && отчёт.шаги.first?.текущийОтвет == nil)
        if индекс == 2 {
            #expect(код == 3)
            #expect(отчёт.шаги.map(\.состояние) == [.изИстории, .расхождение, .нетВхода])
        } else {
            #expect(код == 0)
            #expect(отчёт.шаги.map(\.состояние) == [.изИстории, .совпало, .совпало])
            #expect(отчёт.шаги.last?.текущийОтвет?.результат == "32")
        }
    }
    #expect(try Data(contentsOf: файл) == байты)
}
