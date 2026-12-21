import AppKit

/// AppKit хранит рамку в пунктах вместе с геометрией экрана.
@MainActor final class СостояниеОкна {
    private let настройки: UserDefaults
    private let рамка = "FUMA.editor.window.frame.v1"
    private let режим = "FUMA.editor.window.fullScreen.v1"
    var переход = false

    init(настройки: UserDefaults = .standard) {
        self.настройки = настройки
    }

    func восстановить(_ окно: NSWindow) -> Bool {
        if let запись = настройки.string(forKey: рамка) {
            окно.setFrame(from: запись)
            if let экран = окно.screen ?? NSScreen.main {
                окно.setFrame(окно.constrainFrameRect(окно.frame, to: экран), display: false)
            }
        } else {
            окно.center()
        }
        return настройки.object(forKey: режим) as? Bool ?? true
    }

    func сохранить(_ окно: NSWindow) {
        guard !переход, !окно.styleMask.contains(.fullScreen), !окно.isMiniaturized else { return }
        настройки.set(окно.frameDescriptor, forKey: рамка)
        настройки.set(false, forKey: режим)
    }

    func полныйЭкран(_ включён: Bool) {
        переход = false
        настройки.set(включён, forKey: режим)
    }
}
