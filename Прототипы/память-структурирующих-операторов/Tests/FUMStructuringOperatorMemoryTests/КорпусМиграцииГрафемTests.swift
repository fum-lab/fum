import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

private struct ВекторМиграцииГрафем {
    let строка: Int
    let текст: String
    let цель: Int
    var историческийСвидетель: Bool { строка == 785 }
}

private struct НаблюдениеМиграцииГрафем: Codable {
    let вход: String
    let ответ: Int
}

private struct ВходКлассификацииГрафем: Encodable {
    struct Эталон: Encodable {
        let вход: String
        let история, цель: Int
    }

    let эталон: Эталон
    let история, интерпретатор, swift: НаблюдениеМиграцииГрафем
    let правило: String
}

@Test(.enabled(if: ProcessInfo.processInfo.environment["FUMA_GRAPHEME_MIGRATION_CORPUS"] != nil))
func корпусМиграцииГрафемСверяетФактическиеИсполнения() throws {
    let среда = ProcessInfo.processInfo.environment
    let файлКорпуса = try #require(среда["FUMA_GRAPHEME_MIGRATION_CORPUS"])
    let выход = URL(fileURLWithPath: try #require(среда["FUMA_GRAPHEME_MIGRATION_OUTPUT"]))
    let корпус = try Data(contentsOf: URL(fileURLWithPath: файлКорпуса))
    try #require(sha256Digest(корпус) ==
        "sha256:e2d134d2c52919bace503ebb6a551c1855fe1a1faec18478c78fff254a1793ec")
    let векторы = try String(decoding: корпус, as: UTF8.self)
        .split(separator: "\n", omittingEmptySubsequences: false).enumerated().compactMap { индекс, строка in
            let поля = строка.prefix { $0 != "#" }.split(whereSeparator: \.isWhitespace)
            guard !поля.isEmpty else { return nil as ВекторМиграцииГрафем? }
            let скаляры = try поля.filter { $0 != "÷" && $0 != "×" }.map {
                try #require(UInt32($0, radix: 16).flatMap(Unicode.Scalar.init))
            }
            return ВекторМиграцииГрафем(строка: индекс + 1,
                текст: String(String.UnicodeScalarView(скаляры)), цель: поля.filter { $0 == "÷" }.count - 1)
        }
    try #require(векторы.count == 766)
    let векторСвидетель = векторы.first(where: \.историческийСвидетель)
    let свидетель = try #require(векторСвидетель)
    try #require(Array(свидетель.текст.utf8) == [225,128,153,225,128,185,225,128,152,225,128,172,225,128,183])
    try #require(свидетель.цель == 2)

    let пакет = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
    let ресурсы = пакет.deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("fuma/packages/правила-unicode")
    func прочитать(_ имя: String) throws -> Data {
        try Data(contentsOf: ресурсы.appendingPathComponent(имя))
    }
    func узел(_ байты: Data) throws -> УзелОпределения {
        var разбор = try РазборОпределения(байты)
        return try разбор.разобрать()
    }
    func текстовыйОтвет(_ наблюдение: НаблюдениеОператора) throws -> String {
        guard case .текст(let текст) = наблюдение.результат else { throw ОшибкаИсполнения("тест", "Нет ответа графа") }
        return текст
    }

    let исходник = try прочитать("счёт-графем-до-перехода.json")
    let исходнаяОболочка = try узел(исходник).объект(["схема", "семантика", "определение"])
    let прежняя = try ОпределениеОператора.разобрать(каноническиеДанные(#require(исходнаяОболочка["определение"])))
    let преобразование = try прочитать("обновить-графемную-семантику.json")
    let операторПерехода = try ОпределениеОператора.разобрать(преобразование)
    func перенести(_ источник: Data, цель: String) throws -> Data {
        let запрос = УзелОпределения.объект([
            "программа": try узел(источник), "цель": .строка(цель),
            "sha256Источника": .строка(String(sha256Digest(источник).dropFirst("sha256:".count))),
        ])
        return try Data(текстовыйОтвет(AutomationExecutor.выполнить(операторПерехода,
            вход: .текст(String(decoding: каноническиеДанные(запрос), as: UTF8.self)))).utf8)
    }

    let блочныйПереход = try перенести(исходник, цель: "fuma-unicode-17.0.0-блочный")
    let блочнаяОболочка = try узел(блочныйПереход).объект(["программа"])
    let блочныйИсточник = try каноническиеДанные(#require(блочнаяОболочка["программа"]))
    let потоковыйПереход = try перенести(блочныйИсточник, цель: "fuma-unicode-17.0.0-потоковый")
    let программы: [(ПеренесённаяГрафемнаяПрограмма, String)] = [
        (try .init(источник: исходник, результатПерехода: блочныйПереход, преобразование: преобразование), "графемы.json"),
        (try .init(источник: блочныйИсточник, результатПерехода: потоковыйПереход, преобразование: преобразование), "поток-графем.json"),
    ]
    let входы = try векторы.map { String(decoding: try каноническиеДанные($0.текст), as: UTF8.self) }
    let отпечатки = входы.map { sha256Digest(Data($0.utf8)) }
    let наблюденияПрежнейСемантики = try zip(входы, отпечатки).map { вход, отпечаток in
        let ответ = try текстовыйОтвет(AutomationExecutor.выполнить(прежняя, вход: .текст(вход)))
        return try НаблюдениеМиграцииГрафем(вход: отпечаток, ответ: #require(Int(ответ)))
    }
    try FileManager.default.createDirectory(at: выход, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    let файлВходов = выход.appendingPathComponent("входы.json")
    let файлНаблюдений = выход.appendingPathComponent("наблюдения-прежней-семантики.json")
    try каноническиеДанные(входы).write(to: файлВходов, options: .withoutOverwriting)
    let наблюдения = try каноническиеДанные(наблюденияПрежнейСемантики)
    try наблюдения.write(to: файлНаблюдений, options: .withoutOverwriting)

    let классификатор = try ОпределениеОператора.разобрать(прочитать("классифицировать-повтор-графем.json"))
    let компиляция = try КомпиляцияГрафаДляПроверки(пакет: пакет)
    for (программа, имяГрафа) in программы {
        let профиль = try программа.подготовитьГрафемы(.init(
            граф: прочитать(имяГрафа), таблицы: прочитать("таблицы.json"), поискUnicode: nil))
        let swift = try компиляция.выполнить(исходник: программа.исходникSwift(), запуск: """
            import Foundation
            import FUMStructuringOperatorMemory
            let аргументы = CommandLine.arguments
            let ресурсы = URL(fileURLWithPath: аргументы[1])
            let профиль = try ПрофильГрафемFUMA(ресурсы: .init(
                граф: Data(contentsOf: ресурсы.appendingPathComponent(аргументы[2])),
                таблицы: Data(contentsOf: ресурсы.appendingPathComponent("таблицы.json")), поискUnicode: nil),
                поток: аргументы[2] == "поток-графем.json")
            let входы = try JSONDecoder().decode([String].self, from: Data(contentsOf: URL(fileURLWithPath: аргументы[3])))
            struct Наблюдение: Encodable {
                let вход: String
                let ответ: Int
            }
            let ответы = try входы.map { вход in
                let результат = try выполнитьГраф(вход, графемы: профиль)
                guard let число = Int(результат) else { throw CocoaError(.coderInvalidValue) }
                return Наблюдение(вход: sha256Digest(Data(вход.utf8)), ответ: число)
            }
            FileHandle.standardOutput.write(try JSONEncoder().encode(ответы))
            """, аргументы: [ресурсы.path, имяГрафа, файлВходов.path])
        let ответыSwift = try JSONDecoder().decode([НаблюдениеМиграцииГрафем].self, from: Data(swift.utf8))
        try #require(ответыSwift.count == векторы.count)
        var решения: [String: Int] = [:]
        var пересчёты: [String] = []
        for (индекс, вектор) in векторы.enumerated() {
            let вход = входы[индекс]
            let отпечаток = отпечатки[индекс]
            let интерпретатор = try текстовыйОтвет(программа.выполнить(вход: .текст(вход), графемы: профиль))
            let запрос = try ВходКлассификацииГрафем(
                эталон: .init(вход: отпечаток, история: вектор.историческийСвидетель ? 3 : вектор.цель, цель: вектор.цель),
                история: наблюденияПрежнейСемантики[индекс],
                интерпретатор: .init(вход: отпечаток, ответ: #require(Int(интерпретатор))),
                swift: ответыSwift[индекс],
                правило: вектор.историческийСвидетель ? "согласованное-изменение" : "без-изменения")
            let ответ = try текстовыйОтвет(AutomationExecutor.выполнить(классификатор,
                вход: .текст(String(decoding: каноническиеДанные(запрос), as: UTF8.self))))
            struct Классификация: Decodable { let решение: String }
            let решение = try JSONDecoder().decode(Классификация.self, from: Data(ответ.utf8)).решение
            решения[решение, default: 0] += 1
            пересчёты.append(ответ)
            if вектор.историческийСвидетель {
                #expect(решение == "согласованное-изменение")
            } else {
                #expect(решение == "совпадение" || решение == "прежняя-ошибка",
                    "Строка UCD \(вектор.строка), \(имяГрафа): \(ответ)")
            }
        }
        try Data((пересчёты.joined(separator: "\n") + "\n").utf8)
            .write(to: выход.appendingPathComponent(имяГрафа + ".пересчёт.jsonl"), options: .withoutOverwriting)
        print("\(имяГрафа): \(решения.sorted { $0.key < $1.key })")
    }
    #expect(try Data(contentsOf: файлНаблюдений) == наблюдения)
}
