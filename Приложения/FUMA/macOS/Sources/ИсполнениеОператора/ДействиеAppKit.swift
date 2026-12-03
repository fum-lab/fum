#if FUMA_MACOS
import AppKit

@MainActor final class ДействиеAppKit: NSObject {
    weak var представление: NSView?
    let источник: СеансFUMA.ИсточникДействия
    private weak var окно: NSWindow?
    private var монитор: Any?
    private let уведомить: @MainActor (ДействиеAppKit, ВходСцены) -> Void
    var программа: ПрограммаСобытияFUMA { didSet { последнееПоложение = nil } }
    private var последнееПоложение: Double?
    var ожидает: ВходСцены?
    var исполнено = 0
    var значение: ВходСцены?
    var ошибка: String?
    var событие: String?
    var редакция: String?
    var кадры = ВерсииКадраСцены()

    init(вид: NSView, окно: NSWindow, источник: СеансFUMA.ИсточникДействия, программа: ПрограммаСобытияFUMA,
         уведомить: @escaping @MainActor (ДействиеAppKit, ВходСцены) -> Void) {
        self.представление = вид
        self.окно = окно
        self.источник = источник
        self.программа = программа
        self.уведомить = уведомить
    }

    var подключено: Bool {
        guard let представление, let окно, представление.window === окно else { return false }
        switch источник {
        case .control:
            guard let элемент = представление as? NSControl else { return false }
            return элемент.target === self && элемент.action == #selector(принять(_:))
        case .pointer:
            return монитор != nil
        }
    }

    func подключить() -> Bool {
        switch источник {
        case .control:
            guard let элемент = представление as? NSControl else { return false }
            элемент.target = self
            элемент.action = #selector(принять(_:))
        case .pointer:
            монитор = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] событие in
                // AppKit вызывает локальный монитор на главном потоке.
                MainActor.assumeIsolated { self?.принятьЩелчок(событие) }
                return событие
            }
        }
        return подключено
    }

    func отключить() {
        if let элемент = представление as? NSControl, элемент.target === self && элемент.action == #selector(принять(_:)) {
            элемент.action = nil
            элемент.target = nil
        }
        if let монитор {
            NSEvent.removeMonitor(монитор)
            self.монитор = nil
        }
        ожидает = nil
    }

    @objc private func принять(_ отправитель: NSControl) {
        guard подключено, отправитель === представление else { return }
        let значение = отправитель.doubleValue
        guard значение.isFinite else { return }
        if отправитель is NSSlider && отправитель.isContinuous {
            guard последнееПоложение != значение else { return }
            последнееПоложение = значение
        }
        уведомить(self, .число(значение))
    }

    private func принятьЩелчок(_ событие: NSEvent) {
        guard подключено, let представление, let точка = УказательСцены(событие, в: представление) else { return }
        уведомить(self, .указатель(точка))
    }

    struct Состояние: Encodable {
        let подключено: Bool
        let исполнено: Int
        let значение: Double?
        let указатель: УказательСцены?
        let ошибка: String?
        let событие: String?
        let редакция: String?
    }

    var состояние: Состояние {
        Состояние(подключено: подключено, исполнено: исполнено, значение: значение?.число,
                   указатель: значение?.указатель, ошибка: ошибка, событие: событие, редакция: редакция)
    }
}
#endif
