// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6fb34a91cb04acfdf979eb4a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreBluetooth.CBManager.authorization(CBManager)", "CBManagerAuthorization", "{ $0.authorization } as @MainActor @Sendable (CBManager) -> CBManagerAuthorization", { $0.authorization } as @MainActor @Sendable (CBManager) -> CBManagerAuthorization, главныйАктор: true)
    }
}
#endif
