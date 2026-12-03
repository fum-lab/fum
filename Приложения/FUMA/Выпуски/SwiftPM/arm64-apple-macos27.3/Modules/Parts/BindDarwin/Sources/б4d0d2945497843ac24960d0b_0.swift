// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4d0d2945497843ac24960d0b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Darwin.OSMemoryBarrier()", "Void", "Darwin.OSMemoryBarrier as @Sendable () -> Void", Darwin.OSMemoryBarrier as @Sendable () -> Void)
    }
}
#endif
