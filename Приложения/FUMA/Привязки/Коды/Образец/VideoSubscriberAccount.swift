// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import VideoSubscriberAccount

@MainActor func примерVideoSubscriberAccount(_ числа: inout [String: String]) {
    числа["VideoSubscriberAccount.VSAccountAccessStatus.init(rawValue:Int)"] = String(VSAccountAccessStatus.denied.rawValue as Int)
    числа["VideoSubscriberAccount.VSError.Code.init(rawValue:Int)"] = String(VSError.Code.accessNotGranted.rawValue as Int)
    числа["VideoSubscriberAccount.VSSubscriptionAccessLevel.init(rawValue:Int)"] = String(VSSubscriptionAccessLevel.freeWithAccount.rawValue as Int)
    числа["VideoSubscriberAccount.VSUserAccount.AccountType.init(rawValue:Int)"] = String(VSUserAccount.AccountType.free.rawValue as Int)
    числа["VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.init(rawValue:Int)"] = String(VSUserAccount.OriginatingDeviceCategory.mobile.rawValue as Int)
    числа["VideoSubscriberAccount.VSUserAccountManager.QueryOptions.init(rawValue:Int)"] = String(VSUserAccountManager.QueryOptions.allDevices.rawValue as Int)
}
