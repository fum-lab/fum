// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LiveCommunicationKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б595a2a57996cce93fdc51bc4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LiveCommunicationKit.LiveAssistance.containerAppLaunchActivityType()", "String", "{ LiveAssistance.containerAppLaunchActivityType } as @Sendable () -> String", { LiveAssistance.containerAppLaunchActivityType } as @Sendable () -> String)
        добавить("LiveCommunicationKit.LiveAssistance.containerAppLaunchReasonKey()", "String", "{ LiveAssistance.containerAppLaunchReasonKey } as @Sendable () -> String", { LiveAssistance.containerAppLaunchReasonKey } as @Sendable () -> String)
        добавить("LiveCommunicationKit.LiveAssistance.containerAppLaunchRequestIDKey()", "String", "{ LiveAssistance.containerAppLaunchRequestIDKey } as @Sendable () -> String", { LiveAssistance.containerAppLaunchRequestIDKey } as @Sendable () -> String)
        добавить("LiveCommunicationKit.LiveAssistance.extensionPointName()", "String", "{ LiveAssistance.extensionPointName } as @Sendable () -> String", { LiveAssistance.extensionPointName } as @Sendable () -> String)
        добавить("LiveCommunicationKit.LiveAssistance.returnToCall(requestID:Foundation.UUID)", "Void", "{ LiveAssistance.returnToCall(requestID: $0) } as @MainActor @Sendable (Foundation.UUID) -> Void", { LiveAssistance.returnToCall(requestID: $0) } as @MainActor @Sendable (Foundation.UUID) -> Void, главныйАктор: true)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.!=(LiveAssistanceLaunchReason,LiveAssistanceLaunchReason)", "Bool", "{ $0 != $1 } as @Sendable (LiveAssistanceLaunchReason, LiveAssistanceLaunchReason) -> Bool", { $0 != $1 } as @Sendable (LiveAssistanceLaunchReason, LiveAssistanceLaunchReason) -> Bool)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.additionalInfo()", "LiveAssistanceLaunchReason", "{ LiveAssistanceLaunchReason.additionalInfo } as @Sendable () -> LiveAssistanceLaunchReason", { LiveAssistanceLaunchReason.additionalInfo } as @Sendable () -> LiveAssistanceLaunchReason)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.hashValue(LiveAssistanceLaunchReason)", "Int", "{ $0.hashValue } as @Sendable (LiveAssistanceLaunchReason) -> Int", { $0.hashValue } as @Sendable (LiveAssistanceLaunchReason) -> Int)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.init(rawValue:String)", "LiveAssistanceLaunchReason?", "{ LiveAssistanceLaunchReason(rawValue: $0) } as @Sendable (String) -> LiveAssistanceLaunchReason?", { LiveAssistanceLaunchReason(rawValue: $0) } as @Sendable (String) -> LiveAssistanceLaunchReason?)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.rawValue(LiveAssistanceLaunchReason)", "String", "{ $0.rawValue } as @Sendable (LiveAssistanceLaunchReason) -> String", { $0.rawValue } as @Sendable (LiveAssistanceLaunchReason) -> String)
        добавить("LiveCommunicationKit.LiveAssistanceLaunchReason.signIn()", "LiveAssistanceLaunchReason", "{ LiveAssistanceLaunchReason.signIn } as @Sendable () -> LiveAssistanceLaunchReason", { LiveAssistanceLaunchReason.signIn } as @Sendable () -> LiveAssistanceLaunchReason)
        добавить("LiveCommunicationKit.LiveAssistanceRequest.Response.proceed()", "LiveAssistanceRequest.Response", "{ LiveAssistanceRequest.Response.proceed } as @Sendable () -> LiveAssistanceRequest.Response", { LiveAssistanceRequest.Response.proceed } as @Sendable () -> LiveAssistanceRequest.Response)
        добавить("LiveCommunicationKit.LiveAssistanceRequest.Response.requiresUserInput(reason:LiveAssistanceLaunchReason)", "LiveAssistanceRequest.Response", "{ LiveAssistanceRequest.Response.requiresUserInput(reason: $0) } as @Sendable (LiveAssistanceLaunchReason) -> LiveAssistanceRequest.Response", { LiveAssistanceRequest.Response.requiresUserInput(reason: $0) } as @Sendable (LiveAssistanceLaunchReason) -> LiveAssistanceRequest.Response)
        добавить("LiveCommunicationKit.LiveAssistanceRequest.id(LiveAssistanceRequest)", "Foundation.UUID", "{ $0.id } as @Sendable (LiveAssistanceRequest) -> Foundation.UUID", { $0.id } as @Sendable (LiveAssistanceRequest) -> Foundation.UUID)
        добавить("LiveCommunicationKit.LiveAssistanceRequest.url(LiveAssistanceRequest)", "Foundation.URL", "{ $0.url } as @Sendable (LiveAssistanceRequest) -> Foundation.URL", { $0.url } as @Sendable (LiveAssistanceRequest) -> Foundation.URL)
        добавить("LiveCommunicationKit.LiveAssistanceRequestError.cannotFulfill(message:String?)", "LiveAssistanceRequestError", "{ LiveAssistanceRequestError.cannotFulfill(message: $0) } as @Sendable (String?) -> LiveAssistanceRequestError", { LiveAssistanceRequestError.cannotFulfill(message: $0) } as @Sendable (String?) -> LiveAssistanceRequestError)
        добавить("LiveCommunicationKit.LiveAssistanceRequestError.localizedDescription(LiveAssistanceRequestError)", "String", "{ $0.localizedDescription } as @Sendable (LiveAssistanceRequestError) -> String", { $0.localizedDescription } as @Sendable (LiveAssistanceRequestError) -> String)
        добавить("LiveCommunicationKit.LiveAssistanceRequestError.unknown(message:String)", "LiveAssistanceRequestError", "{ LiveAssistanceRequestError.unknown(message: $0) } as @Sendable (String) -> LiveAssistanceRequestError", { LiveAssistanceRequestError.unknown(message: $0) } as @Sendable (String) -> LiveAssistanceRequestError)
    }
}
#endif
