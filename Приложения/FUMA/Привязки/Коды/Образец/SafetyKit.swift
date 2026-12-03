// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SafetyKit

@MainActor func примерSafetyKit(_ числа: inout [String: String]) {
    числа["SafetyKit.SAAuthorizationStatus.init(rawValue:Int)"] = String(SAAuthorizationStatus.authorized.rawValue as Int)
    числа["SafetyKit.SACrashDetectionEvent.Response.init(rawValue:Int)"] = String(SACrashDetectionEvent.Response.attempted.rawValue as Int)
    числа["SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.init(rawValue:Int)"] = String(SAEmergencyResponseManager.VoiceCallStatus.active.rawValue as Int)
    числа["SafetyKit.SAError.Code.init(rawValue:Int)"] = String(SAError.Code.invalidArgument.rawValue as Int)
}
