// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ServiceManagement

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9db35f5e7720fd83cba309f5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ServiceManagement.SMAppService.Status.!=(SMAppService.Status,SMAppService.Status)", "Bool", "{ $0 != $1 } as @Sendable (SMAppService.Status, SMAppService.Status) -> Bool", { $0 != $1 } as @Sendable (SMAppService.Status, SMAppService.Status) -> Bool)
        добавить("ServiceManagement.SMAppService.Status.enabled()", "SMAppService.Status", "{ SMAppService.Status.enabled } as @Sendable () -> SMAppService.Status", { SMAppService.Status.enabled } as @Sendable () -> SMAppService.Status)
        добавить("ServiceManagement.SMAppService.Status.hashValue(SMAppService.Status)", "Int", "{ $0.hashValue } as @Sendable (SMAppService.Status) -> Int", { $0.hashValue } as @Sendable (SMAppService.Status) -> Int)
        добавить("ServiceManagement.SMAppService.Status.init(rawValue:Int)", "SMAppService.Status?", "{ SMAppService.Status(rawValue: $0) } as @Sendable (Int) -> SMAppService.Status?", { SMAppService.Status(rawValue: $0) } as @Sendable (Int) -> SMAppService.Status?)
        добавить("ServiceManagement.SMAppService.Status.notFound()", "SMAppService.Status", "{ SMAppService.Status.notFound } as @Sendable () -> SMAppService.Status", { SMAppService.Status.notFound } as @Sendable () -> SMAppService.Status)
        добавить("ServiceManagement.SMAppService.Status.notRegistered()", "SMAppService.Status", "{ SMAppService.Status.notRegistered } as @Sendable () -> SMAppService.Status", { SMAppService.Status.notRegistered } as @Sendable () -> SMAppService.Status)
        добавить("ServiceManagement.SMAppService.Status.requiresApproval()", "SMAppService.Status", "{ SMAppService.Status.requiresApproval } as @Sendable () -> SMAppService.Status", { SMAppService.Status.requiresApproval } as @Sendable () -> SMAppService.Status)
        добавить("ServiceManagement.SMAppService.agent(plistName:String)", "SMAppService", "{ SMAppService.agent(plistName: $0) } as @MainActor @Sendable (String) -> SMAppService", { SMAppService.agent(plistName: $0) } as @MainActor @Sendable (String) -> SMAppService, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.daemon(plistName:String)", "SMAppService", "{ SMAppService.daemon(plistName: $0) } as @MainActor @Sendable (String) -> SMAppService", { SMAppService.daemon(plistName: $0) } as @MainActor @Sendable (String) -> SMAppService, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.loginItem(identifier:String)", "SMAppService", "{ SMAppService.loginItem(identifier: $0) } as @MainActor @Sendable (String) -> SMAppService", { SMAppService.loginItem(identifier: $0) } as @MainActor @Sendable (String) -> SMAppService, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.mainApp()", "SMAppService", "{ SMAppService.mainApp } as @MainActor @Sendable () -> SMAppService", { SMAppService.mainApp } as @MainActor @Sendable () -> SMAppService, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.openSystemSettingsLoginItems()", "Void", "{ SMAppService.openSystemSettingsLoginItems() } as @Sendable () -> Void", { SMAppService.openSystemSettingsLoginItems() } as @Sendable () -> Void)
        добавить("ServiceManagement.SMAppService.register(SMAppService) throws", "Void", "{ try $0.register() } as @MainActor @Sendable (SMAppService) throws -> Void", { try $0.register() } as @MainActor @Sendable (SMAppService) throws -> Void, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.status(SMAppService)", "SMAppService.Status", "{ $0.status } as @MainActor @Sendable (SMAppService) -> SMAppService.Status", { $0.status } as @MainActor @Sendable (SMAppService) -> SMAppService.Status, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.statusForLegacyPlist(at:Foundation.URL)", "SMAppService.Status", "{ SMAppService.statusForLegacyPlist(at: $0) } as @Sendable (Foundation.URL) -> SMAppService.Status", { SMAppService.statusForLegacyPlist(at: $0) } as @Sendable (Foundation.URL) -> SMAppService.Status)
        добавитьОжидание("ServiceManagement.SMAppService.unregister(SMAppService) async throws", "Void", "{ try await $0.unregister() } as @MainActor @Sendable (SMAppService) async throws -> Void", { try await $0.unregister() } as @MainActor @Sendable (SMAppService) async throws -> Void, главныйАктор: true)
        добавить("ServiceManagement.SMAppService.unregister(SMAppService) throws", "Void", "{ try $0.unregister() } as @MainActor @Sendable (SMAppService) throws -> Void", { try $0.unregister() } as @MainActor @Sendable (SMAppService) throws -> Void, главныйАктор: true)
        добавить("ServiceManagement.SMAppServiceErrorDomain() get", "String", "{ ServiceManagement.SMAppServiceErrorDomain } as @Sendable () -> String", { ServiceManagement.SMAppServiceErrorDomain } as @Sendable () -> String)
        добавить("ServiceManagement.kSMErrorAlreadyRegistered() get", "Int", "{ ServiceManagement.kSMErrorAlreadyRegistered } as @Sendable () -> Int", { ServiceManagement.kSMErrorAlreadyRegistered } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorAuthorizationFailure() get", "Int", "{ ServiceManagement.kSMErrorAuthorizationFailure } as @Sendable () -> Int", { ServiceManagement.kSMErrorAuthorizationFailure } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorInternalFailure() get", "Int", "{ ServiceManagement.kSMErrorInternalFailure } as @Sendable () -> Int", { ServiceManagement.kSMErrorInternalFailure } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorInvalidPlist() get", "Int", "{ ServiceManagement.kSMErrorInvalidPlist } as @Sendable () -> Int", { ServiceManagement.kSMErrorInvalidPlist } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorInvalidSignature() get", "Int", "{ ServiceManagement.kSMErrorInvalidSignature } as @Sendable () -> Int", { ServiceManagement.kSMErrorInvalidSignature } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorJobMustBeEnabled() get", "Int", "{ ServiceManagement.kSMErrorJobMustBeEnabled } as @Sendable () -> Int", { ServiceManagement.kSMErrorJobMustBeEnabled } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorJobNotFound() get", "Int", "{ ServiceManagement.kSMErrorJobNotFound } as @Sendable () -> Int", { ServiceManagement.kSMErrorJobNotFound } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorJobPlistNotFound() get", "Int", "{ ServiceManagement.kSMErrorJobPlistNotFound } as @Sendable () -> Int", { ServiceManagement.kSMErrorJobPlistNotFound } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorLaunchDeniedByUser() get", "Int", "{ ServiceManagement.kSMErrorLaunchDeniedByUser } as @Sendable () -> Int", { ServiceManagement.kSMErrorLaunchDeniedByUser } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorServiceUnavailable() get", "Int", "{ ServiceManagement.kSMErrorServiceUnavailable } as @Sendable () -> Int", { ServiceManagement.kSMErrorServiceUnavailable } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMErrorToolNotValid() get", "Int", "{ ServiceManagement.kSMErrorToolNotValid } as @Sendable () -> Int", { ServiceManagement.kSMErrorToolNotValid } as @Sendable () -> Int)
        добавить("ServiceManagement.kSMRightBlessPrivilegedHelper() get", "String", "{ ServiceManagement.kSMRightBlessPrivilegedHelper } as @Sendable () -> String", { ServiceManagement.kSMRightBlessPrivilegedHelper } as @Sendable () -> String)
        добавить("ServiceManagement.kSMRightModifySystemDaemons() get", "String", "{ ServiceManagement.kSMRightModifySystemDaemons } as @Sendable () -> String", { ServiceManagement.kSMRightModifySystemDaemons } as @Sendable () -> String)
    }
}
#endif
