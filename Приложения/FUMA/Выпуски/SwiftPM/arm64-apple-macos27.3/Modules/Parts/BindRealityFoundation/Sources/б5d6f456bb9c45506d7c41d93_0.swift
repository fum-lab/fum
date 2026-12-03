// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5d6f456bb9c45506d7c41d93_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("RealityFoundation.Entity.init(from:Foundation.Data,named:String?,contentType:UniformTypeIdentifiers.UTType) async throws", "Entity", "{ try await Entity(from: $0, named: $1, contentType: $2) } as @Sendable (Foundation.Data, String?, UniformTypeIdentifiers.UTType) async throws -> Entity", { try await Entity(from: $0, named: $1, contentType: $2) } as @Sendable (Foundation.Data, String?, UniformTypeIdentifiers.UTType) async throws -> Entity, импорт: "RealityKit", зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
