// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import VideoSubscriberAccount

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыVideoSubscriberAccount() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("VideoSubscriberAccount.VSAccountAccessStatus.rawValue(VSAccountAccessStatus)", "Int", "{ $0.rawValue } as @Sendable (VSAccountAccessStatus) -> Int", { $0.rawValue } as @Sendable (VSAccountAccessStatus) -> Int)
        добавить("VideoSubscriberAccount.VSAccountProviderAuthenticationScheme.rawValue(VSAccountProviderAuthenticationScheme)", "String", "{ $0.rawValue } as @Sendable (VSAccountProviderAuthenticationScheme) -> String", { $0.rawValue } as @Sendable (VSAccountProviderAuthenticationScheme) -> String)
        добавить("VideoSubscriberAccount.VSCheckAccessOption.rawValue(VSCheckAccessOption)", "String", "{ $0.rawValue } as @Sendable (VSCheckAccessOption) -> String", { $0.rawValue } as @Sendable (VSCheckAccessOption) -> String)
        добавить("VideoSubscriberAccount.VSError.Code.rawValue(VSError.Code)", "Int", "{ $0.rawValue } as @Sendable (VSError.Code) -> Int", { $0.rawValue } as @Sendable (VSError.Code) -> Int)
        добавить("VideoSubscriberAccount.VSSubscriptionAccessLevel.rawValue(VSSubscriptionAccessLevel)", "Int", "{ $0.rawValue } as @Sendable (VSSubscriptionAccessLevel) -> Int", { $0.rawValue } as @Sendable (VSSubscriptionAccessLevel) -> Int)
        добавить("VideoSubscriberAccount.VSUserAccountManager.QueryOptions.rawValue(VSUserAccountManager.QueryOptions)", "Int", "{ $0.rawValue } as @Sendable (VSUserAccountManager.QueryOptions) -> Int", { $0.rawValue } as @Sendable (VSUserAccountManager.QueryOptions) -> Int)
    }
}
#endif
