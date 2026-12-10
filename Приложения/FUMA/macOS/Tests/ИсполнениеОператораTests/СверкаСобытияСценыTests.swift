import Darwin
import Foundation
import Testing
@testable import ИсполнениеОператора

private let делениеDouble = "Swift.Double./(Double,Double)"
private let часы = "Foundation.Date.timeIntervalSinceReferenceDate()"

@MainActor private func запись(_ шаги: [ШагСобытияFUMA], ответы: [String]? = nil,
                              ошибка: String? = nil) -> ЖурналСобытийСцены.Наблюдение {
    let событие = "00000000-0000-0000-0000-000000000001"
    return ЖурналСобытийСцены.Наблюдение(неполныйХвост: false,
        состояние: ответы == nil ? "исход-неизвестен" : ошибка == nil ? "выполнено" : "отказ",
        вход: ЖурналСобытийСцены.Вход(событие: событие, элемент: "surface", источник: "pointer", окно: nil,
            поля: ["xFraction": "0.5"], программа: шаги),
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

@Test @MainActor func лентаСценыЧитаетПодтверждённыйПрефиксПрерванногоСобытия() throws {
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
    #expect(try Data(contentsOf: файл) == байты)
}
