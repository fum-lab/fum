// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Metal
import ObjectiveC

@available(macOS 27.3, *)
extension КаталогAPI {
    mutating func модуль514() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Metal.MTLCompileOptions.preprocessorMacros(MTLCompileOptions)", "[String : ObjectiveC.NSObject]?", "{ $0.preprocessorMacros } as @MainActor @Sendable (MTLCompileOptions) -> [String : ObjectiveC.NSObject]?", { $0.preprocessorMacros } as @MainActor @Sendable (MTLCompileOptions) -> [String : ObjectiveC.NSObject]?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавитьИзменение("Metal.MTLCompileOptions.preprocessorMacros(MTLCompileOptions,[String : ObjectiveC.NSObject]?) set", "Void", "{ $0.preprocessorMacros = $1 } as @MainActor @Sendable (inout MTLCompileOptions, [String : ObjectiveC.NSObject]?) -> Void", { $0.preprocessorMacros = $1 } as @MainActor @Sendable (inout MTLCompileOptions, [String : ObjectiveC.NSObject]?) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
