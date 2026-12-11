import Foundation
import КонтейнерНаблюдений
import FUMStructuringOperatorMemory

@MainActor
final class БудильникВнимания {
    struct Наблюдение: Codable, Equatable, Sendable {
        let тип: String
        let адрес: String
        var части: [Наблюдение] = []
    }

    enum Действие: Int, Codable, Sendable {
        case время, пауза, продолжить, отменить
    }

    enum Ошибка: Error {
        case вход, переход, повтор
    }

    private struct План: Codable {
        let граф: Data
        let наблюдение: Наблюдение
        let срок, период: Int64
    }

    private struct Событие: Codable {
        let действие: Действие
        let время: Int64
        let решение: [Int64]
    }

    private struct Вход: Encodable {
        let действие: Int
        let время, состояние, точка, период: Int64
    }

    private let план: План
    private let граф: ОпределениеОператора
    private let сегмент: Сегмент
    private var состояние: Int64 = 1
    private var точка: Int64
    private var последнее: Int64 = 0
    private var номер = 1
    private var сон: Task<Void, any Error>?

    static func сейчас() -> Int64 {
        Int64(clamping: DispatchTime.now().uptimeNanoseconds)
    }

    init(каталог: URL, определение: Data, цель: Наблюдение, срок: Int64, период: Int64 = 0) throws {
        guard (0...Int64.max / 4).contains(срок), (0...Int64.max / 4).contains(период),
              !цель.тип.isEmpty, !цель.адрес.isEmpty
        else { throw Ошибка.вход }
        план = План(граф: определение, наблюдение: цель, срок: срок, период: период)
        точка = срок
        граф = try ОпределениеОператора.разобрать(определение)
        сегмент = try Сегмент(кореньДанных: каталог, запись: true)
        guard try сегмент.границаПодтверждённогоПрефикса().записей == 0 else { throw Ошибка.вход }
        _ = try сегмент.добавить(.init(идентификатор: "план", тип: "будильник-внимания"),
                                данные: JSONEncoder().encode(план))
    }

    func ждать() async throws -> Наблюдение? {
        guard состояние == 1, сон == nil else { return nil }
        let снимок = номер
        defer { сон = nil }
        while состояние == 1, номер == снимок {
            let время = Self.сейчас()
            let остаток = точка - время
            if остаток <= 0 {
                try Task.checkCancellation()
                return try принять(.время, в: время)
            }
            let ожидание = Task { try await Task.sleep(nanoseconds: UInt64(остаток)) }
            сон = ожидание
            do {
                try await withTaskCancellationHandler {
                    try await ожидание.value
                } onCancel: {
                    ожидание.cancel()
                }
            } catch is CancellationError {
                try Task.checkCancellation()
                return nil
            }
        }
        return nil
    }

    @discardableResult
    func принять(_ действие: Действие, в время: Int64) throws -> Наблюдение? {
        guard время >= последнее else { throw Ошибка.вход }
        let решение = try Self.решить(граф, состояние: состояние, точка: точка,
            период: план.период, действие: действие, время: время)
        let запись = Событие(действие: действие, время: время, решение: решение)
        _ = try сегмент.добавить(.init(идентификатор: "событие-\(номер)", тип: "время-будильника"),
                                 данные: JSONEncoder().encode(запись))
        номер += 1
        последнее = время
        состояние = решение[0]
        точка = решение[1]
        сон?.cancel()
        return решение[2] == 1 ? план.наблюдение : nil
    }

    static func повторить(каталог: URL) throws -> [Наблюдение] {
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let декодер = JSONDecoder()
        let план = try декодер.decode(План.self, from: сегмент.извлечь("план"))
        let граф = try ОпределениеОператора.разобрать(план.граф)
        let всего = try сегмент.границаПодтверждённогоПрефикса().записей
        var состояние: Int64 = 1
        var точка = план.срок
        var последнее: Int64 = 0
        var результаты: [Наблюдение] = []
        for номер in 1..<всего {
            let запись = try декодер.decode(Событие.self, from: сегмент.извлечь("событие-\(номер)"))
            guard запись.время >= последнее else { throw Ошибка.повтор }
            let решение = try решить(граф, состояние: состояние, точка: точка,
                период: план.период, действие: запись.действие, время: запись.время)
            guard решение == запись.решение else { throw Ошибка.повтор }
            состояние = решение[0]
            точка = решение[1]
            последнее = запись.время
            if решение[2] == 1 { результаты.append(план.наблюдение) }
        }
        return результаты
    }

    private static func решить(_ граф: ОпределениеОператора, состояние: Int64, точка: Int64,
                               период: Int64, действие: Действие, время: Int64) throws -> [Int64] {
        let вход = Вход(действие: действие.rawValue, время: время, состояние: состояние, точка: точка, период: период)
        let данные = try JSONEncoder().encode(вход)
        let выполнение = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case .текст(let ответ) = выполнение.результат else { throw Ошибка.переход }
        let решение = try JSONDecoder().decode([Int64].self, from: Data(ответ.utf8))
        guard решение.count == 3, (0...2).contains(решение[0]), решение[1] >= 0, (0...1).contains(решение[2])
        else { throw Ошибка.переход }
        return решение
    }
}
