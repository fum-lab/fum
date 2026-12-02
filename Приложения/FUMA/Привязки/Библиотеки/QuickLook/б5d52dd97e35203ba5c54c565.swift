// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLook
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б5d52dd97e35203ba5c54c565() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.QLPreviewReplyAttachment.contentType(QLPreviewReplyAttachment)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (QLPreviewReplyAttachment) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (QLPreviewReplyAttachment) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("QuickLook.QLPreviewReplyAttachment.init(data:Foundation.Data,contentType:UniformTypeIdentifiers.UTType)", "QLPreviewReplyAttachment", "{ QLPreviewReplyAttachment(data: $0, contentType: $1) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType) -> QLPreviewReplyAttachment", { QLPreviewReplyAttachment(data: $0, contentType: $1) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType) -> QLPreviewReplyAttachment, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
