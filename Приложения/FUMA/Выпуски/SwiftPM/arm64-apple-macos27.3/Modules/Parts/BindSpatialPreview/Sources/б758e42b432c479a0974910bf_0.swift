// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpatialPreview
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б758e42b432c479a0974910bf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpatialPreview.DocumentPreviewSession.contentType(DocumentPreviewSession)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (DocumentPreviewSession) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (DocumentPreviewSession) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("SpatialPreview.DocumentPreviewSession.init(name:String,contentType:UniformTypeIdentifiers.UTType)", "DocumentPreviewSession", "{ DocumentPreviewSession(name: $0, contentType: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType) -> DocumentPreviewSession", { DocumentPreviewSession(name: $0, contentType: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType) -> DocumentPreviewSession, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
