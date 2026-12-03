// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreTransferable
import Foundation
import LinkPresentation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe02adf7f6c464ae6fc97c43a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LinkPresentation.LinkMetadata.exportedContentTypes(LinkMetadata,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (LinkMetadata, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (LinkMetadata, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("LinkPresentation.LinkMetadata.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ LinkMetadata.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { LinkMetadata.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
    }
}
#endif
