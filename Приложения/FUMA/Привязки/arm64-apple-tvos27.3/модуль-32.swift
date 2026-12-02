// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль32() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.UIView.isFocused(UIKit.UIView)", "Bool", "{ $0.isFocused } as @MainActor @Sendable (UIKit.UIView) -> Bool", { $0.isFocused } as @MainActor @Sendable (UIKit.UIView) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
    }
}
