// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SafetyKit

@MainActor func примерSafetyKit(_ значения: inout [String: String]) {
    значения["SafetyKit.SAAuthorizationStatus.init(rawValue:Int)"] = String(SAAuthorizationStatus.authorized.rawValue as Int)
    значения["SafetyKit.SACrashDetectionEvent.Response.init(rawValue:Int)"] = String(SACrashDetectionEvent.Response.attempted.rawValue as Int)
    значения["SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.init(rawValue:Int)"] = String(SAEmergencyResponseManager.VoiceCallStatus.active.rawValue as Int)
    значения["SafetyKit.SAError.Code.init(rawValue:Int)"] = String(SAError.Code.invalidArgument.rawValue as Int)
}
