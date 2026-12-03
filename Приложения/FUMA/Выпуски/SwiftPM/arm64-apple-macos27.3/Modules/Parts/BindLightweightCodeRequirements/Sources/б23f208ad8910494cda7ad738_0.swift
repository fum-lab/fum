// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import LightweightCodeRequirements

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б23f208ad8910494cda7ad738_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LightweightCodeRequirements.ValidationResult.failureReason(ValidationResult)", "Darwin.OSStatus", "{ $0.failureReason } as @MainActor @Sendable (ValidationResult) -> Darwin.OSStatus", { $0.failureReason } as @MainActor @Sendable (ValidationResult) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
