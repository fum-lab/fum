// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль195() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("CoreSpotlight.CSSearchableIndex.fetchData(CSSearchableIndex,String,String,UniformTypeIdentifiers.UTType) async throws", "Foundation.Data", "{ try await $0.fetchData(forBundleIdentifier: $1, itemIdentifier: $2, contentType: $3) } as @MainActor @Sendable (CSSearchableIndex, String, String, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data", { try await $0.fetchData(forBundleIdentifier: $1, itemIdentifier: $2, contentType: $3) } as @MainActor @Sendable (CSSearchableIndex, String, String, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.init(contentType:UniformTypeIdentifiers.UTType)", "CSSearchableItemAttributeSet", "{ CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet", { CSSearchableItemAttributeSet(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> CSSearchableItemAttributeSet, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
