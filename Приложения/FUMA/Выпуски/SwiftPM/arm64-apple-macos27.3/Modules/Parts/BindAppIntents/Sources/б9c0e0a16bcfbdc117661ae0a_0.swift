// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import CoreTransferable
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9c0e0a16bcfbdc117661ae0a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.IntentPerson.exportedContentTypes(IntentPerson,CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ $0.exportedContentTypes($1) } as @Sendable (IntentPerson, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { $0.exportedContentTypes($1) } as @Sendable (IntentPerson, CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
        добавить("AppIntents.IntentPerson.exportedContentTypes(visibility:CoreTransferable.TransferRepresentationVisibility)", "[UniformTypeIdentifiers.UTType]", "{ IntentPerson.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType]", { IntentPerson.exportedContentTypes(visibility: $0) } as @Sendable (CoreTransferable.TransferRepresentationVisibility) -> [UniformTypeIdentifiers.UTType], зависимости: ["CoreTransferable", "UniformTypeIdentifiers"])
    }
}
#endif
