// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б147ce61acc6ac04c98a156a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Darwin.REG_APPROX_MATCHER() get", "Int32", "{ Darwin.REG_APPROX_MATCHER } as @Sendable () -> Int32", { Darwin.REG_APPROX_MATCHER } as @Sendable () -> Int32)
        добавить("Darwin.REG_USEBYTES() get", "Int32", "{ Darwin.REG_USEBYTES } as @Sendable () -> Int32", { Darwin.REG_USEBYTES } as @Sendable () -> Int32)
    }
}
#endif
