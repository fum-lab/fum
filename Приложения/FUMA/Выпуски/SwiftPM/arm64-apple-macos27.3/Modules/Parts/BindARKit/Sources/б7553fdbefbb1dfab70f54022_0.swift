// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import Spatial

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7553fdbefbb1dfab70f54022_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARKitCoordinateSpace.ancestorSpace(ARKitCoordinateSpace)", "Spatial.WorldReferenceCoordinateSpace?", "{ $0.ancestorSpace } as @MainActor @Sendable (ARKitCoordinateSpace) -> Spatial.WorldReferenceCoordinateSpace?", { $0.ancestorSpace } as @MainActor @Sendable (ARKitCoordinateSpace) -> Spatial.WorldReferenceCoordinateSpace?, зависимости: ["Spatial"], главныйАктор: true)
    }
}
#endif
