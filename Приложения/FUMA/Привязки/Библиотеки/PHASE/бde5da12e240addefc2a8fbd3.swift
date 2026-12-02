// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import PHASE

extension КаталогAPI {
    mutating func бde5da12e240addefc2a8fbd3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PHASE.PHASEEngine.RenderingMode.!=(PHASEEngine.RenderingMode,PHASEEngine.RenderingMode)", "Bool", "{ $0 != $1 } as @Sendable (PHASEEngine.RenderingMode, PHASEEngine.RenderingMode) -> Bool", { $0 != $1 } as @Sendable (PHASEEngine.RenderingMode, PHASEEngine.RenderingMode) -> Bool)
        добавить("PHASE.PHASEEngine.RenderingMode.client()", "PHASEEngine.RenderingMode", "{ PHASEEngine.RenderingMode.client } as @Sendable () -> PHASEEngine.RenderingMode", { PHASEEngine.RenderingMode.client } as @Sendable () -> PHASEEngine.RenderingMode)
        добавить("PHASE.PHASEEngine.RenderingMode.hashValue(PHASEEngine.RenderingMode)", "Int", "{ $0.hashValue } as @Sendable (PHASEEngine.RenderingMode) -> Int", { $0.hashValue } as @Sendable (PHASEEngine.RenderingMode) -> Int)
        добавить("PHASE.PHASEEngine.RenderingMode.init(rawValue:Int)", "PHASEEngine.RenderingMode?", "{ PHASEEngine.RenderingMode(rawValue: $0) } as @Sendable (Int) -> PHASEEngine.RenderingMode?", { PHASEEngine.RenderingMode(rawValue: $0) } as @Sendable (Int) -> PHASEEngine.RenderingMode?)
        добавить("PHASE.PHASEEngine.RenderingMode.local()", "PHASEEngine.RenderingMode", "{ PHASEEngine.RenderingMode.local } as @Sendable () -> PHASEEngine.RenderingMode", { PHASEEngine.RenderingMode.local } as @Sendable () -> PHASEEngine.RenderingMode)
        добавить("PHASE.PHASEEngine.init(updateMode:PHASEEngine.UpdateMode,renderingMode:PHASEEngine.RenderingMode)", "PHASEEngine", "{ PHASEEngine(updateMode: $0, renderingMode: $1) } as @MainActor @Sendable (PHASEEngine.UpdateMode, PHASEEngine.RenderingMode) -> PHASEEngine", { PHASEEngine(updateMode: $0, renderingMode: $1) } as @MainActor @Sendable (PHASEEngine.UpdateMode, PHASEEngine.RenderingMode) -> PHASEEngine, главныйАктор: true)
    }
}
