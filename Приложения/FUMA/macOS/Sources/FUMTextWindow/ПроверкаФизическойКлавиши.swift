import AppKit
import Carbon.HIToolbox
import FUMStructuringOperatorMemory

/// Проверяет путь от кода AppKit до реально предъявленного кадра.
@MainActor
struct ПроверкаФизическойКлавиши {
    struct Наблюдение: Encodable {
        let кадр: КвитанцияПоказаMetal
        let события: Int
        let текст: String
        let видимыеНачала: [Int]
    }

    enum СледующийШаг {
        case нажать(Int, String)
        case завершить([Наблюдение])
    }

    private enum Отказ: Error {
        case неожиданныйКадр, неверныйТекст, неверныеСтроки, нельзяСоздатьСобытие
    }

    private var наблюдения: [Наблюдение] = []

    mutating func принять(_ кадр: КвитанцияПоказаMetal, события: Int, текст: String,
                          расположение: РасположениеСтрокиFUMA) throws -> СледующийШаг {
        let сценарий: [(текст: String, начала: [Int], ввод: (Int, String)?)] = [
            ("", [0], (kVK_ANSI_R, "r")),
            ("p", [0], (kVK_ANSI_R, "к")),
            ("pp", [0], (kVK_Return, "\r")),
            ("pp\n", [0, 3], (kVK_Return, "\r")),
            ("pp\n\n", [3, 4], (kVK_Return, "\r")),
            ("pp\n\n\n", [4, 5], (kVK_ANSI_R, "r")),
            ("pp\n\n\np", [4, 5], (kVK_UpArrow, "\u{f700}")),
            ("pp\n\n\np", [3, 4], (kVK_DownArrow, "\u{f701}")),
            ("pp\n\n\np", [4, 5], nil),
        ]
        let номер = наблюдения.count
        guard кадр.номерКадра > (наблюдения.last?.кадр.номерКадра ?? 0),
              сценарий.indices.contains(номер), события == номер * 2 else { throw Отказ.неожиданныйКадр }
        let ожидание = сценарий[номер]
        guard текст == ожидание.текст else { throw Отказ.неверныйТекст }
        let начала = расположение.строки?.map(\.начало) ?? [0]
        guard начала == ожидание.начала else { throw Отказ.неверныеСтроки }
        наблюдения.append(Наблюдение(кадр: кадр, события: события, текст: текст, видимыеНачала: начала))
        if let (код, системныйТекст) = ожидание.ввод { return .нажать(код, системныйТекст) }
        return .завершить(наблюдения)
    }

    static func отправить(_ текстСистемы: String, клавиша: Int = kVK_ANSI_R,
                          принять: (Int, СобытиеКлавишиFUMA.Фаза, Int) -> Bool) throws {
        func событие(_ фаза: NSEvent.EventType, автоповтор: Bool = false) -> NSEvent? {
            NSEvent.keyEvent(with: фаза, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0,
                context: nil, characters: текстСистемы, charactersIgnoringModifiers: текстСистемы,
                isARepeat: автоповтор, keyCode: UInt16(клавиша))
        }
        guard let вниз = событие(.keyDown), let повтор = событие(.keyDown, автоповтор: true),
              let вверх = событие(.keyUp) else { throw Отказ.нельзяСоздатьСобытие }
        _ = ФизическаяКлавиатураMac.передать(вниз, принять: принять)
        for _ in 0..<2 { _ = ФизическаяКлавиатураMac.передать(повтор, принять: принять) }
        _ = ФизическаяКлавиатураMac.передать(вверх, принять: принять)
    }
}
