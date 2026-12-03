// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc30038d9e2cac6f2809c8402_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.GaussianSplatResource.colorSpace(GaussianSplatResource)", "CoreGraphics.CGColorSpace", "{ $0.colorSpace } as @MainActor @Sendable (GaussianSplatResource) -> CoreGraphics.CGColorSpace", { $0.colorSpace } as @MainActor @Sendable (GaussianSplatResource) -> CoreGraphics.CGColorSpace, импорт: "RealityKit", зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
