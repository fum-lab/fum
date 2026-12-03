// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import StoreKit
import SwiftUI

@MainActor func примерStoreKit(_ значения: inout [String: String]) {
    значения["StoreKit.AppStore.Environment.init(rawValue:String)"] = String(AppStore.Environment.production.rawValue as String)
    значения["StoreKit.AppStore.Platform.init(rawValue:String)"] = String(AppStore.Platform.iOS.rawValue as String)
    значения["StoreKit.AppTransaction.StoreType.init(rawValue:String)"] = String(AppTransaction.StoreType.consumer.rawValue as String)
    значения["StoreKit.ExternalPurchaseCustomLink.TokenType.init(rawValue:String)"] = String(ExternalPurchaseCustomLink.TokenType.outOfApp.rawValue as String)
    значения["StoreKit.Product.ProductType.init(rawValue:String)"] = String(Product.ProductType.autoRenewable.rawValue as String)
    значения["StoreKit.Product.SubscriptionInfo.BillingPlanType.init(rawValue:String)"] = String(Product.SubscriptionInfo.BillingPlanType.monthly.rawValue as String)
    значения["StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.init(rawValue:String)"] = String(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.alreadyConsented.rawValue as String)
    значения["StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.init(rawValue:String)"] = String(Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.accepted.rawValue as String)
    значения["StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.init(rawValue:Int)"] = String(Product.SubscriptionInfo.RenewalInfo.ExpirationReason.autoRenewDisabled.rawValue as Int)
    значения["StoreKit.Product.SubscriptionInfo.RenewalState.init(rawValue:Int)"] = String(Product.SubscriptionInfo.RenewalState.expired.rawValue as Int)
    значения["StoreKit.Product.SubscriptionOffer.OfferType.init(rawValue:String)"] = String(Product.SubscriptionOffer.OfferType.introductory.rawValue as String)
    значения["StoreKit.Product.SubscriptionOffer.PaymentMode.init(rawValue:String)"] = String(Product.SubscriptionOffer.PaymentMode.freeTrial.rawValue as String)
    значения["StoreKit.Product.SubscriptionRelationship.init(rawValue:Int)"] = String(Product.SubscriptionRelationship.all.rawValue as Int)
    значения["StoreKit.SKCloudServiceSetupAction.init(rawValue:String)"] = подобрать { (n: String) -> String? in SKCloudServiceSetupAction(rawValue: n).rawValue }
    значения["StoreKit.SKCloudServiceSetupMessageIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in SKCloudServiceSetupMessageIdentifier(rawValue: n).rawValue }
    значения["StoreKit.SKCloudServiceSetupOptionsKey.init(rawValue:String)"] = подобрать { (n: String) -> String? in SKCloudServiceSetupOptionsKey(rawValue: n).rawValue }
    значения["StoreKit.SKError.Code.init(rawValue:Int)"] = String(SKError.Code.clientInvalid.rawValue as Int)
    значения["StoreKit.Transaction.AdditionalTransactionReason.init(rawValue:String)"] = String(Transaction.AdditionalTransactionReason.seatAddition.rawValue as String)
    значения["StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.init(rawValue:String)"] = String(Transaction.AdvancedCommerceInfo.Offer.Reason.acquisition.rawValue as String)
    значения["StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.init(rawValue:String)"] = String(Transaction.AdvancedCommerceInfo.Refund.Reason.legal.rawValue as String)
    значения["StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.init(rawValue:String)"] = String(Transaction.AdvancedCommerceInfo.Refund.RefundType.custom.rawValue as String)
    значения["StoreKit.Transaction.MultiSeatInfo.InvitationManagement.init(rawValue:String)"] = String(Transaction.MultiSeatInfo.InvitationManagement.apple.rawValue as String)
    значения["StoreKit.Transaction.Offer.PaymentMode.init(rawValue:String)"] = String(Transaction.Offer.PaymentMode.freeTrial.rawValue as String)
    значения["StoreKit.Transaction.OfferType.init(rawValue:Int)"] = String(Transaction.OfferType.code.rawValue as Int)
    значения["StoreKit.Transaction.OwnershipType.init(rawValue:String)"] = String(Transaction.OwnershipType.familyShared.rawValue as String)
    значения["StoreKit.Transaction.Reason.init(rawValue:String)"] = String(Transaction.Reason.purchase.rawValue as String)
    значения["StoreKit.Transaction.RevocationReason.init(rawValue:Int)"] = String(Transaction.RevocationReason.developerIssue.rawValue as Int)
    значения["StoreKit.Transaction.RevocationType.init(rawValue:String)"] = String(Transaction.RevocationType.familyRevocation.rawValue as String)
}
