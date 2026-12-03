// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import IntentsUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б498e5e05f1e8d015a33d6016_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INUIAddVoiceShortcutButton.shortcut(INUIAddVoiceShortcutButton)", "Intents.INShortcut?", "{ $0.shortcut } as @MainActor @Sendable (INUIAddVoiceShortcutButton) -> Intents.INShortcut?", { $0.shortcut } as @MainActor @Sendable (INUIAddVoiceShortcutButton) -> Intents.INShortcut?, зависимости: ["Intents"], главныйАктор: true)
        добавитьИзменение("IntentsUI.INUIAddVoiceShortcutButton.shortcut(INUIAddVoiceShortcutButton,Intents.INShortcut?) set", "Void", "{ $0.shortcut = $1 } as @MainActor @Sendable (inout INUIAddVoiceShortcutButton, Intents.INShortcut?) -> Void", { $0.shortcut = $1 } as @MainActor @Sendable (inout INUIAddVoiceShortcutButton, Intents.INShortcut?) -> Void, зависимости: ["Intents"], главныйАктор: true)
        добавить("IntentsUI.INUIAddVoiceShortcutViewController.init(shortcut:Intents.INShortcut)", "INUIAddVoiceShortcutViewController", "{ INUIAddVoiceShortcutViewController(shortcut: $0) } as @MainActor @Sendable (Intents.INShortcut) -> INUIAddVoiceShortcutViewController", { INUIAddVoiceShortcutViewController(shortcut: $0) } as @MainActor @Sendable (Intents.INShortcut) -> INUIAddVoiceShortcutViewController, зависимости: ["Intents"], главныйАктор: true)
        добавить("IntentsUI.INUIEditVoiceShortcutViewController.init(voiceShortcut:Intents.INVoiceShortcut)", "INUIEditVoiceShortcutViewController", "{ INUIEditVoiceShortcutViewController(voiceShortcut: $0) } as @MainActor @Sendable (Intents.INVoiceShortcut) -> INUIEditVoiceShortcutViewController", { INUIEditVoiceShortcutViewController(voiceShortcut: $0) } as @MainActor @Sendable (Intents.INVoiceShortcut) -> INUIEditVoiceShortcutViewController, зависимости: ["Intents"], главныйАктор: true)
    }
}
#endif
