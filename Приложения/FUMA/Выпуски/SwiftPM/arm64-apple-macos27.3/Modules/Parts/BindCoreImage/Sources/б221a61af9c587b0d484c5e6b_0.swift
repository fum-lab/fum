// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б221a61af9c587b0d484c5e6b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIKernel.setROISelector(CIKernel,ObjectiveC.Selector)", "Void", "{ $0.setROISelector($1) } as @Sendable (CIKernel, ObjectiveC.Selector) -> Void", { $0.setROISelector($1) } as @Sendable (CIKernel, ObjectiveC.Selector) -> Void, зависимости: ["ObjectiveC"])
    }
}
#endif
