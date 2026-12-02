// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import ObjectiveC

extension КаталогAPI {
    mutating func бc2d43cc35879e52049195af8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Metal.MTLCompileOptions.preprocessorMacros(MTLCompileOptions)", "[String : ObjectiveC.NSObject]?", "{ $0.preprocessorMacros } as @MainActor @Sendable (MTLCompileOptions) -> [String : ObjectiveC.NSObject]?", { $0.preprocessorMacros } as @MainActor @Sendable (MTLCompileOptions) -> [String : ObjectiveC.NSObject]?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавитьИзменение("Metal.MTLCompileOptions.preprocessorMacros(MTLCompileOptions,[String : ObjectiveC.NSObject]?) set", "Void", "{ $0.preprocessorMacros = $1 } as @MainActor @Sendable (inout MTLCompileOptions, [String : ObjectiveC.NSObject]?) -> Void", { $0.preprocessorMacros = $1 } as @MainActor @Sendable (inout MTLCompileOptions, [String : ObjectiveC.NSObject]?) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
