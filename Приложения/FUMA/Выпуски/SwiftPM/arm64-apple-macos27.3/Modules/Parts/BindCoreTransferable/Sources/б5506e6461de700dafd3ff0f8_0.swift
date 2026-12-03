// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreTransferable
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5506e6461de700dafd3ff0f8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreTransferable.TransferRepresentationVisibility.group()", "TransferRepresentationVisibility", "{ TransferRepresentationVisibility.group } as @Sendable () -> TransferRepresentationVisibility", { TransferRepresentationVisibility.group } as @Sendable () -> TransferRepresentationVisibility)
    }
}
#endif
