// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationModels
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc85f3b2470559f333e763379_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("FoundationModels.PrivateCloudComputeLanguageModel.supportsDataAttachmentType(PrivateCloudComputeLanguageModel,UniformTypeIdentifiers.UTType) async throws", "Bool", "{ try await $0.supportsDataAttachmentType($1) } as @Sendable (PrivateCloudComputeLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool", { try await $0.supportsDataAttachmentType($1) } as @Sendable (PrivateCloudComputeLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("FoundationModels.PrivateCloudComputeLanguageModel.supportsDataEntryType(PrivateCloudComputeLanguageModel,UniformTypeIdentifiers.UTType) async throws", "Bool", "{ try await $0.supportsDataEntryType($1) } as @Sendable (PrivateCloudComputeLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool", { try await $0.supportsDataEntryType($1) } as @Sendable (PrivateCloudComputeLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("FoundationModels.SystemLanguageModel.supportsDataAttachmentType(SystemLanguageModel,UniformTypeIdentifiers.UTType) async throws", "Bool", "{ try await $0.supportsDataAttachmentType($1) } as @Sendable (SystemLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool", { try await $0.supportsDataAttachmentType($1) } as @Sendable (SystemLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("FoundationModels.SystemLanguageModel.supportsDataEntryType(SystemLanguageModel,UniformTypeIdentifiers.UTType) async throws", "Bool", "{ try await $0.supportsDataEntryType($1) } as @Sendable (SystemLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool", { try await $0.supportsDataEntryType($1) } as @Sendable (SystemLanguageModel, UniformTypeIdentifiers.UTType) async throws -> Bool, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
