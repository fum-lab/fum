import Darwin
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
        case вход, переход, повтор, доменЧасов
    }

    private struct План: Codable {
        let граф: Data
        let наблюдение: Наблюдение
        let срок, период: Int64
        let загрузка: UUID?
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

    private struct Состояние {
        var режим: Int64 = 1
        var точка: Int64
        var последнее: Int64 = 0
        var номер = 1

        mutating func применить(_ решение: [Int64], в время: Int64) {
            режим = решение[0]
            точка = решение[1]
            последнее = время
            номер += 1
        }
    }

    private let план: План
    private let граф: ОпределениеОператора
    private let сегмент: Сегмент
    private var состояние: Состояние
    private var сон: Task<Void, any Error>?

    static func сейчас() -> Int64 {
        Int64(clamping: DispatchTime.now().uptimeNanoseconds)
    }

    var следующийСрок: Int64? {
        состояние.режим == 1 ? состояние.точка : nil
    }

    init(каталог: URL, определение: Data, цель: Наблюдение, срок: Int64, период: Int64 = 0) throws {
        guard (0...Int64.max / 4).contains(срок), (0...Int64.max / 4).contains(период),
              !цель.тип.isEmpty, !цель.адрес.isEmpty
        else { throw Ошибка.вход }
        план = План(граф: определение, наблюдение: цель, срок: срок, период: период,
                    загрузка: try Self.текущаяЗагрузка())
        состояние = Состояние(точка: срок)
        граф = try ОпределениеОператора.разобрать(определение)
        сегмент = try Сегмент(кореньДанных: каталог, запись: true)
        guard try сегмент.границаПодтверждённогоПрефикса().записей == 0 else { throw Ошибка.вход }
        _ = try сегмент.добавить(.init(идентификатор: "план", тип: "будильник-внимания"),
                                данные: JSONEncoder().encode(план))
    }

    init(восстановить каталог: URL) throws {
        сегмент = try Сегмент(кореньДанных: каталог, запись: true, создать: false)
        план = try Self.прочитатьПлан(сегмент)
        guard let загрузка = план.загрузка, try загрузка == Self.текущаяЗагрузка()
        else { throw Ошибка.доменЧасов }
        граф = try ОпределениеОператора.разобрать(план.граф)
        состояние = try Self.повторитьСобытия(сегмент, план: план, граф: граф) {}
    }

    private static func текущаяЗагрузка() throws -> UUID {
        var буфер = [UInt8](repeating: 0, count: 37)
        var размер = буфер.count
        let исход = буфер.withUnsafeMutableBytes {
            sysctlbyname("kern.bootsessionuuid", $0.baseAddress, &размер, nil, 0)
        }
        guard исход == 0, let конец = буфер.firstIndex(of: 0),
              let загрузка = UUID(uuidString: String(decoding: буфер[..<конец], as: UTF8.self))
        else { throw Ошибка.доменЧасов }
        return загрузка
    }

    func ждать() async throws -> Наблюдение? {
        guard состояние.режим == 1, сон == nil else { return nil }
        let снимок = состояние.номер
        defer { сон = nil }
        while состояние.режим == 1, состояние.номер == снимок {
            let время = Self.сейчас()
            let остаток = состояние.точка - время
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
        guard время >= состояние.последнее else { throw Ошибка.вход }
        let решение = try Self.решить(граф, состояние: состояние.режим, точка: состояние.точка,
            период: план.период, действие: действие, время: время)
        let запись = Событие(действие: действие, время: время, решение: решение)
        _ = try сегмент.добавить(.init(идентификатор: "событие-\(состояние.номер)", тип: "время-будильника"),
                                 данные: JSONEncoder().encode(запись))
        состояние.применить(решение, в: время)
        сон?.cancel()
        return решение[2] == 1 ? план.наблюдение : nil
    }

    static func повторить(каталог: URL) throws -> [Наблюдение] {
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let план = try прочитатьПлан(сегмент)
        let граф = try ОпределениеОператора.разобрать(план.граф)
        var результаты: [Наблюдение] = []
        _ = try повторитьСобытия(сегмент, план: план, граф: граф) { результаты.append(план.наблюдение) }
        return результаты
    }

    private static func прочитатьПлан(_ сегмент: Сегмент) throws -> План {
        try JSONDecoder().decode(План.self, from: сегмент.извлечь("план"))
    }

    private static func повторитьСобытия(_ сегмент: Сегмент, план: План, граф: ОпределениеОператора,
                                         отметить: () -> Void) throws -> Состояние {
        let всего = try сегмент.границаПодтверждённогоПрефикса().записей
        let декодер = JSONDecoder()
        var состояние = Состояние(точка: план.срок)
        for номер in 1..<всего {
            let запись = try декодер.decode(Событие.self, from: сегмент.извлечь("событие-\(номер)"))
            guard запись.время >= состояние.последнее else { throw Ошибка.повтор }
            let решение = try решить(граф, состояние: состояние.режим, точка: состояние.точка,
                период: план.период, действие: запись.действие, время: запись.время)
            guard решение == запись.решение else { throw Ошибка.повтор }
            состояние.применить(решение, в: запись.время)
            if решение[2] == 1 { отметить() }
        }
        return состояние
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
