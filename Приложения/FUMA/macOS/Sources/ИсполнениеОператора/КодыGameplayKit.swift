// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameplayKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыGameplayKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("GameplayKit.GKMeshGraphTriangulationMode.rawValue(GKMeshGraphTriangulationMode)", "UInt", "{ $0.rawValue } as @Sendable (GKMeshGraphTriangulationMode) -> UInt", { $0.rawValue } as @Sendable (GKMeshGraphTriangulationMode) -> UInt)
        добавить("GameplayKit.GKRTreeSplitStrategy.rawValue(GKRTreeSplitStrategy)", "Int", "{ $0.rawValue } as @Sendable (GKRTreeSplitStrategy) -> Int", { $0.rawValue } as @Sendable (GKRTreeSplitStrategy) -> Int)
    }
}
#endif
