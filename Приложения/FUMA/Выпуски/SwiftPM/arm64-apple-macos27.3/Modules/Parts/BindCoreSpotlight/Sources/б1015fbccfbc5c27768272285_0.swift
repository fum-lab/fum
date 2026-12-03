// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1015fbccfbc5c27768272285_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("CoreSpotlight.CSSearchableIndex.fetchData(CSSearchableIndex,String,String,UniformTypeIdentifiers.UTType) async throws", "Foundation.Data", "{ try await $0.fetchData(forBundleIdentifier: $1, itemIdentifier: $2, contentType: $3) } as @MainActor @Sendable (CSSearchableIndex, String, String, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data", { try await $0.fetchData(forBundleIdentifier: $1, itemIdentifier: $2, contentType: $3) } as @MainActor @Sendable (CSSearchableIndex, String, String, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
