// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreServices
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe2361e9c485e30bffc5053bc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreServices.AEObjectInit()", "Darwin.OSErr", "CoreServices.AEObjectInit as @Sendable () -> Darwin.OSErr", CoreServices.AEObjectInit as @Sendable () -> Darwin.OSErr, зависимости: ["Darwin"])
        добавить("CoreServices.kLSAppDoesNotClaimTypeErr() get", "Darwin.OSStatus", "{ CoreServices.kLSAppDoesNotClaimTypeErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSAppDoesNotClaimTypeErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSAppDoesNotSupportSchemeWarning() get", "Darwin.OSStatus", "{ CoreServices.kLSAppDoesNotSupportSchemeWarning } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSAppDoesNotSupportSchemeWarning } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSAppInTrashErr() get", "Darwin.OSStatus", "{ CoreServices.kLSAppInTrashErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSAppInTrashErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSApplicationNotFoundErr() get", "Darwin.OSStatus", "{ CoreServices.kLSApplicationNotFoundErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSApplicationNotFoundErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSAttributeNotFoundErr() get", "Darwin.OSStatus", "{ CoreServices.kLSAttributeNotFoundErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSAttributeNotFoundErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSAttributeNotSettableErr() get", "Darwin.OSStatus", "{ CoreServices.kLSAttributeNotSettableErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSAttributeNotSettableErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSCannotSetInfoErr() get", "Darwin.OSStatus", "{ CoreServices.kLSCannotSetInfoErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSCannotSetInfoErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSDataErr() get", "Darwin.OSStatus", "{ CoreServices.kLSDataErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSDataErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSDataTooOldErr() get", "Darwin.OSStatus", "{ CoreServices.kLSDataTooOldErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSDataTooOldErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSDataUnavailableErr() get", "Darwin.OSStatus", "{ CoreServices.kLSDataUnavailableErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSDataUnavailableErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSExecutableIncorrectFormat() get", "Darwin.OSStatus", "{ CoreServices.kLSExecutableIncorrectFormat } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSExecutableIncorrectFormat } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSGarbageCollectionUnsupportedErr() get", "Darwin.OSStatus", "{ CoreServices.kLSGarbageCollectionUnsupportedErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSGarbageCollectionUnsupportedErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSIncompatibleApplicationVersionErr() get", "Darwin.OSStatus", "{ CoreServices.kLSIncompatibleApplicationVersionErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSIncompatibleApplicationVersionErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSIncompatibleSystemVersionErr() get", "Darwin.OSStatus", "{ CoreServices.kLSIncompatibleSystemVersionErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSIncompatibleSystemVersionErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSLaunchInProgressErr() get", "Darwin.OSStatus", "{ CoreServices.kLSLaunchInProgressErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSLaunchInProgressErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSMalformedLocErr() get", "Darwin.OSStatus", "{ CoreServices.kLSMalformedLocErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSMalformedLocErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSMultipleSessionsNotSupportedErr() get", "Darwin.OSStatus", "{ CoreServices.kLSMultipleSessionsNotSupportedErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSMultipleSessionsNotSupportedErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNo32BitEnvironmentErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNo32BitEnvironmentErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNo32BitEnvironmentErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNoClassicEnvironmentErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNoClassicEnvironmentErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNoClassicEnvironmentErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNoExecutableErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNoExecutableErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNoExecutableErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNoLaunchPermissionErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNoLaunchPermissionErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNoLaunchPermissionErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNoRegistrationInfoErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNoRegistrationInfoErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNoRegistrationInfoErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNoRosettaEnvironmentErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNoRosettaEnvironmentErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNoRosettaEnvironmentErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNotAnApplicationErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNotAnApplicationErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNotAnApplicationErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNotInitializedErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNotInitializedErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNotInitializedErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSNotRegisteredErr() get", "Darwin.OSStatus", "{ CoreServices.kLSNotRegisteredErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSNotRegisteredErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSServerCommunicationErr() get", "Darwin.OSStatus", "{ CoreServices.kLSServerCommunicationErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSServerCommunicationErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSUnknownErr() get", "Darwin.OSStatus", "{ CoreServices.kLSUnknownErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSUnknownErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreServices.kLSUnknownTypeErr() get", "Darwin.OSStatus", "{ CoreServices.kLSUnknownTypeErr } as @Sendable () -> Darwin.OSStatus", { CoreServices.kLSUnknownTypeErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
