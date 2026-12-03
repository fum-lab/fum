// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import os_object

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42ab59ee22ffd18475668fe8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("os_object.OS_OBJECT_SWIFT3() get", "Int32", "{ os_object.OS_OBJECT_SWIFT3 } as @Sendable () -> Int32", { os_object.OS_OBJECT_SWIFT3 } as @Sendable () -> Int32)
        добавить("os_object.OS_OBJECT_USE_OBJC() get", "Int32", "{ os_object.OS_OBJECT_USE_OBJC } as @Sendable () -> Int32", { os_object.OS_OBJECT_USE_OBJC } as @Sendable () -> Int32)
        добавить("os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE() get", "Int32", "{ os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE } as @Sendable () -> Int32", { os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE } as @Sendable () -> Int32)
    }
}
#endif
