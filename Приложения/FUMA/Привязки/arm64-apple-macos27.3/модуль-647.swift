// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore
import RealityKit

extension КаталогAPI {
    mutating func модуль647() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.ARView.makeBackingLayer(ARView)", "QuartzCore.CALayer", "{ $0.makeBackingLayer() } as @MainActor @Sendable (ARView) -> QuartzCore.CALayer", { $0.makeBackingLayer() } as @MainActor @Sendable (ARView) -> QuartzCore.CALayer, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
