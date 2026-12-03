// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6ad98b55336dc1e71dbbebf0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNNode.filters(SCNNode)", "[CoreImage.CIFilter]?", "{ $0.filters } as @MainActor @Sendable (SCNNode) -> [CoreImage.CIFilter]?", { $0.filters } as @MainActor @Sendable (SCNNode) -> [CoreImage.CIFilter]?, зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNNode.filters(SCNNode,[CoreImage.CIFilter]?) set", "Void", "{ $0.filters = $1 } as @MainActor @Sendable (inout SCNNode, [CoreImage.CIFilter]?) -> Void", { $0.filters = $1 } as @MainActor @Sendable (inout SCNNode, [CoreImage.CIFilter]?) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
