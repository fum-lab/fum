// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б80ef7652ac4008ccd3780e4e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ObjectiveC.NXHashTablePrototype.style(NXHashTablePrototype)", "Int32", "{ $0.style } as @Sendable (NXHashTablePrototype) -> Int32", { $0.style } as @Sendable (NXHashTablePrototype) -> Int32)
        добавить("ObjectiveC.objc_removeExceptionHandler(UInt)", "Void", "ObjectiveC.objc_removeExceptionHandler as @Sendable (UInt) -> Void", ObjectiveC.objc_removeExceptionHandler as @Sendable (UInt) -> Void)
    }
}
#endif
