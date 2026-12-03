#if FUMA_MACOS
import AppKit

@MainActor final class ДействиеAppKit: NSObject {
    weak var элемент: NSControl?
    private weak var окно: NSWindow?
    private let уведомить: @MainActor (ДействиеAppKit, Double) -> Void
    var программа: ПрограммаСобытияFUMA { didSet { последнееПоложение = nil } }
    private var последнееПоложение: Double?
    var ожидает: Double?
    var исполнено = 0
    var значение: Double?
    var ошибка: String?

    init(элемент: NSControl, окно: NSWindow, программа: ПрограммаСобытияFUMA,
         уведомить: @escaping @MainActor (ДействиеAppKit, Double) -> Void) {
        self.элемент = элемент
        self.окно = окно
        self.программа = программа
        self.уведомить = уведомить
    }

    var подключено: Bool {
        guard let элемент, let окно else { return false }
        return элемент.window === окно && элемент.target === self && элемент.action == #selector(принять(_:))
    }

    func подключить() {
        элемент?.target = self
        элемент?.action = #selector(принять(_:))
    }

    func отключить() {
        if let элемент, элемент.target === self && элемент.action == #selector(принять(_:)) {
            элемент.action = nil
            элемент.target = nil
        }
        ожидает = nil
    }

    @objc private func принять(_ отправитель: NSControl) {
        guard подключено, отправитель === элемент else { return }
        let значение = отправитель.doubleValue
        guard значение.isFinite else { return }
        if отправитель is NSSlider && отправитель.isContinuous {
            guard последнееПоложение != значение else { return }
            последнееПоложение = значение
        }
        уведомить(self, значение)
    }

    struct Состояние: Encodable {
        let подключено: Bool
        let исполнено: Int
        let значение: Double?
        let ошибка: String?
    }

    var состояние: Состояние {
        Состояние(подключено: подключено, исполнено: исполнено, значение: значение, ошибка: ошибка)
    }
}
#endif
