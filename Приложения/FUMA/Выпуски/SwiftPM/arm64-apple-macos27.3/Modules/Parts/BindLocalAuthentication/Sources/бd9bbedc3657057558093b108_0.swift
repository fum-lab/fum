// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd9bbedc3657057558093b108_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LocalAuthentication.LACompanionType.watch()", "LACompanionType", "{ LACompanionType.watch } as @Sendable () -> LACompanionType", { LACompanionType.watch } as @Sendable () -> LACompanionType)
        добавить("LocalAuthentication.LAError.Code.biometryDisconnected()", "LAError.Code", "{ LAError.Code.biometryDisconnected } as @Sendable () -> LAError.Code", { LAError.Code.biometryDisconnected } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.Code.biometryNotPaired()", "LAError.Code", "{ LAError.Code.biometryNotPaired } as @Sendable () -> LAError.Code", { LAError.Code.biometryNotPaired } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.Code.invalidDimensions()", "LAError.Code", "{ LAError.Code.invalidDimensions } as @Sendable () -> LAError.Code", { LAError.Code.invalidDimensions } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.biometryDisconnected()", "LAError.Code", "{ LAError.biometryDisconnected } as @Sendable () -> LAError.Code", { LAError.biometryDisconnected } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.biometryNotPaired()", "LAError.Code", "{ LAError.biometryNotPaired } as @Sendable () -> LAError.Code", { LAError.biometryNotPaired } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.invalidDimensions()", "LAError.Code", "{ LAError.invalidDimensions } as @Sendable () -> LAError.Code", { LAError.invalidDimensions } as @Sendable () -> LAError.Code)
    }
}
#endif
