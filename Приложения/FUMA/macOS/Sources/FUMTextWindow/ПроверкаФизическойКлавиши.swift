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
    }

    enum СледующийШаг {
        case нажать(String)
        case завершить([Наблюдение])
    }

    private enum Отказ: Error {
        case неожиданныйКадр, неверныйТекст, нельзяСоздатьСобытие
    }

    private var наблюдения: [Наблюдение] = []

    mutating func принять(_ кадр: КвитанцияПоказаMetal, события: Int, текст: String) throws -> СледующийШаг {
        let номер = наблюдения.count
        guard кадр.номерКадра > (наблюдения.last?.кадр.номерКадра ?? 0),
              номер < 3, события == номер * 2 else { throw Отказ.неожиданныйКадр }
        guard текст == String(repeating: "p", count: номер) else { throw Отказ.неверныйТекст }
        наблюдения.append(Наблюдение(кадр: кадр, события: события, текст: текст))
        switch номер {
        case 0: return .нажать("r")
        case 1: return .нажать("к")
        default: return .завершить(наблюдения)
        }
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
