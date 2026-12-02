// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import InputMethodKit

extension КаталогAPI {
    mutating func модуль449() {
        часть0()
    }

    private mutating func часть0() {
        добавить("InputMethodKit.IMKInputController.menu(IMKInputController)", "AppKit.NSMenu?", "{ $0.menu() } as @MainActor @Sendable (IMKInputController) -> AppKit.NSMenu?", { $0.menu() } as @MainActor @Sendable (IMKInputController) -> AppKit.NSMenu?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
