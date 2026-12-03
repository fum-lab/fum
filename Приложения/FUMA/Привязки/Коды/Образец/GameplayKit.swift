// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import GameplayKit

@MainActor func примерGameplayKit(_ числа: inout [String: String]) {
    числа["GameplayKit.GKMeshGraphTriangulationMode.init(rawValue:UInt)"] = String(GKMeshGraphTriangulationMode.centers.rawValue as UInt)
    числа["GameplayKit.GKRTreeSplitStrategy.init(rawValue:Int)"] = String(GKRTreeSplitStrategy.halve.rawValue as Int)
}
