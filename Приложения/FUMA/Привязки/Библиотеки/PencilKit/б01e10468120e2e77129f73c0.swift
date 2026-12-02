// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import PencilKit

extension КаталогAPI {
    mutating func б01e10468120e2e77129f73c0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PencilKit.PKToolPicker.prefersDismissControlVisible(PKToolPicker)", "Bool", "{ $0.prefersDismissControlVisible } as @MainActor @Sendable (PKToolPicker) -> Bool", { $0.prefersDismissControlVisible } as @MainActor @Sendable (PKToolPicker) -> Bool, главныйАктор: true)
        добавитьИзменение("PencilKit.PKToolPicker.prefersDismissControlVisible(PKToolPicker,Bool) set", "Void", "{ $0.prefersDismissControlVisible = $1 } as @MainActor @Sendable (inout PKToolPicker, Bool) -> Void", { $0.prefersDismissControlVisible = $1 } as @MainActor @Sendable (inout PKToolPicker, Bool) -> Void, главныйАктор: true)
    }
}
