// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import os_object

extension КаталогAPI {
    mutating func модуль481() {
        часть0()
    }

    private mutating func часть0() {
        добавить("os_object.OS_OBJECT_HAVE_OBJC_SUPPORT() get", "Int32", "{ os_object.OS_OBJECT_HAVE_OBJC_SUPPORT } as @Sendable () -> Int32", { os_object.OS_OBJECT_HAVE_OBJC_SUPPORT } as @Sendable () -> Int32)
        добавить("os_object.OS_OBJECT_SWIFT3() get", "Int32", "{ os_object.OS_OBJECT_SWIFT3 } as @Sendable () -> Int32", { os_object.OS_OBJECT_SWIFT3 } as @Sendable () -> Int32)
        добавить("os_object.OS_OBJECT_USE_OBJC() get", "Int32", "{ os_object.OS_OBJECT_USE_OBJC } as @Sendable () -> Int32", { os_object.OS_OBJECT_USE_OBJC } as @Sendable () -> Int32)
        добавить("os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE() get", "Int32", "{ os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE } as @Sendable () -> Int32", { os_object.OS_OBJECT_USE_OBJC_RETAIN_RELEASE } as @Sendable () -> Int32)
    }
}
