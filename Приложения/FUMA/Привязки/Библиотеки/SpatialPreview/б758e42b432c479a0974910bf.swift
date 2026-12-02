// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpatialPreview
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б758e42b432c479a0974910bf() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpatialPreview.DocumentPreviewSession.contentType(DocumentPreviewSession)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (DocumentPreviewSession) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (DocumentPreviewSession) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("SpatialPreview.DocumentPreviewSession.init(name:String,contentType:UniformTypeIdentifiers.UTType)", "DocumentPreviewSession", "{ DocumentPreviewSession(name: $0, contentType: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType) -> DocumentPreviewSession", { DocumentPreviewSession(name: $0, contentType: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType) -> DocumentPreviewSession, зависимости: ["UniformTypeIdentifiers"])
    }
}
