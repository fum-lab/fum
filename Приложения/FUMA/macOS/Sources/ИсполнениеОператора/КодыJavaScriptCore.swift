// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import JavaScriptCore

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыJavaScriptCore() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("JavaScriptCore.JSRelationCondition.rawValue(JSRelationCondition)", "UInt32", "{ $0.rawValue } as @Sendable (JSRelationCondition) -> UInt32", { $0.rawValue } as @Sendable (JSRelationCondition) -> UInt32)
    }
}
#endif
