// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import SceneKit

extension КаталогAPI {
    mutating func б6ad98b55336dc1e71dbbebf0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNNode.filters(SCNNode)", "[CoreImage.CIFilter]?", "{ $0.filters } as @MainActor @Sendable (SCNNode) -> [CoreImage.CIFilter]?", { $0.filters } as @MainActor @Sendable (SCNNode) -> [CoreImage.CIFilter]?, зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("SceneKit.SCNNode.filters(SCNNode,[CoreImage.CIFilter]?) set", "Void", "{ $0.filters = $1 } as @MainActor @Sendable (inout SCNNode, [CoreImage.CIFilter]?) -> Void", { $0.filters = $1 } as @MainActor @Sendable (inout SCNNode, [CoreImage.CIFilter]?) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
