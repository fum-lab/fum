// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LinkPresentation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б220d41a7d8b169ed0452216e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("LinkPresentation.LinkMetadata.export(LinkMetadata,Foundation.URL,UniformTypeIdentifiers.UTType?) async throws", "Foundation.URL", "{ try await $0.export(to: $1, contentType: $2) } as @Sendable (LinkMetadata, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL", { try await $0.export(to: $1, contentType: $2) } as @Sendable (LinkMetadata, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("LinkPresentation.LinkMetadata.exported(LinkMetadata,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (LinkMetadata, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (LinkMetadata, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"])
        добавить("LinkPresentation.LinkMetadata.importedContentTypes(LinkMetadata)", "[UniformTypeIdentifiers.UTType]", "{ $0.importedContentTypes() } as @Sendable (LinkMetadata) -> [UniformTypeIdentifiers.UTType]", { $0.importedContentTypes() } as @Sendable (LinkMetadata) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("LinkPresentation.LinkMetadata.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "LinkMetadata", "{ try await LinkMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> LinkMetadata", { try await LinkMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> LinkMetadata, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("LinkPresentation.LinkMetadata.init(importing:Foundation.URL,contentType:UniformTypeIdentifiers.UTType?) async throws", "LinkMetadata", "{ try await LinkMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> LinkMetadata", { try await LinkMetadata(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> LinkMetadata, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
