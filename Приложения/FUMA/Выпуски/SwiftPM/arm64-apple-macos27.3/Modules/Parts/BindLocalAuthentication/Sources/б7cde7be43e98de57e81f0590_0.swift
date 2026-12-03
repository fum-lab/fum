// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7cde7be43e98de57e81f0590_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LocalAuthentication.LADomainState.companion(LADomainState)", "LADomainStateCompanion", "{ $0.companion } as @MainActor @Sendable (LADomainState) -> LADomainStateCompanion", { $0.companion } as @MainActor @Sendable (LADomainState) -> LADomainStateCompanion, главныйАктор: true)
        добавить("LocalAuthentication.LADomainStateCompanion.availableCompanionTypes(LADomainStateCompanion)", "Set<LACompanionType>", "{ $0.availableCompanionTypes } as @MainActor @Sendable (LADomainStateCompanion) -> Set<LACompanionType>", { $0.availableCompanionTypes } as @MainActor @Sendable (LADomainStateCompanion) -> Set<LACompanionType>, главныйАктор: true)
        добавить("LocalAuthentication.LADomainStateCompanion.stateHash(LADomainStateCompanion)", "Foundation.Data?", "{ $0.stateHash } as @MainActor @Sendable (LADomainStateCompanion) -> Foundation.Data?", { $0.stateHash } as @MainActor @Sendable (LADomainStateCompanion) -> Foundation.Data?, главныйАктор: true)
        добавить("LocalAuthentication.LADomainStateCompanion.stateHash(LADomainStateCompanion,LACompanionType)", "Foundation.Data?", "{ $0.stateHash(for: $1) } as @MainActor @Sendable (LADomainStateCompanion, LACompanionType) -> Foundation.Data?", { $0.stateHash(for: $1) } as @MainActor @Sendable (LADomainStateCompanion, LACompanionType) -> Foundation.Data?, главныйАктор: true)
        добавить("LocalAuthentication.LAEnvironment.State.companions(LAEnvironment.State)", "[LAEnvironment.MechanismCompanion]", "{ $0.companions } as @Sendable (LAEnvironment.State) -> [LAEnvironment.MechanismCompanion]", { $0.companions } as @Sendable (LAEnvironment.State) -> [LAEnvironment.MechanismCompanion])
        добавить("LocalAuthentication.LAError.Code.companionNotAvailable()", "LAError.Code", "{ LAError.Code.companionNotAvailable } as @Sendable () -> LAError.Code", { LAError.Code.companionNotAvailable } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAError.companionNotAvailable()", "LAError.Code", "{ LAError.companionNotAvailable } as @Sendable () -> LAError.Code", { LAError.companionNotAvailable } as @Sendable () -> LAError.Code)
        добавить("LocalAuthentication.LAPolicy.deviceOwnerAuthenticationWithBiometricsOrCompanion()", "LAPolicy", "{ LAPolicy.deviceOwnerAuthenticationWithBiometricsOrCompanion } as @Sendable () -> LAPolicy", { LAPolicy.deviceOwnerAuthenticationWithBiometricsOrCompanion } as @Sendable () -> LAPolicy)
        добавить("LocalAuthentication.LAPolicy.deviceOwnerAuthenticationWithCompanion()", "LAPolicy", "{ LAPolicy.deviceOwnerAuthenticationWithCompanion } as @Sendable () -> LAPolicy", { LAPolicy.deviceOwnerAuthenticationWithCompanion } as @Sendable () -> LAPolicy)
    }
}
#endif
