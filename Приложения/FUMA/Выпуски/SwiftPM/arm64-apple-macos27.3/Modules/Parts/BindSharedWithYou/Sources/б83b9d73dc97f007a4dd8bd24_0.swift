// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SharedWithYou
import SharedWithYouCore
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б83b9d73dc97f007a4dd8bd24_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SharedWithYou.SWCollaborationMetadata.export(SharedWithYouCore.SWCollaborationMetadata,Foundation.URL,UniformTypeIdentifiers.UTType?) async throws", "Foundation.URL", "{ try await $0.export(to: $1, contentType: $2) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL", { try await $0.export(to: $1, contentType: $2) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL, зависимости: ["SharedWithYouCore", "UniformTypeIdentifiers"])
        добавитьОжидание("SharedWithYou.SWCollaborationMetadata.exported(SharedWithYouCore.SWCollaborationMetadata,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (SharedWithYouCore.SWCollaborationMetadata, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["SharedWithYouCore", "UniformTypeIdentifiers"])
        добавить("SharedWithYou.SWCollaborationMetadata.importedContentTypes(SharedWithYouCore.SWCollaborationMetadata)", "[UniformTypeIdentifiers.UTType]", "{ $0.importedContentTypes() } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> [UniformTypeIdentifiers.UTType]", { $0.importedContentTypes() } as @Sendable (SharedWithYouCore.SWCollaborationMetadata) -> [UniformTypeIdentifiers.UTType], зависимости: ["SharedWithYouCore", "UniformTypeIdentifiers"])
        добавитьОжидание("SharedWithYou.SWCollaborationMetadata.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "SharedWithYouCore.SWCollaborationMetadata", "{ try await SharedWithYouCore.SWCollaborationMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> SharedWithYouCore.SWCollaborationMetadata", { try await SharedWithYouCore.SWCollaborationMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> SharedWithYouCore.SWCollaborationMetadata, зависимости: ["SharedWithYouCore", "UniformTypeIdentifiers"])
        добавитьОжидание("SharedWithYou.SWCollaborationMetadata.init(importing:Foundation.URL,contentType:UniformTypeIdentifiers.UTType?) async throws", "SharedWithYouCore.SWCollaborationMetadata", "{ try await SharedWithYouCore.SWCollaborationMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> SharedWithYouCore.SWCollaborationMetadata", { try await SharedWithYouCore.SWCollaborationMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> SharedWithYouCore.SWCollaborationMetadata, зависимости: ["SharedWithYouCore", "UniformTypeIdentifiers"])
    }
}
#endif
