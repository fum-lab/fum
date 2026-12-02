// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ModelIO
import PHASE

extension КаталогAPI {
    mutating func бc2b4d67472cb7ddab70ba479() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PHASE.PHASEShape.init(engine:PHASEEngine,mesh:ModelIO.MDLMesh)", "PHASEShape", "{ PHASEShape(engine: $0, mesh: $1) } as @MainActor @Sendable (PHASEEngine, ModelIO.MDLMesh) -> PHASEShape", { PHASEShape(engine: $0, mesh: $1) } as @MainActor @Sendable (PHASEEngine, ModelIO.MDLMesh) -> PHASEShape, зависимости: ["ModelIO"], главныйАктор: true)
        добавить("PHASE.PHASEShape.init(engine:PHASEEngine,mesh:ModelIO.MDLMesh,materials:[PHASEMaterial])", "PHASEShape", "{ PHASEShape(engine: $0, mesh: $1, materials: $2) } as @MainActor @Sendable (PHASEEngine, ModelIO.MDLMesh, [PHASEMaterial]) -> PHASEShape", { PHASEShape(engine: $0, mesh: $1, materials: $2) } as @MainActor @Sendable (PHASEEngine, ModelIO.MDLMesh, [PHASEMaterial]) -> PHASEShape, зависимости: ["ModelIO"], главныйАктор: true)
    }
}
