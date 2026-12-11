import Foundation
import КонтейнерНаблюдений

/// Консольный потребитель адресов наблюдений из отдельного сегмента OBS1.
@main
struct ПроверкаВнимания {
    private struct Настройка: Decodable {
        let наблюдение: БудильникВнимания.Наблюдение
        let задержкаМС: Int64
        let периодМС: Int64
    }

    private struct Значение: Codable {
        let тип: String
        let число: Int64?
        let текст: String?
    }

    private struct Результат: Encodable {
        let адрес: String
        let тип: String
        var значение: Значение? = nil
        var части: [Результат]? = nil
    }

    private enum Ошибка: Error {
        case аргументы, время, тип(String)
    }

    @MainActor static func main() async {
        do {
            try await выполнить()
        } catch {
            FileHandle.standardError.write(Data("Будильник FUMA: \(error)\n".utf8))
            exit(2)
        }
    }

    @MainActor private static func выполнить() async throws {
        let аргументы = Array(CommandLine.arguments.dropFirst())
        switch аргументы.first {
        case "начать":
            guard аргументы.count == 4 else { throw Ошибка.аргументы }
            let настройка = try JSONDecoder().decode(Настройка.self, from: FileHandle.standardInput.readDataToEndOfFile())
            let срок = БудильникВнимания.сейчас() + (try наносекунды(настройка.задержкаМС))
            let каталог = URL(filePath: аргументы[1])
            _ = try БудильникВнимания(каталог: каталог,
                определение: Data(contentsOf: URL(filePath: аргументы[3])),
                цель: настройка.наблюдение, срок: срок, период: наносекунды(настройка.периодМС))
            try await ждатьИПроверить(каталог, источник: аргументы[2])
        case "ждать":
            guard аргументы.count == 3 else { throw Ошибка.аргументы }
            try await ждатьИПроверить(URL(filePath: аргументы[1]), источник: аргументы[2])
        case "повтор":
            guard аргументы.count == 3 else { throw Ошибка.аргументы }
            let источник = try открыть(аргументы[2])
            let цели = try БудильникВнимания.повторить(каталог: URL(filePath: аргументы[1]))
            try вывести(цели.map { try проверить($0, в: источник) })
        case "пауза": try управлять(.пауза, аргументы)
        case "возобновить": try управлять(.продолжить, аргументы)
        case "отменить": try управлять(.отменить, аргументы)
        default: throw Ошибка.аргументы
        }
    }

    @MainActor private static func ждатьИПроверить(_ каталог: URL, источник: String) async throws {
        // Между чтением срока и пробуждением другой процесс может записать отмену либо паузу.
        func проверитьСрок() throws -> (срок: Int64?, выбор: БудильникВнимания.Наблюдение?) {
            try Task.checkCancellation()
            let будильник = try БудильникВнимания(восстановить: каталог)
            guard let срок = будильник.следующийСрок else { return (nil, nil) }
            let время = БудильникВнимания.сейчас()
            guard время >= срок else { return (срок, nil) }
            return (nil, try будильник.принять(.время, в: время))
        }

        var шаг = try проверитьСрок()
        while let срок = шаг.срок {
            let остаток = срок - БудильникВнимания.сейчас()
            if остаток > 0 { try await Task.sleep(nanoseconds: UInt64(остаток)) }
            шаг = try проверитьСрок()
        }
        try вывести(шаг.выбор.map { try проверить($0, в: открыть(источник)) })
    }

    @MainActor private static func управлять(_ действие: БудильникВнимания.Действие, _ аргументы: [String]) throws {
        guard аргументы.count == 2 else { throw Ошибка.аргументы }
        let будильник = try БудильникВнимания(восстановить: URL(filePath: аргументы[1]))
        try будильник.принять(действие, в: БудильникВнимания.сейчас())
    }

    private static func наносекунды(_ миллисекунды: Int64) throws -> Int64 {
        guard (0...Int64.max / 8 / 1_000_000).contains(миллисекунды) else { throw Ошибка.время }
        return миллисекунды * 1_000_000
    }

    private static func открыть(_ путь: String) throws -> Сегмент {
        try Сегмент(кореньДанных: URL(filePath: путь), запись: false, создать: false)
    }

    private static func проверить(_ цель: БудильникВнимания.Наблюдение, в источник: Сегмент) throws -> Результат {
        if цель.тип == "составное", !цель.части.isEmpty {
            return .init(адрес: цель.адрес, тип: цель.тип,
                         части: try цель.части.map { try проверить($0, в: источник) })
        }

        guard цель.части.isEmpty else { throw Ошибка.тип(цель.адрес) }
        let значение = try JSONDecoder().decode(Значение.self, from: источник.извлечь(цель.адрес))
        guard значение.тип == цель.тип,
              (цель.тип == "число" && значение.число != nil && значение.текст == nil)
              || (цель.тип == "текст" && значение.текст != nil && значение.число == nil)
        else { throw Ошибка.тип(цель.адрес) }
        return .init(адрес: цель.адрес, тип: цель.тип, значение: значение)
    }

    private static func вывести(_ значение: some Encodable) throws {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(значение))
        try FileHandle.standardOutput.write(contentsOf: Data([10]))
    }
}
