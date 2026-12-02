// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

extension КаталогAPI {
    mutating func б8d3e96fd61bfbb2a1793de4c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.LowLevelDeviceResource.init(sharedTextureHandle:Metal.MTLSharedTextureHandle) throws", "LowLevelDeviceResource", "{ try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource", { try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
