// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б32115dc5a3267791cabf8d77_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.ARView.makeBackingLayer(ARView)", "QuartzCore.CALayer", "{ $0.makeBackingLayer() } as @MainActor @Sendable (ARView) -> QuartzCore.CALayer", { $0.makeBackingLayer() } as @MainActor @Sendable (ARView) -> QuartzCore.CALayer, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
#endif
