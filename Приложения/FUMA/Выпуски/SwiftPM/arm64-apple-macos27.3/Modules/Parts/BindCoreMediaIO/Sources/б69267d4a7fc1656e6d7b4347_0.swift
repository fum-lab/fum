// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMediaIO
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б69267d4a7fc1656e6d7b4347_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMediaIO.CMIOExtensionProperty.rawAttachmentValueRepresentation(CMIOExtensionProperty)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionProperty) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionProperty) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CoreMediaIO.CMIOExtensionStream.ClockType.rawAttachmentValueRepresentation(CMIOExtensionStream.ClockType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.ClockType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.ClockType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CoreMediaIO.CMIOExtensionStream.Direction.rawAttachmentValueRepresentation(CMIOExtensionStream.Direction)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.Direction) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.Direction) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawAttachmentValueRepresentation(CMIOExtensionStream.DiscontinuityFlags)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
