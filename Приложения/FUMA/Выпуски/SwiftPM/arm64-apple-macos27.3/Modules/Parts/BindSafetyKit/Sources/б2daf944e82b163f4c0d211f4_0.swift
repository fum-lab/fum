// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SafetyKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2daf944e82b163f4c0d211f4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SafetyKit.SAAuthorizationStatus.!=(SAAuthorizationStatus,SAAuthorizationStatus)", "Bool", "{ $0 != $1 } as @Sendable (SAAuthorizationStatus, SAAuthorizationStatus) -> Bool", { $0 != $1 } as @Sendable (SAAuthorizationStatus, SAAuthorizationStatus) -> Bool)
        добавить("SafetyKit.SAAuthorizationStatus.authorized()", "SAAuthorizationStatus", "{ SAAuthorizationStatus.authorized } as @Sendable () -> SAAuthorizationStatus", { SAAuthorizationStatus.authorized } as @Sendable () -> SAAuthorizationStatus)
        добавить("SafetyKit.SAAuthorizationStatus.denied()", "SAAuthorizationStatus", "{ SAAuthorizationStatus.denied } as @Sendable () -> SAAuthorizationStatus", { SAAuthorizationStatus.denied } as @Sendable () -> SAAuthorizationStatus)
        добавить("SafetyKit.SAAuthorizationStatus.hashValue(SAAuthorizationStatus)", "Int", "{ $0.hashValue } as @Sendable (SAAuthorizationStatus) -> Int", { $0.hashValue } as @Sendable (SAAuthorizationStatus) -> Int)
        добавить("SafetyKit.SAAuthorizationStatus.init(rawValue:Int)", "SAAuthorizationStatus?", "{ SAAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> SAAuthorizationStatus?", { SAAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> SAAuthorizationStatus?)
        добавить("SafetyKit.SAAuthorizationStatus.notDetermined()", "SAAuthorizationStatus", "{ SAAuthorizationStatus.notDetermined } as @Sendable () -> SAAuthorizationStatus", { SAAuthorizationStatus.notDetermined } as @Sendable () -> SAAuthorizationStatus)
        добавить("SafetyKit.SACrashDetectionEvent.Response.!=(SACrashDetectionEvent.Response,SACrashDetectionEvent.Response)", "Bool", "{ $0 != $1 } as @Sendable (SACrashDetectionEvent.Response, SACrashDetectionEvent.Response) -> Bool", { $0 != $1 } as @Sendable (SACrashDetectionEvent.Response, SACrashDetectionEvent.Response) -> Bool)
        добавить("SafetyKit.SACrashDetectionEvent.Response.attempted()", "SACrashDetectionEvent.Response", "{ SACrashDetectionEvent.Response.attempted } as @Sendable () -> SACrashDetectionEvent.Response", { SACrashDetectionEvent.Response.attempted } as @Sendable () -> SACrashDetectionEvent.Response)
        добавить("SafetyKit.SACrashDetectionEvent.Response.disabled()", "SACrashDetectionEvent.Response", "{ SACrashDetectionEvent.Response.disabled } as @Sendable () -> SACrashDetectionEvent.Response", { SACrashDetectionEvent.Response.disabled } as @Sendable () -> SACrashDetectionEvent.Response)
        добавить("SafetyKit.SACrashDetectionEvent.Response.hashValue(SACrashDetectionEvent.Response)", "Int", "{ $0.hashValue } as @Sendable (SACrashDetectionEvent.Response) -> Int", { $0.hashValue } as @Sendable (SACrashDetectionEvent.Response) -> Int)
        добавить("SafetyKit.SACrashDetectionEvent.Response.init(rawValue:Int)", "SACrashDetectionEvent.Response?", "{ SACrashDetectionEvent.Response(rawValue: $0) } as @Sendable (Int) -> SACrashDetectionEvent.Response?", { SACrashDetectionEvent.Response(rawValue: $0) } as @Sendable (Int) -> SACrashDetectionEvent.Response?)
        добавить("SafetyKit.SACrashDetectionEvent.date(SACrashDetectionEvent)", "Foundation.Date", "{ $0.date } as @MainActor @Sendable (SACrashDetectionEvent) -> Foundation.Date", { $0.date } as @MainActor @Sendable (SACrashDetectionEvent) -> Foundation.Date, главныйАктор: true)
        добавить("SafetyKit.SACrashDetectionEvent.init(coder:Foundation.NSCoder)", "SACrashDetectionEvent?", "{ SACrashDetectionEvent(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SACrashDetectionEvent?", { SACrashDetectionEvent(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SACrashDetectionEvent?, главныйАктор: true)
        добавить("SafetyKit.SACrashDetectionEvent.response(SACrashDetectionEvent)", "SACrashDetectionEvent.Response", "{ $0.response } as @MainActor @Sendable (SACrashDetectionEvent) -> SACrashDetectionEvent.Response", { $0.response } as @MainActor @Sendable (SACrashDetectionEvent) -> SACrashDetectionEvent.Response, главныйАктор: true)
        добавить("SafetyKit.SACrashDetectionManager.authorizationStatus(SACrashDetectionManager)", "SAAuthorizationStatus", "{ $0.authorizationStatus } as @MainActor @Sendable (SACrashDetectionManager) -> SAAuthorizationStatus", { $0.authorizationStatus } as @MainActor @Sendable (SACrashDetectionManager) -> SAAuthorizationStatus, главныйАктор: true)
        добавить("SafetyKit.SACrashDetectionManager.isAvailable()", "Bool", "{ SACrashDetectionManager.isAvailable } as @Sendable () -> Bool", { SACrashDetectionManager.isAvailable } as @Sendable () -> Bool)
        добавитьОжидание("SafetyKit.SACrashDetectionManager.requestAuthorization(SACrashDetectionManager) async throws", "SAAuthorizationStatus", "{ try await $0.requestAuthorization() } as @MainActor @Sendable (SACrashDetectionManager) async throws -> SAAuthorizationStatus", { try await $0.requestAuthorization() } as @MainActor @Sendable (SACrashDetectionManager) async throws -> SAAuthorizationStatus, главныйАктор: true)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.!=(SAEmergencyResponseManager.VoiceCallStatus,SAEmergencyResponseManager.VoiceCallStatus)", "Bool", "{ $0 != $1 } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus, SAEmergencyResponseManager.VoiceCallStatus) -> Bool", { $0 != $1 } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus, SAEmergencyResponseManager.VoiceCallStatus) -> Bool)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.active()", "SAEmergencyResponseManager.VoiceCallStatus", "{ SAEmergencyResponseManager.VoiceCallStatus.active } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus", { SAEmergencyResponseManager.VoiceCallStatus.active } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.dialing()", "SAEmergencyResponseManager.VoiceCallStatus", "{ SAEmergencyResponseManager.VoiceCallStatus.dialing } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus", { SAEmergencyResponseManager.VoiceCallStatus.dialing } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.disconnected()", "SAEmergencyResponseManager.VoiceCallStatus", "{ SAEmergencyResponseManager.VoiceCallStatus.disconnected } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus", { SAEmergencyResponseManager.VoiceCallStatus.disconnected } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.failed()", "SAEmergencyResponseManager.VoiceCallStatus", "{ SAEmergencyResponseManager.VoiceCallStatus.failed } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus", { SAEmergencyResponseManager.VoiceCallStatus.failed } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.hashValue(SAEmergencyResponseManager.VoiceCallStatus)", "Int", "{ $0.hashValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int", { $0.hashValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.init(rawValue:Int)", "SAEmergencyResponseManager.VoiceCallStatus?", "{ SAEmergencyResponseManager.VoiceCallStatus(rawValue: $0) } as @Sendable (Int) -> SAEmergencyResponseManager.VoiceCallStatus?", { SAEmergencyResponseManager.VoiceCallStatus(rawValue: $0) } as @Sendable (Int) -> SAEmergencyResponseManager.VoiceCallStatus?)
        добавитьОжидание("SafetyKit.SAEmergencyResponseManager.dialVoiceCall(SAEmergencyResponseManager,String) async throws", "Bool", "{ try await $0.dialVoiceCall(toPhoneNumber: $1) } as @MainActor @Sendable (SAEmergencyResponseManager, String) async throws -> Bool", { try await $0.dialVoiceCall(toPhoneNumber: $1) } as @MainActor @Sendable (SAEmergencyResponseManager, String) async throws -> Bool, главныйАктор: true)
        добавить("SafetyKit.SAError.!=(SAError,SAError)", "Bool", "{ $0 != $1 } as @Sendable (SAError, SAError) -> Bool", { $0 != $1 } as @Sendable (SAError, SAError) -> Bool)
        добавить("SafetyKit.SAError.==(SAError,SAError)", "Bool", "{ $0 == $1 } as @Sendable (SAError, SAError) -> Bool", { $0 == $1 } as @Sendable (SAError, SAError) -> Bool)
        добавить("SafetyKit.SAError.Code.!=(SAError.Code,SAError.Code)", "Bool", "{ $0 != $1 } as @Sendable (SAError.Code, SAError.Code) -> Bool", { $0 != $1 } as @Sendable (SAError.Code, SAError.Code) -> Bool)
        добавить("SafetyKit.SAError.Code.hashValue(SAError.Code)", "Int", "{ $0.hashValue } as @Sendable (SAError.Code) -> Int", { $0.hashValue } as @Sendable (SAError.Code) -> Int)
        добавить("SafetyKit.SAError.Code.init(rawValue:Int)", "SAError.Code?", "{ SAError.Code(rawValue: $0) } as @Sendable (Int) -> SAError.Code?", { SAError.Code(rawValue: $0) } as @Sendable (Int) -> SAError.Code?)
        добавить("SafetyKit.SAError.Code.invalidArgument()", "SAError.Code", "{ SAError.Code.invalidArgument } as @Sendable () -> SAError.Code", { SAError.Code.invalidArgument } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.Code.notAllowed()", "SAError.Code", "{ SAError.Code.notAllowed } as @Sendable () -> SAError.Code", { SAError.Code.notAllowed } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.Code.notAuthorized()", "SAError.Code", "{ SAError.Code.notAuthorized } as @Sendable () -> SAError.Code", { SAError.Code.notAuthorized } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.Code.operationFailed()", "SAError.Code", "{ SAError.Code.operationFailed } as @Sendable () -> SAError.Code", { SAError.Code.operationFailed } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.errorCode(SAError)", "Int", "{ $0.errorCode } as @Sendable (SAError) -> Int", { $0.errorCode } as @Sendable (SAError) -> Int)
        добавить("SafetyKit.SAError.errorDomain()", "String", "{ SAError.errorDomain } as @Sendable () -> String", { SAError.errorDomain } as @Sendable () -> String)
        добавить("SafetyKit.SAError.hashValue(SAError)", "Int", "{ $0.hashValue } as @Sendable (SAError) -> Int", { $0.hashValue } as @Sendable (SAError) -> Int)
        добавить("SafetyKit.SAError.invalidArgument()", "SAError.Code", "{ SAError.invalidArgument } as @Sendable () -> SAError.Code", { SAError.invalidArgument } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.localizedDescription(SAError)", "String", "{ $0.localizedDescription } as @Sendable (SAError) -> String", { $0.localizedDescription } as @Sendable (SAError) -> String)
        добавить("SafetyKit.SAError.notAllowed()", "SAError.Code", "{ SAError.notAllowed } as @Sendable () -> SAError.Code", { SAError.notAllowed } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.notAuthorized()", "SAError.Code", "{ SAError.notAuthorized } as @Sendable () -> SAError.Code", { SAError.notAuthorized } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAError.operationFailed()", "SAError.Code", "{ SAError.operationFailed } as @Sendable () -> SAError.Code", { SAError.operationFailed } as @Sendable () -> SAError.Code)
        добавить("SafetyKit.SAErrorDomain() get", "String", "{ SafetyKit.SAErrorDomain } as @Sendable () -> String", { SafetyKit.SAErrorDomain } as @Sendable () -> String)
    }
}
#endif
