// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SafetyKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSafetyKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SafetyKit.SAAuthorizationStatus.rawValue(SAAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (SAAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (SAAuthorizationStatus) -> Int)
        добавить("SafetyKit.SACrashDetectionEvent.Response.rawValue(SACrashDetectionEvent.Response)", "Int", "{ $0.rawValue } as @Sendable (SACrashDetectionEvent.Response) -> Int", { $0.rawValue } as @Sendable (SACrashDetectionEvent.Response) -> Int)
        добавить("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.rawValue(SAEmergencyResponseManager.VoiceCallStatus)", "Int", "{ $0.rawValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int", { $0.rawValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int)
        добавить("SafetyKit.SAError.Code.rawValue(SAError.Code)", "Int", "{ $0.rawValue } as @Sendable (SAError.Code) -> Int", { $0.rawValue } as @Sendable (SAError.Code) -> Int)
    }
}
#endif
