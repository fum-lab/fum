// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AdSupport
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfd1608d8badcff260997c7b6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AdSupport.ASIdentifierManager.advertisingIdentifier(ASIdentifierManager)", "Foundation.UUID", "{ $0.advertisingIdentifier } as @MainActor @Sendable (ASIdentifierManager) -> Foundation.UUID", { $0.advertisingIdentifier } as @MainActor @Sendable (ASIdentifierManager) -> Foundation.UUID, главныйАктор: true)
        добавить("AdSupport.ASIdentifierManager.shared()", "ASIdentifierManager", "{ ASIdentifierManager.shared() } as @MainActor @Sendable () -> ASIdentifierManager", { ASIdentifierManager.shared() } as @MainActor @Sendable () -> ASIdentifierManager, главныйАктор: true)
    }
}
#endif
