// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0c0e35f331216c7016f0d5d9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.CoreSpotlightAPIVersion() get", "Int32", "{ CoreSpotlight.CoreSpotlightAPIVersion } as @Sendable () -> Int32", { CoreSpotlight.CoreSpotlightAPIVersion } as @Sendable () -> Int32)
    }
}
#endif
