import AppKit
import Carbon.HIToolbox
import FUMStructuringOperatorMemory
import IOKit.hidsystem

/// Преобразует локальные события окна в коды клавиатуры USB HID.
@MainActor
final class ФизическаяКлавиатураMac {
    private var монитор: Any?
    var подключена: Bool { монитор != nil }
    private var нажатые: Set<UInt16> = []
    private let доменИсточника = UUID()

    func подключить(фильтр: @escaping (NSEvent) -> Bool = { _ in true },
                    _ принять: @escaping (Int, СобытиеКлавишиFUMA.Фаза, Int, UInt64?, ОтметкаВремениFUMA?) -> Bool) {
        guard монитор == nil else { return }
        монитор = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { [weak self] событие in
            let перехвачено = MainActor.assumeIsolated {
                guard событие.window?.isKeyWindow == true, фильтр(событие) else { return false }
                let возраст = ProcessInfo.processInfo.systemUptime - событие.timestamp
                let ожидание = событие.timestamp > 0 && возраст >= 0
                    ? UInt64(exactly: (возраст * 1_000_000_000).rounded()) : nil
                guard let self else { return false }
                let времяИсточника = событие.timestamp > 0
                    ? Int64(exactly: (событие.timestamp * 1_000_000_000).rounded()).map {
                        ОтметкаВремениFUMA(значение: $0, единица: .наносекунда, часы: .монотонные,
                            домен: self.доменИсточника, источник: "NSEvent.timestamp")
                    } : nil
                return self.перехватить(событие) { код, фаза, модификаторы in
                    принять(код, фаза, модификаторы, ожидание, времяИсточника)
                }
            }
            return перехвачено ? nil : событие
        }
    }

    func перехватить(_ событие: NSEvent, принять: (Int, СобытиеКлавишиFUMA.Фаза, Int) -> Bool) -> Bool {
        guard let код = Self.коды[событие.keyCode] else { return false }
        if событие.type == .keyDown, событие.isARepeat {
            return нажатые.contains(событие.keyCode)
        }
        let принято = принять(код, Self.фаза(событие), Self.модификаторы(событие.modifierFlags))
        switch событие.type {
        case .keyDown:
            if принято { нажатые.insert(событие.keyCode) }
            else { нажатые.remove(событие.keyCode) }
            return принято
        case .keyUp:
            return нажатые.remove(событие.keyCode) != nil
        default:
            return false
        }
    }

    func отключить() {
        guard let монитор else { return }
        NSEvent.removeMonitor(монитор)
        self.монитор = nil
        нажатые.removeAll()
    }

    private static func фаза(_ событие: NSEvent) -> СобытиеКлавишиFUMA.Фаза {
        switch событие.type {
        case .keyDown: return .вниз
        case .flagsChanged:
            let флаги = событие.modifierFlags.rawValue
            return флаги & (битыСторон[событие.keyCode] ?? 0) != 0 ? .вниз : .вверх
        default: return .вверх
        }
    }

    private static func модификаторы(_ флаги: NSEvent.ModifierFlags) -> Int {
        let группы: [NSEvent.ModifierFlags] = [.shift, .control, .option, .command]
        return группы.enumerated().reduce(0) { маска, запись in
            флаги.contains(запись.element) ? маска | (1 << запись.offset) : маска
        }
    }

    private static let битыСторон = Dictionary(uniqueKeysWithValues: [
        (kVK_Control, NX_DEVICELCTLKEYMASK), (kVK_RightControl, NX_DEVICERCTLKEYMASK),
        (kVK_Shift, NX_DEVICELSHIFTKEYMASK), (kVK_RightShift, NX_DEVICERSHIFTKEYMASK),
        (kVK_Option, NX_DEVICELALTKEYMASK), (kVK_RightOption, NX_DEVICERALTKEYMASK),
        (kVK_Command, NX_DEVICELCMDKEYMASK), (kVK_RightCommand, NX_DEVICERCMDKEYMASK),
    ].map { (UInt16($0.0), UInt($0.1)) })

    static func кодHID(_ клавиша: UInt16) -> Int? { коды[клавиша] }

    private static let коды: [UInt16: Int] = {
        let буквы = [
            kVK_ANSI_A, kVK_ANSI_B, kVK_ANSI_C, kVK_ANSI_D, kVK_ANSI_E, kVK_ANSI_F,
            kVK_ANSI_G, kVK_ANSI_H, kVK_ANSI_I, kVK_ANSI_J, kVK_ANSI_K, kVK_ANSI_L,
            kVK_ANSI_M, kVK_ANSI_N, kVK_ANSI_O, kVK_ANSI_P, kVK_ANSI_Q, kVK_ANSI_R,
            kVK_ANSI_S, kVK_ANSI_T, kVK_ANSI_U, kVK_ANSI_V, kVK_ANSI_W, kVK_ANSI_X,
            kVK_ANSI_Y, kVK_ANSI_Z,
        ]
        let цифры = [
            kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
            kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9, kVK_ANSI_0,
        ]
        let прочие = [
            (kVK_Return, 40), (kVK_ANSI_KeypadEnter, 40), (kVK_Escape, 41), (kVK_Delete, 42), (kVK_Tab, 43), (kVK_Space, 44),
            (kVK_ANSI_Minus, 45), (kVK_ANSI_Equal, 46), (kVK_ANSI_LeftBracket, 47),
            (kVK_ANSI_RightBracket, 48), (kVK_ANSI_Backslash, 49), (kVK_ANSI_Semicolon, 51),
            (kVK_ANSI_Quote, 52), (kVK_ANSI_Grave, 53), (kVK_ANSI_Comma, 54),
            (kVK_ANSI_Period, 55), (kVK_ANSI_Slash, 56),
            (kVK_RightArrow, 79), (kVK_LeftArrow, 80),
            (kVK_DownArrow, 81), (kVK_UpArrow, 82),
            (kVK_Control, 224), (kVK_Shift, 225), (kVK_Option, 226), (kVK_Command, 227),
            (kVK_RightControl, 228), (kVK_RightShift, 229), (kVK_RightOption, 230), (kVK_RightCommand, 231),
        ]
        return Dictionary(uniqueKeysWithValues:
            (Array(zip(буквы, 4...29)) + Array(zip(цифры, 30...39)) + прочие).map { (UInt16($0.0), $0.1) })
    }()
}
