// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import VideoSubscriberAccount

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9f606de7df0417941381bd7e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoSubscriberAccount.VSSubscription.accessLevel(VSSubscription)", "VSSubscriptionAccessLevel", "{ $0.accessLevel } as @MainActor @Sendable (VSSubscription) -> VSSubscriptionAccessLevel", { $0.accessLevel } as @MainActor @Sendable (VSSubscription) -> VSSubscriptionAccessLevel, главныйАктор: true)
        добавитьИзменение("VideoSubscriberAccount.VSSubscription.accessLevel(VSSubscription,VSSubscriptionAccessLevel) set", "Void", "{ $0.accessLevel = $1 } as @MainActor @Sendable (inout VSSubscription, VSSubscriptionAccessLevel) -> Void", { $0.accessLevel = $1 } as @MainActor @Sendable (inout VSSubscription, VSSubscriptionAccessLevel) -> Void, главныйАктор: true)
        добавить("VideoSubscriberAccount.VSSubscription.billingIdentifier(VSSubscription)", "String?", "{ $0.billingIdentifier } as @MainActor @Sendable (VSSubscription) -> String?", { $0.billingIdentifier } as @MainActor @Sendable (VSSubscription) -> String?, главныйАктор: true)
        добавитьИзменение("VideoSubscriberAccount.VSSubscription.billingIdentifier(VSSubscription,String?) set", "Void", "{ $0.billingIdentifier = $1 } as @MainActor @Sendable (inout VSSubscription, String?) -> Void", { $0.billingIdentifier = $1 } as @MainActor @Sendable (inout VSSubscription, String?) -> Void, главныйАктор: true)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.!=(VSSubscriptionAccessLevel,VSSubscriptionAccessLevel)", "Bool", "{ $0 != $1 } as @Sendable (VSSubscriptionAccessLevel, VSSubscriptionAccessLevel) -> Bool", { $0 != $1 } as @Sendable (VSSubscriptionAccessLevel, VSSubscriptionAccessLevel) -> Bool)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.freeWithAccount()", "VSSubscriptionAccessLevel", "{ VSSubscriptionAccessLevel.freeWithAccount } as @Sendable () -> VSSubscriptionAccessLevel", { VSSubscriptionAccessLevel.freeWithAccount } as @Sendable () -> VSSubscriptionAccessLevel)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.hashValue(VSSubscriptionAccessLevel)", "Int", "{ $0.hashValue } as @Sendable (VSSubscriptionAccessLevel) -> Int", { $0.hashValue } as @Sendable (VSSubscriptionAccessLevel) -> Int)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.init(rawValue:Int)", "VSSubscriptionAccessLevel?", "{ VSSubscriptionAccessLevel(rawValue: $0) } as @Sendable (Int) -> VSSubscriptionAccessLevel?", { VSSubscriptionAccessLevel(rawValue: $0) } as @Sendable (Int) -> VSSubscriptionAccessLevel?)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.paid()", "VSSubscriptionAccessLevel", "{ VSSubscriptionAccessLevel.paid } as @Sendable () -> VSSubscriptionAccessLevel", { VSSubscriptionAccessLevel.paid } as @Sendable () -> VSSubscriptionAccessLevel)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.unknown()", "VSSubscriptionAccessLevel", "{ VSSubscriptionAccessLevel.unknown } as @Sendable () -> VSSubscriptionAccessLevel", { VSSubscriptionAccessLevel.unknown } as @Sendable () -> VSSubscriptionAccessLevel)
        добавить("VideoSubscriberAccount.VSSubscriptionRegistrationCenter.default()", "VSSubscriptionRegistrationCenter", "{ VSSubscriptionRegistrationCenter.`default`() } as @MainActor @Sendable () -> VSSubscriptionRegistrationCenter", { VSSubscriptionRegistrationCenter.`default`() } as @MainActor @Sendable () -> VSSubscriptionRegistrationCenter, главныйАктор: true)
        добавить("VideoSubscriberAccount.VSSubscriptionRegistrationCenter.setCurrentSubscription(VSSubscriptionRegistrationCenter,VSSubscription?)", "Void", "{ $0.setCurrentSubscription($1) } as @MainActor @Sendable (VSSubscriptionRegistrationCenter, VSSubscription?) -> Void", { $0.setCurrentSubscription($1) } as @MainActor @Sendable (VSSubscriptionRegistrationCenter, VSSubscription?) -> Void, главныйАктор: true)
    }
}
#endif
