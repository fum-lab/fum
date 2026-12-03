// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLookThumbnailing
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1a2039450745e7c5e6fec073_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("QuickLookThumbnailing.QLThumbnailGenerator.saveBestRepresentation(QLThumbnailGenerator,QLThumbnailGenerator.Request,Foundation.URL,UniformTypeIdentifiers.UTType) async throws", "Void", "{ try await $0.saveBestRepresentation(for: $1, to: $2, as: $3) } as @MainActor @Sendable (QLThumbnailGenerator, QLThumbnailGenerator.Request, Foundation.URL, UniformTypeIdentifiers.UTType) async throws -> Void", { try await $0.saveBestRepresentation(for: $1, to: $2, as: $3) } as @MainActor @Sendable (QLThumbnailGenerator, QLThumbnailGenerator.Request, Foundation.URL, UniformTypeIdentifiers.UTType) async throws -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
