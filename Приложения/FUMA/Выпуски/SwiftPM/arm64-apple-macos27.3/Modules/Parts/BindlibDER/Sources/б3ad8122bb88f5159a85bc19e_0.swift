// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import libDER

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3ad8122bb88f5159a85bc19e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("libDER.DERItem.init()", "DERItem", "{ DERItem() } as @MainActor @Sendable () -> DERItem", { DERItem() } as @MainActor @Sendable () -> DERItem, главныйАктор: true)
        добавить("libDER.DERItem.length(DERItem)", "DERSize", "{ $0.length } as @MainActor @Sendable (DERItem) -> DERSize", { $0.length } as @MainActor @Sendable (DERItem) -> DERSize, главныйАктор: true)
        добавить("libDER.DER_DECODE_ENABLE() get", "Int32", "{ libDER.DER_DECODE_ENABLE } as @Sendable () -> Int32", { libDER.DER_DECODE_ENABLE } as @Sendable () -> Int32)
        добавить("libDER.DER_ENCODE_ENABLE() get", "Int32", "{ libDER.DER_ENCODE_ENABLE } as @Sendable () -> Int32", { libDER.DER_ENCODE_ENABLE } as @Sendable () -> Int32)
        добавить("libDER.DER_MULTIBYTE_TAGS() get", "Int32", "{ libDER.DER_MULTIBYTE_TAGS } as @Sendable () -> Int32", { libDER.DER_MULTIBYTE_TAGS } as @Sendable () -> Int32)
        добавить("libDER.DER_TAG_SIZE() get", "Int32", "{ libDER.DER_TAG_SIZE } as @Sendable () -> Int32", { libDER.DER_TAG_SIZE } as @Sendable () -> Int32)
    }
}
#endif
