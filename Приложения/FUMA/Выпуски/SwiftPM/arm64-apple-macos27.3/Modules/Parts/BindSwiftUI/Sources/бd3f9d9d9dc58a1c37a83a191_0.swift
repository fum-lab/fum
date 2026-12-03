// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd3f9d9d9dc58a1c37a83a191_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.FrameResizeDirection.Set.rawAttachmentValueRepresentation(FrameResizeDirection.Set)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizeDirection.Set) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizeDirection.Set) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SwiftUI.FrameResizeDirection.rawAttachmentValueRepresentation(FrameResizeDirection)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizeDirection) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizeDirection) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SwiftUI.FrameResizePosition.rawAttachmentValueRepresentation(FrameResizePosition)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizePosition) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FrameResizePosition) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SwiftUI.NSHostingSceneBridgingOptions.rawAttachmentValueRepresentation(NSHostingSceneBridgingOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSHostingSceneBridgingOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSHostingSceneBridgingOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SwiftUI.NSHostingSizingOptions.rawAttachmentValueRepresentation(NSHostingSizingOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSHostingSizingOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (NSHostingSizingOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
