// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import StoreKit
import SwiftUI

@MainActor func примерStoreKit(_ числа: inout [String: String]) {
    числа["StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.init(rawValue:Int)"] = String(Product.SubscriptionInfo.RenewalInfo.ExpirationReason.autoRenewDisabled.rawValue as Int)
    числа["StoreKit.Product.SubscriptionInfo.RenewalState.init(rawValue:Int)"] = String(Product.SubscriptionInfo.RenewalState.expired.rawValue as Int)
    числа["StoreKit.Product.SubscriptionRelationship.init(rawValue:Int)"] = String(Product.SubscriptionRelationship.all.rawValue as Int)
    числа["StoreKit.SKError.Code.init(rawValue:Int)"] = String(SKError.Code.clientInvalid.rawValue as Int)
    числа["StoreKit.Transaction.OfferType.init(rawValue:Int)"] = String(Transaction.OfferType.code.rawValue as Int)
    числа["StoreKit.Transaction.RevocationReason.init(rawValue:Int)"] = String(Transaction.RevocationReason.developerIssue.rawValue as Int)
}
