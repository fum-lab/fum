// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLookUI
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б06ba98b6af1bdf0d60e23dd1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLookUI.QLPreviewReplyAttachment.contentType(QLPreviewReplyAttachment)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (QLPreviewReplyAttachment) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (QLPreviewReplyAttachment) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("QuickLookUI.QLPreviewReplyAttachment.init(data:Foundation.Data,contentType:UniformTypeIdentifiers.UTType)", "QLPreviewReplyAttachment", "{ QLPreviewReplyAttachment(data: $0, contentType: $1) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType) -> QLPreviewReplyAttachment", { QLPreviewReplyAttachment(data: $0, contentType: $1) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType) -> QLPreviewReplyAttachment, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
