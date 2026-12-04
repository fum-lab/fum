// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import os

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б22078682b7f769965ea5cac0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("os.OSLogPrivacy.private(mask:OSLogPrivacy.Mask)", "OSLogPrivacy", "{ OSLogPrivacy.`private`(mask: $0) } as @MainActor @Sendable (OSLogPrivacy.Mask) -> OSLogPrivacy", { OSLogPrivacy.`private`(mask: $0) } as @MainActor @Sendable (OSLogPrivacy.Mask) -> OSLogPrivacy, главныйАктор: true)
    }
}
#endif
