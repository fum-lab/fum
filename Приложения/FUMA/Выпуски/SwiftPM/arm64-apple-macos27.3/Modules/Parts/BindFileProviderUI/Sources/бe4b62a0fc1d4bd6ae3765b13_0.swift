// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import FileProviderUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe4b62a0fc1d4bd6ae3765b13_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FileProviderUI.FPUIActionIdentifier.rawAttachmentValueRepresentation(FPUIActionIdentifier)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FPUIActionIdentifier) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FPUIActionIdentifier) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("FileProviderUI.FPUIExtensionErrorCode.rawAttachmentValueRepresentation(FPUIExtensionErrorCode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FPUIExtensionErrorCode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FPUIExtensionErrorCode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
