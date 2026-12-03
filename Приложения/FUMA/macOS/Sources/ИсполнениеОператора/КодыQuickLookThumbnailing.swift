// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLookThumbnailing

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыQuickLookThumbnailing() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("QuickLookThumbnailing.QLThumbnailError.Code.rawValue(QLThumbnailError.Code)", "Int", "{ $0.rawValue } as @Sendable (QLThumbnailError.Code) -> Int", { $0.rawValue } as @Sendable (QLThumbnailError.Code) -> Int)
        добавить("QuickLookThumbnailing.QLThumbnailGenerator.Request.RepresentationTypes.rawValue(QLThumbnailGenerator.Request.RepresentationTypes)", "UInt", "{ $0.rawValue } as @Sendable (QLThumbnailGenerator.Request.RepresentationTypes) -> UInt", { $0.rawValue } as @Sendable (QLThumbnailGenerator.Request.RepresentationTypes) -> UInt)
        добавить("QuickLookThumbnailing.QLThumbnailRepresentation.RepresentationType.rawValue(QLThumbnailRepresentation.RepresentationType)", "Int", "{ $0.rawValue } as @Sendable (QLThumbnailRepresentation.RepresentationType) -> Int", { $0.rawValue } as @Sendable (QLThumbnailRepresentation.RepresentationType) -> Int)
    }
}
#endif
