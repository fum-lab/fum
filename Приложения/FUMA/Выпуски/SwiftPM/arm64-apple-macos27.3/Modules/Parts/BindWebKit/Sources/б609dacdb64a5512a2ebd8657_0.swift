// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import UniformTypeIdentifiers
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б609dacdb64a5512a2ebd8657_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("WebKit.WebPage.export(WebPage,Foundation.URL,UniformTypeIdentifiers.UTType?) async throws", "Foundation.URL", "{ try await $0.export(to: $1, contentType: $2) } as @Sendable (WebPage, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL", { try await $0.export(to: $1, contentType: $2) } as @Sendable (WebPage, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("WebKit.WebPage.exported(WebPage,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (WebPage, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (WebPage, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"])
        добавить("WebKit.WebPage.importedContentTypes(WebPage)", "[UniformTypeIdentifiers.UTType]", "{ $0.importedContentTypes() } as @Sendable (WebPage) -> [UniformTypeIdentifiers.UTType]", { $0.importedContentTypes() } as @Sendable (WebPage) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("WebKit.WebPage.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "WebPage", "{ try await WebPage(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> WebPage", { try await WebPage(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> WebPage, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("WebKit.WebPage.init(importing:Foundation.URL,contentType:UniformTypeIdentifiers.UTType?) async throws", "WebPage", "{ try await WebPage(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> WebPage", { try await WebPage(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> WebPage, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
