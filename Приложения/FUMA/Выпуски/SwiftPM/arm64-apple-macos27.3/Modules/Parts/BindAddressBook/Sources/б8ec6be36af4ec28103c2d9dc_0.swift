// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AddressBook
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8ec6be36af4ec28103c2d9dc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AddressBook.kABMultiValueMask() get", "Int32", "{ AddressBook.kABMultiValueMask } as @Sendable () -> Int32", { AddressBook.kABMultiValueMask } as @Sendable () -> Int32)
    }
}
#endif
