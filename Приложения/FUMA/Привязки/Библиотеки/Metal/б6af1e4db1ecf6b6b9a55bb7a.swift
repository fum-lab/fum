// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal

extension КаталогAPI {
    mutating func б6af1e4db1ecf6b6b9a55bb7a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Metal.MTLResourceID.textureID(MTLResourceID)", "UInt64", "{ $0.textureID } as @Sendable (MTLResourceID) -> UInt64", { $0.textureID } as @Sendable (MTLResourceID) -> UInt64)
        добавитьИзменение("Metal.MTLResourceID.textureID(MTLResourceID,UInt64) set", "Void", "{ $0.textureID = $1 } as @Sendable (inout MTLResourceID, UInt64) -> Void", { $0.textureID = $1 } as @Sendable (inout MTLResourceID, UInt64) -> Void)
    }
}
