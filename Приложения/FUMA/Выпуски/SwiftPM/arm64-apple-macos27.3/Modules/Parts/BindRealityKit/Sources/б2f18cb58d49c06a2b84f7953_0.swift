// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2f18cb58d49c06a2b84f7953_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.ARView.acceptsFirstResponder(ARView)", "Bool", "{ $0.acceptsFirstResponder } as @MainActor @Sendable (ARView) -> Bool", { $0.acceptsFirstResponder } as @MainActor @Sendable (ARView) -> Bool, главныйАктор: true)
        добавить("RealityKit.ARView.frame(ARView)", "Foundation.NSRect", "{ $0.frame } as @MainActor @Sendable (ARView) -> Foundation.NSRect", { $0.frame } as @MainActor @Sendable (ARView) -> Foundation.NSRect, главныйАктор: true)
        добавитьИзменение("RealityKit.ARView.frame(ARView,Foundation.NSRect) set", "Void", "{ $0.frame = $1 } as @MainActor @Sendable (inout ARView, Foundation.NSRect) -> Void", { $0.frame = $1 } as @MainActor @Sendable (inout ARView, Foundation.NSRect) -> Void, главныйАктор: true)
        добавить("RealityKit.ARView.init(frame:Foundation.NSRect)", "ARView", "{ ARView(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> ARView", { ARView(frame: $0) } as @MainActor @Sendable (Foundation.NSRect) -> ARView, главныйАктор: true)
        добавить("RealityKit.ARView.layout(ARView)", "Void", "{ $0.layout() } as @MainActor @Sendable (ARView) -> Void", { $0.layout() } as @MainActor @Sendable (ARView) -> Void, главныйАктор: true)
        добавить("RealityKit.ARView.viewDidChangeBackingProperties(ARView)", "Void", "{ $0.viewDidChangeBackingProperties() } as @MainActor @Sendable (ARView) -> Void", { $0.viewDidChangeBackingProperties() } as @MainActor @Sendable (ARView) -> Void, главныйАктор: true)
        добавить("RealityKit.ARView.viewDidMoveToSuperview(ARView)", "Void", "{ $0.viewDidMoveToSuperview() } as @MainActor @Sendable (ARView) -> Void", { $0.viewDidMoveToSuperview() } as @MainActor @Sendable (ARView) -> Void, главныйАктор: true)
    }
}
#endif
