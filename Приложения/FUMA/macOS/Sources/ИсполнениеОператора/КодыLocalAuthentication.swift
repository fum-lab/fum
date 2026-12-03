// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыLocalAuthentication() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("LocalAuthentication.LAAccessControlOperation.rawValue(LAAccessControlOperation)", "Int", "{ $0.rawValue } as @Sendable (LAAccessControlOperation) -> Int", { $0.rawValue } as @Sendable (LAAccessControlOperation) -> Int)
        добавить("LocalAuthentication.LABiometryType.rawValue(LABiometryType)", "Int", "{ $0.rawValue } as @Sendable (LABiometryType) -> Int", { $0.rawValue } as @Sendable (LABiometryType) -> Int)
        добавить("LocalAuthentication.LACompanionType.rawValue(LACompanionType)", "Int", "{ $0.rawValue } as @Sendable (LACompanionType) -> Int", { $0.rawValue } as @Sendable (LACompanionType) -> Int)
        добавить("LocalAuthentication.LACredentialType.rawValue(LACredentialType)", "Int", "{ $0.rawValue } as @Sendable (LACredentialType) -> Int", { $0.rawValue } as @Sendable (LACredentialType) -> Int)
        добавить("LocalAuthentication.LAError.Code.rawValue(LAError.Code)", "Int", "{ $0.rawValue } as @Sendable (LAError.Code) -> Int", { $0.rawValue } as @Sendable (LAError.Code) -> Int)
        добавить("LocalAuthentication.LAPolicy.rawValue(LAPolicy)", "Int", "{ $0.rawValue } as @Sendable (LAPolicy) -> Int", { $0.rawValue } as @Sendable (LAPolicy) -> Int)
        добавить("LocalAuthentication.LARight.State.rawValue(LARight.State)", "Int", "{ $0.rawValue } as @Sendable (LARight.State) -> Int", { $0.rawValue } as @Sendable (LARight.State) -> Int)
    }
}
#endif
