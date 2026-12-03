// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import libkern

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б81bf350a05ac299bbb02f1c7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("libkern.OSTYPES_K64_REV() get", "Int32", "{ libkern.OSTYPES_K64_REV } as @Sendable () -> Int32", { libkern.OSTYPES_K64_REV } as @Sendable () -> Int32)
        добавить("libkern.kCacheFunctionFlushDcache() get", "Int32", "{ libkern.kCacheFunctionFlushDcache } as @Sendable () -> Int32", { libkern.kCacheFunctionFlushDcache } as @Sendable () -> Int32)
        добавить("libkern.kCacheFunctionPrepareForExecution() get", "Int32", "{ libkern.kCacheFunctionPrepareForExecution } as @Sendable () -> Int32", { libkern.kCacheFunctionPrepareForExecution } as @Sendable () -> Int32)
        добавить("libkern.kOSReturnSuccess() get", "Int32", "{ libkern.kOSReturnSuccess } as @Sendable () -> Int32", { libkern.kOSReturnSuccess } as @Sendable () -> Int32)
    }
}
#endif
