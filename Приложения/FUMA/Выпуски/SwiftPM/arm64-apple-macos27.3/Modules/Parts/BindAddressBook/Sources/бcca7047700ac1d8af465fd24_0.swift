// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AddressBook
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcca7047700ac1d8af465fd24_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AddressBook.NSObject.actionProperty(ObjectiveC.NSObject)", "String?", "{ $0.actionProperty() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?", { $0.actionProperty() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
