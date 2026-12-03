// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import os_object

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б22421e2a7035c57e966c3d2b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("os_object.OS_OBJECT_HAVE_OBJC_SUPPORT() get", "Int32", "{ os_object.OS_OBJECT_HAVE_OBJC_SUPPORT } as @Sendable () -> Int32", { os_object.OS_OBJECT_HAVE_OBJC_SUPPORT } as @Sendable () -> Int32)
    }
}
#endif
