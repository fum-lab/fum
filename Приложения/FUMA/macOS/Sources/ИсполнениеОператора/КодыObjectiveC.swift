// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыObjectiveC() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ObjectiveC.objc_AssociationPolicy.rawValue(objc_AssociationPolicy)", "UInt", "{ $0.rawValue } as @Sendable (objc_AssociationPolicy) -> UInt", { $0.rawValue } as @Sendable (objc_AssociationPolicy) -> UInt)
    }
}
#endif
