// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ContactsUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бad933b58db0a21dec77b0d9b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactsUI.CNContactPicker.close(CNContactPicker)", "Void", "{ $0.close() } as @MainActor @Sendable (CNContactPicker) -> Void", { $0.close() } as @MainActor @Sendable (CNContactPicker) -> Void, главныйАктор: true)
        добавить("ContactsUI.CNContactPicker.displayedKeys(CNContactPicker)", "[String]", "{ $0.displayedKeys } as @MainActor @Sendable (CNContactPicker) -> [String]", { $0.displayedKeys } as @MainActor @Sendable (CNContactPicker) -> [String], главныйАктор: true)
        добавитьИзменение("ContactsUI.CNContactPicker.displayedKeys(CNContactPicker,[String]) set", "Void", "{ $0.displayedKeys = $1 } as @MainActor @Sendable (inout CNContactPicker, [String]) -> Void", { $0.displayedKeys = $1 } as @MainActor @Sendable (inout CNContactPicker, [String]) -> Void, главныйАктор: true)
    }
}
#endif
