// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8d3e96fd61bfbb2a1793de4c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.LowLevelDeviceResource.init(sharedTextureHandle:Metal.MTLSharedTextureHandle) throws", "LowLevelDeviceResource", "{ try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource", { try LowLevelDeviceResource(sharedTextureHandle: $0) } as @MainActor @Sendable (Metal.MTLSharedTextureHandle) throws -> LowLevelDeviceResource, импорт: "RealityKit", зависимости: ["Metal"], главныйАктор: true)
    }
}
#endif
