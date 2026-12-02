// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AdSupport
import Foundation

extension КаталогAPI {
    mutating func бfd1608d8badcff260997c7b6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AdSupport.ASIdentifierManager.advertisingIdentifier(ASIdentifierManager)", "Foundation.UUID", "{ $0.advertisingIdentifier } as @MainActor @Sendable (ASIdentifierManager) -> Foundation.UUID", { $0.advertisingIdentifier } as @MainActor @Sendable (ASIdentifierManager) -> Foundation.UUID, главныйАктор: true)
        добавить("AdSupport.ASIdentifierManager.shared()", "ASIdentifierManager", "{ ASIdentifierManager.shared() } as @MainActor @Sendable () -> ASIdentifierManager", { ASIdentifierManager.shared() } as @MainActor @Sendable () -> ASIdentifierManager, главныйАктор: true)
    }
}
