// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import GameController

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б856917d72c3f930d670faea0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)", "GCKeyCode", "{ GCKeyCode(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> GCKeyCode", { GCKeyCode(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> GCKeyCode, зависимости: ["CoreFoundation"])
    }
}
#endif
