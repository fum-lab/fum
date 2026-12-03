// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import IntentsUI

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыIntentsUI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("IntentsUI.INUIAddVoiceShortcutButtonStyle.rawValue(INUIAddVoiceShortcutButtonStyle)", "UInt", "{ $0.rawValue } as @Sendable (INUIAddVoiceShortcutButtonStyle) -> UInt", { $0.rawValue } as @Sendable (INUIAddVoiceShortcutButtonStyle) -> UInt)
    }
}
#endif
