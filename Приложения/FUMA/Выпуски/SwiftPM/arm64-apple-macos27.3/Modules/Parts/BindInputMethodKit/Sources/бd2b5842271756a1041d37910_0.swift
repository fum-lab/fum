// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import InputMethodKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd2b5842271756a1041d37910_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("InputMethodKit.IMKInputController.menu(IMKInputController)", "AppKit.NSMenu?", "{ $0.menu() } as @MainActor @Sendable (IMKInputController) -> AppKit.NSMenu?", { $0.menu() } as @MainActor @Sendable (IMKInputController) -> AppKit.NSMenu?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
