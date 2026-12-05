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
        let начало, конец, версия: Int
        let вводДоКвитанцииМс: Double?
    }

    enum СледующийШаг {
        case нажать(Int, String)
        case прокрутить(Int)
        case завершить([Наблюдение])
    }

    private enum Отказ: Error {
        case неожиданныйКадр, неверныйТекст, неверныеСтроки, неверныйКурсор, нельзяСоздатьСобытие
    }

    private var наблюдения: [Наблюдение] = []
    private var началоВвода: UInt64?

    mutating func принять(_ кадр: КвитанцияПоказаMetal, события: Int, память: ПамятьТекстаFUMA,
                          расположение: РасположениеСтрокиFUMA, версия: Int, переносПоШирине: Bool) throws -> СледующийШаг {
        typealias Ожидание = (текст: String, начала: [Int], ввод: (Int, String)?)
        let сценарий: [Ожидание] = переносПоШирине ? [
            ("ppp", [0, 1], (kVK_DownArrow, "\u{f701}")),
            ("ppp", [0, 1], (kVK_UpArrow, "\u{f700}")),
            ("ppp", [0, 1], nil),
            ("ppp", [1, 2], nil),
            ("ppp", [0, 1], nil),
        ] : [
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
              сценарий.indices.contains(номер), события == (переносПоШирине ? min(номер, 2) : номер) * 2 else { throw Отказ.неожиданныйКадр }
        let ожидание = сценарий[номер]
        guard память.текст == ожидание.текст else { throw Отказ.неверныйТекст }
        let начала = расположение.строки?.map(\.начало) ?? [0]
        guard начала == ожидание.начала else { throw Отказ.неверныеСтроки }
        if переносПоШирине {
            let курсор = номер == 1 ? 1 : 0
            guard память.начало == курсор, память.конец == курсор else { throw Отказ.неверныйКурсор }
        }
        let время = DispatchTime.now().uptimeNanoseconds
        let задержка = началоВвода.map { Double(время - $0) / 1_000_000 }
        началоВвода = nil
        наблюдения.append(Наблюдение(кадр: кадр, события: события, текст: память.текст,
            видимыеНачала: начала, начало: память.начало, конец: память.конец, версия: версия,
            вводДоКвитанцииМс: задержка))
        if let (код, системныйТекст) = ожидание.ввод {
            началоВвода = DispatchTime.now().uptimeNanoseconds
            return .нажать(код, системныйТекст)
        }
        if переносПоШирине && номер == 2 { return .прокрутить(1) }
        if переносПоШирине && номер == 3 { return .прокрутить(-1) }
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
        let адаптер = ФизическаяКлавиатураMac()
        guard адаптер.перехватить(вниз, принять: принять),
              адаптер.перехватить(повтор, принять: принять),
              адаптер.перехватить(повтор, принять: принять),
              адаптер.перехватить(вверх, принять: принять),
              !адаптер.перехватить(повтор, принять: принять)
        else { throw Отказ.неожиданныйКадр }
    }
}
