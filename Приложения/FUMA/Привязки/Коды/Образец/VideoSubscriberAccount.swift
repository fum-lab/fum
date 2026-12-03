// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import VideoSubscriberAccount

@MainActor func примерVideoSubscriberAccount(_ значения: inout [String: String]) {
    значения["VideoSubscriberAccount.VSAccountAccessStatus.init(rawValue:Int)"] = String(VSAccountAccessStatus.denied.rawValue as Int)
    значения["VideoSubscriberAccount.VSAccountProviderAuthenticationScheme.init(rawValue:String)"] = String(VSAccountProviderAuthenticationScheme.api.rawValue as String)
    значения["VideoSubscriberAccount.VSCheckAccessOption.init(rawValue:String)"] = String(VSCheckAccessOption.prompt.rawValue as String)
    значения["VideoSubscriberAccount.VSError.Code.init(rawValue:Int)"] = String(VSError.Code.accessNotGranted.rawValue as Int)
    значения["VideoSubscriberAccount.VSSubscriptionAccessLevel.init(rawValue:Int)"] = String(VSSubscriptionAccessLevel.freeWithAccount.rawValue as Int)
    значения["VideoSubscriberAccount.VSUserAccount.AccountType.init(rawValue:Int)"] = String(VSUserAccount.AccountType.free.rawValue as Int)
    значения["VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.init(rawValue:Int)"] = String(VSUserAccount.OriginatingDeviceCategory.mobile.rawValue as Int)
    значения["VideoSubscriberAccount.VSUserAccountManager.QueryOptions.init(rawValue:Int)"] = String(VSUserAccountManager.QueryOptions.allDevices.rawValue as Int)
}
