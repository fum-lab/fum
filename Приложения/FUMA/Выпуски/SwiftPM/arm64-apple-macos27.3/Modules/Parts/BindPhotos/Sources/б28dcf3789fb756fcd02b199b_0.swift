// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б28dcf3789fb756fcd02b199b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHAsset.contentType(PHAsset)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (PHAsset) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (PHAsset) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("Photos.PHAssetResource.contentType(PHAssetResource)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @MainActor @Sendable (PHAssetResource) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @MainActor @Sendable (PHAssetResource) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("Photos.PHAssetResourceCreationOptions.contentType(PHAssetResourceCreationOptions)", "UniformTypeIdentifiers.UTType?", "{ $0.contentType } as @MainActor @Sendable (PHAssetResourceCreationOptions) -> UniformTypeIdentifiers.UTType?", { $0.contentType } as @MainActor @Sendable (PHAssetResourceCreationOptions) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавитьИзменение("Photos.PHAssetResourceCreationOptions.contentType(PHAssetResourceCreationOptions,UniformTypeIdentifiers.UTType?) set", "Void", "{ $0.contentType = $1 } as @MainActor @Sendable (inout PHAssetResourceCreationOptions, UniformTypeIdentifiers.UTType?) -> Void", { $0.contentType = $1 } as @MainActor @Sendable (inout PHAssetResourceCreationOptions, UniformTypeIdentifiers.UTType?) -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("Photos.PHContentEditingInput.contentType(PHContentEditingInput)", "UniformTypeIdentifiers.UTType?", "{ $0.contentType } as @MainActor @Sendable (PHContentEditingInput) -> UniformTypeIdentifiers.UTType?", { $0.contentType } as @MainActor @Sendable (PHContentEditingInput) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("Photos.PHContentEditingOutput.defaultRenderedContentType(PHContentEditingOutput)", "UniformTypeIdentifiers.UTType?", "{ $0.defaultRenderedContentType } as @MainActor @Sendable (PHContentEditingOutput) -> UniformTypeIdentifiers.UTType?", { $0.defaultRenderedContentType } as @MainActor @Sendable (PHContentEditingOutput) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("Photos.PHContentEditingOutput.renderedContentURL(PHContentEditingOutput,UniformTypeIdentifiers.UTType) throws", "Foundation.URL", "{ try $0.renderedContentURL(for: $1) } as @MainActor @Sendable (PHContentEditingOutput, UniformTypeIdentifiers.UTType) throws -> Foundation.URL", { try $0.renderedContentURL(for: $1) } as @MainActor @Sendable (PHContentEditingOutput, UniformTypeIdentifiers.UTType) throws -> Foundation.URL, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("Photos.PHContentEditingOutput.supportedRenderedContentTypes(PHContentEditingOutput)", "[UniformTypeIdentifiers.UTType]", "{ $0.supportedRenderedContentTypes } as @MainActor @Sendable (PHContentEditingOutput) -> [UniformTypeIdentifiers.UTType]", { $0.supportedRenderedContentTypes } as @MainActor @Sendable (PHContentEditingOutput) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
