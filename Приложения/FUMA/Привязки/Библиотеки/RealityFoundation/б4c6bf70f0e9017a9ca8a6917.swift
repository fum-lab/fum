// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func б4c6bf70f0e9017a9ca8a6917() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("RealityFoundation.TextureResource.generate(from:CoreGraphics.CGImage,named:String?,options:TextureResource.CreateOptions) async throws", "TextureResource", "{ try await TextureResource.generate(from: $0, named: $1, options: $2) } as @Sendable (CoreGraphics.CGImage, String?, TextureResource.CreateOptions) async throws -> TextureResource", { try await TextureResource.generate(from: $0, named: $1, options: $2) } as @Sendable (CoreGraphics.CGImage, String?, TextureResource.CreateOptions) async throws -> TextureResource, импорт: "RealityKit", зависимости: ["CoreGraphics"])
    }
}
