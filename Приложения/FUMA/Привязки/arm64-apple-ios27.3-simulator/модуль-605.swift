// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreTransferable
import Foundation
import SharedWithYou
import SharedWithYouCore
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль605() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWCollaborationMetadata.exportedContentTypes(SharedWithYouCore.SWCollaborationMetadata,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "SharedWithYouCore", "UniformTypeIdentifiers"])
        добавить("SharedWithYou.SWCollaborationMetadata.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ SharedWithYouCore.SWCollaborationMetadata.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { SharedWithYouCore.SWCollaborationMetadata.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "SharedWithYouCore", "UniformTypeIdentifiers"])
    }
}
