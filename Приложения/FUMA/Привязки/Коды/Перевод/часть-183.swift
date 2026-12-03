// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import StoreKit
@MainActor func часть18117(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Environment.production()", { AppStore.Environment.production } as @Sendable () -> AppStore.Environment)
    } else {
        try обработать("StoreKit.AppStore.Environment.production()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Environment.rawValue(AppStore.Environment)", { $0.rawValue } as @Sendable (AppStore.Environment) -> String)
    } else {
        try обработать("StoreKit.AppStore.Environment.rawValue(AppStore.Environment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18120(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Environment.init(rawValue:String)", { AppStore.Environment(rawValue: $0) } as @Sendable (String) -> AppStore.Environment)
    } else {
        try обработать("StoreKit.AppStore.Environment.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Environment.rawValue(AppStore.Environment)", { $0.rawValue } as @Sendable (AppStore.Environment) -> String)
    } else {
        try обработать("StoreKit.AppStore.Environment.rawValue(AppStore.Environment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18123(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Platform.iOS()", { AppStore.Platform.iOS } as @Sendable () -> AppStore.Platform)
    } else {
        try обработать("StoreKit.AppStore.Platform.iOS()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Platform.rawValue(AppStore.Platform)", { $0.rawValue } as @Sendable (AppStore.Platform) -> String)
    } else {
        try обработать("StoreKit.AppStore.Platform.rawValue(AppStore.Platform)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18126(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Platform.init(rawValue:String)", { AppStore.Platform(rawValue: $0) } as @Sendable (String) -> AppStore.Platform)
    } else {
        try обработать("StoreKit.AppStore.Platform.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppStore.Platform.rawValue(AppStore.Platform)", { $0.rawValue } as @Sendable (AppStore.Platform) -> String)
    } else {
        try обработать("StoreKit.AppStore.Platform.rawValue(AppStore.Platform)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18129(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppTransaction.StoreType.consumer()", { AppTransaction.StoreType.consumer } as @Sendable () -> AppTransaction.StoreType)
    } else {
        try обработать("StoreKit.AppTransaction.StoreType.consumer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppTransaction.StoreType.rawValue(AppTransaction.StoreType)", { $0.rawValue } as @Sendable (AppTransaction.StoreType) -> String)
    } else {
        try обработать("StoreKit.AppTransaction.StoreType.rawValue(AppTransaction.StoreType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18132(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppTransaction.StoreType.init(rawValue:String)", { AppTransaction.StoreType(rawValue: $0) } as @Sendable (String) -> AppTransaction.StoreType)
    } else {
        try обработать("StoreKit.AppTransaction.StoreType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.AppTransaction.StoreType.rawValue(AppTransaction.StoreType)", { $0.rawValue } as @Sendable (AppTransaction.StoreType) -> String)
    } else {
        try обработать("StoreKit.AppTransaction.StoreType.rawValue(AppTransaction.StoreType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18135(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.ExternalPurchaseCustomLink.TokenType.outOfApp()", { ExternalPurchaseCustomLink.TokenType.outOfApp } as @Sendable () -> ExternalPurchaseCustomLink.TokenType)
    } else {
        try обработать("StoreKit.ExternalPurchaseCustomLink.TokenType.outOfApp()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.ExternalPurchaseCustomLink.TokenType.rawValue(ExternalPurchaseCustomLink.TokenType)", { $0.rawValue } as @Sendable (ExternalPurchaseCustomLink.TokenType) -> String)
    } else {
        try обработать("StoreKit.ExternalPurchaseCustomLink.TokenType.rawValue(ExternalPurchaseCustomLink.TokenType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18138(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.ExternalPurchaseCustomLink.TokenType.init(rawValue:String)", { ExternalPurchaseCustomLink.TokenType(rawValue: $0) } as @Sendable (String) -> ExternalPurchaseCustomLink.TokenType)
    } else {
        try обработать("StoreKit.ExternalPurchaseCustomLink.TokenType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.ExternalPurchaseCustomLink.TokenType.rawValue(ExternalPurchaseCustomLink.TokenType)", { $0.rawValue } as @Sendable (ExternalPurchaseCustomLink.TokenType) -> String)
    } else {
        try обработать("StoreKit.ExternalPurchaseCustomLink.TokenType.rawValue(ExternalPurchaseCustomLink.TokenType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18141(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.ProductType.autoRenewable()", { Product.ProductType.autoRenewable } as @Sendable () -> Product.ProductType)
    } else {
        try обработать("StoreKit.Product.ProductType.autoRenewable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.ProductType.rawValue(Product.ProductType)", { $0.rawValue } as @Sendable (Product.ProductType) -> String)
    } else {
        try обработать("StoreKit.Product.ProductType.rawValue(Product.ProductType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18144(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.ProductType.init(rawValue:String)", { Product.ProductType(rawValue: $0) } as @Sendable (String) -> Product.ProductType)
    } else {
        try обработать("StoreKit.Product.ProductType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.ProductType.rawValue(Product.ProductType)", { $0.rawValue } as @Sendable (Product.ProductType) -> String)
    } else {
        try обработать("StoreKit.Product.ProductType.rawValue(Product.ProductType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18147(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.BillingPlanType.monthly()", { Product.SubscriptionInfo.BillingPlanType.monthly } as @Sendable () -> Product.SubscriptionInfo.BillingPlanType)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.BillingPlanType.monthly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.BillingPlanType.rawValue(Product.SubscriptionInfo.BillingPlanType)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.BillingPlanType) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.BillingPlanType.rawValue(Product.SubscriptionInfo.BillingPlanType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18150(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.BillingPlanType.init(rawValue:String)", { Product.SubscriptionInfo.BillingPlanType(rawValue: $0) } as @Sendable (String) -> Product.SubscriptionInfo.BillingPlanType)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.BillingPlanType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.BillingPlanType.rawValue(Product.SubscriptionInfo.BillingPlanType)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.BillingPlanType) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.BillingPlanType.rawValue(Product.SubscriptionInfo.BillingPlanType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18153(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.alreadyConsented()", { Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.alreadyConsented } as @Sendable () -> Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.alreadyConsented()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.rawValue(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.rawValue(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18156(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.init(rawValue:String)", { Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason(rawValue: $0) } as @Sendable (String) -> Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.rawValue(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.rawValue(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18159(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.accepted()", { Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.accepted } as @Sendable () -> Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.accepted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.rawValue(Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.rawValue(Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18162(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.init(rawValue:String)", { Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status(rawValue: $0) } as @Sendable (String) -> Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.rawValue(Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status.rawValue(Product.SubscriptionInfo.RenewalInfo.AdvancedCommerceInfo.Item.PriceIncreaseInfo.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18165(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.autoRenewDisabled()", { Product.SubscriptionInfo.RenewalInfo.ExpirationReason.autoRenewDisabled } as @Sendable () -> Product.SubscriptionInfo.RenewalInfo.ExpirationReason)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.autoRenewDisabled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.rawValue(Product.SubscriptionInfo.RenewalInfo.ExpirationReason)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalInfo.ExpirationReason) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.rawValue(Product.SubscriptionInfo.RenewalInfo.ExpirationReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18168(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.init(rawValue:Int)", { Product.SubscriptionInfo.RenewalInfo.ExpirationReason(rawValue: $0) } as @Sendable (Int) -> Product.SubscriptionInfo.RenewalInfo.ExpirationReason)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.rawValue(Product.SubscriptionInfo.RenewalInfo.ExpirationReason)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalInfo.ExpirationReason) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalInfo.ExpirationReason.rawValue(Product.SubscriptionInfo.RenewalInfo.ExpirationReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18171(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalState.expired()", { Product.SubscriptionInfo.RenewalState.expired } as @Sendable () -> Product.SubscriptionInfo.RenewalState)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalState.expired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalState.rawValue(Product.SubscriptionInfo.RenewalState)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalState) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalState.rawValue(Product.SubscriptionInfo.RenewalState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18174(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalState.init(rawValue:Int)", { Product.SubscriptionInfo.RenewalState(rawValue: $0) } as @Sendable (Int) -> Product.SubscriptionInfo.RenewalState)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionInfo.RenewalState.rawValue(Product.SubscriptionInfo.RenewalState)", { $0.rawValue } as @Sendable (Product.SubscriptionInfo.RenewalState) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionInfo.RenewalState.rawValue(Product.SubscriptionInfo.RenewalState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18177(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.OfferType.introductory()", { Product.SubscriptionOffer.OfferType.introductory } as @Sendable () -> Product.SubscriptionOffer.OfferType)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.OfferType.introductory()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.OfferType.rawValue(Product.SubscriptionOffer.OfferType)", { $0.rawValue } as @Sendable (Product.SubscriptionOffer.OfferType) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.OfferType.rawValue(Product.SubscriptionOffer.OfferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18180(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.OfferType.init(rawValue:String)", { Product.SubscriptionOffer.OfferType(rawValue: $0) } as @Sendable (String) -> Product.SubscriptionOffer.OfferType)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.OfferType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.OfferType.rawValue(Product.SubscriptionOffer.OfferType)", { $0.rawValue } as @Sendable (Product.SubscriptionOffer.OfferType) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.OfferType.rawValue(Product.SubscriptionOffer.OfferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18183(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.PaymentMode.freeTrial()", { Product.SubscriptionOffer.PaymentMode.freeTrial } as @Sendable () -> Product.SubscriptionOffer.PaymentMode)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.PaymentMode.freeTrial()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.PaymentMode.rawValue(Product.SubscriptionOffer.PaymentMode)", { $0.rawValue } as @Sendable (Product.SubscriptionOffer.PaymentMode) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.PaymentMode.rawValue(Product.SubscriptionOffer.PaymentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18186(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.PaymentMode.init(rawValue:String)", { Product.SubscriptionOffer.PaymentMode(rawValue: $0) } as @Sendable (String) -> Product.SubscriptionOffer.PaymentMode)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.PaymentMode.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionOffer.PaymentMode.rawValue(Product.SubscriptionOffer.PaymentMode)", { $0.rawValue } as @Sendable (Product.SubscriptionOffer.PaymentMode) -> String)
    } else {
        try обработать("StoreKit.Product.SubscriptionOffer.PaymentMode.rawValue(Product.SubscriptionOffer.PaymentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18195(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupAction.init(rawValue:String)", { SKCloudServiceSetupAction(rawValue: $0) } as @Sendable (String) -> SKCloudServiceSetupAction)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupAction.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupAction.rawValue(SKCloudServiceSetupAction)", { $0.rawValue } as @Sendable (SKCloudServiceSetupAction) -> String)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupAction.rawValue(SKCloudServiceSetupAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18198(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupMessageIdentifier.init(rawValue:String)", { SKCloudServiceSetupMessageIdentifier(rawValue: $0) } as @Sendable (String) -> SKCloudServiceSetupMessageIdentifier)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupMessageIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupMessageIdentifier.rawValue(SKCloudServiceSetupMessageIdentifier)", { $0.rawValue } as @Sendable (SKCloudServiceSetupMessageIdentifier) -> String)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupMessageIdentifier.rawValue(SKCloudServiceSetupMessageIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18201(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupOptionsKey.init(rawValue:String)", { SKCloudServiceSetupOptionsKey(rawValue: $0) } as @Sendable (String) -> SKCloudServiceSetupOptionsKey)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupOptionsKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKCloudServiceSetupOptionsKey.rawValue(SKCloudServiceSetupOptionsKey)", { $0.rawValue } as @Sendable (SKCloudServiceSetupOptionsKey) -> String)
    } else {
        try обработать("StoreKit.SKCloudServiceSetupOptionsKey.rawValue(SKCloudServiceSetupOptionsKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18204(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.clientInvalid()", { SKError.Code.clientInvalid } as @Sendable () -> SKError.Code)
    } else {
        try обработать("StoreKit.SKError.Code.clientInvalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.rawValue(SKError.Code)", { $0.rawValue } as @Sendable (SKError.Code) -> Int)
    } else {
        try обработать("StoreKit.SKError.Code.rawValue(SKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18207(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.init(rawValue:Int)", { SKError.Code(rawValue: $0) } as @Sendable (Int) -> SKError.Code?)
    } else {
        try обработать("StoreKit.SKError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.rawValue(SKError.Code)", { $0.rawValue } as @Sendable (SKError.Code) -> Int)
    } else {
        try обработать("StoreKit.SKError.Code.rawValue(SKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18210(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdditionalTransactionReason.seatAddition()", { Transaction.AdditionalTransactionReason.seatAddition } as @Sendable () -> Transaction.AdditionalTransactionReason)
    } else {
        try обработать("StoreKit.Transaction.AdditionalTransactionReason.seatAddition()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdditionalTransactionReason.rawValue(Transaction.AdditionalTransactionReason)", { $0.rawValue } as @Sendable (Transaction.AdditionalTransactionReason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdditionalTransactionReason.rawValue(Transaction.AdditionalTransactionReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18213(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdditionalTransactionReason.init(rawValue:String)", { Transaction.AdditionalTransactionReason(rawValue: $0) } as @Sendable (String) -> Transaction.AdditionalTransactionReason)
    } else {
        try обработать("StoreKit.Transaction.AdditionalTransactionReason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdditionalTransactionReason.rawValue(Transaction.AdditionalTransactionReason)", { $0.rawValue } as @Sendable (Transaction.AdditionalTransactionReason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdditionalTransactionReason.rawValue(Transaction.AdditionalTransactionReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18216(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.acquisition()", { Transaction.AdvancedCommerceInfo.Offer.Reason.acquisition } as @Sendable () -> Transaction.AdvancedCommerceInfo.Offer.Reason)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.acquisition()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.rawValue(Transaction.AdvancedCommerceInfo.Offer.Reason)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Offer.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.rawValue(Transaction.AdvancedCommerceInfo.Offer.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18219(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.init(rawValue:String)", { Transaction.AdvancedCommerceInfo.Offer.Reason(rawValue: $0) } as @Sendable (String) -> Transaction.AdvancedCommerceInfo.Offer.Reason)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.rawValue(Transaction.AdvancedCommerceInfo.Offer.Reason)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Offer.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Offer.Reason.rawValue(Transaction.AdvancedCommerceInfo.Offer.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18222(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.legal()", { Transaction.AdvancedCommerceInfo.Refund.Reason.legal } as @Sendable () -> Transaction.AdvancedCommerceInfo.Refund.Reason)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.legal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.rawValue(Transaction.AdvancedCommerceInfo.Refund.Reason)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Refund.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.rawValue(Transaction.AdvancedCommerceInfo.Refund.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18225(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.init(rawValue:String)", { Transaction.AdvancedCommerceInfo.Refund.Reason(rawValue: $0) } as @Sendable (String) -> Transaction.AdvancedCommerceInfo.Refund.Reason)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.rawValue(Transaction.AdvancedCommerceInfo.Refund.Reason)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Refund.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.Reason.rawValue(Transaction.AdvancedCommerceInfo.Refund.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18228(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.custom()", { Transaction.AdvancedCommerceInfo.Refund.RefundType.custom } as @Sendable () -> Transaction.AdvancedCommerceInfo.Refund.RefundType)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.custom()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.rawValue(Transaction.AdvancedCommerceInfo.Refund.RefundType)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Refund.RefundType) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.rawValue(Transaction.AdvancedCommerceInfo.Refund.RefundType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18231(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.init(rawValue:String)", { Transaction.AdvancedCommerceInfo.Refund.RefundType(rawValue: $0) } as @Sendable (String) -> Transaction.AdvancedCommerceInfo.Refund.RefundType)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.rawValue(Transaction.AdvancedCommerceInfo.Refund.RefundType)", { $0.rawValue } as @Sendable (Transaction.AdvancedCommerceInfo.Refund.RefundType) -> String)
    } else {
        try обработать("StoreKit.Transaction.AdvancedCommerceInfo.Refund.RefundType.rawValue(Transaction.AdvancedCommerceInfo.Refund.RefundType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18234(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.MultiSeatInfo.InvitationManagement.apple()", { Transaction.MultiSeatInfo.InvitationManagement.apple } as @Sendable () -> Transaction.MultiSeatInfo.InvitationManagement)
    } else {
        try обработать("StoreKit.Transaction.MultiSeatInfo.InvitationManagement.apple()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.MultiSeatInfo.InvitationManagement.rawValue(Transaction.MultiSeatInfo.InvitationManagement)", { $0.rawValue } as @Sendable (Transaction.MultiSeatInfo.InvitationManagement) -> String)
    } else {
        try обработать("StoreKit.Transaction.MultiSeatInfo.InvitationManagement.rawValue(Transaction.MultiSeatInfo.InvitationManagement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18237(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.MultiSeatInfo.InvitationManagement.init(rawValue:String)", { Transaction.MultiSeatInfo.InvitationManagement(rawValue: $0) } as @Sendable (String) -> Transaction.MultiSeatInfo.InvitationManagement)
    } else {
        try обработать("StoreKit.Transaction.MultiSeatInfo.InvitationManagement.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.MultiSeatInfo.InvitationManagement.rawValue(Transaction.MultiSeatInfo.InvitationManagement)", { $0.rawValue } as @Sendable (Transaction.MultiSeatInfo.InvitationManagement) -> String)
    } else {
        try обработать("StoreKit.Transaction.MultiSeatInfo.InvitationManagement.rawValue(Transaction.MultiSeatInfo.InvitationManagement)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Offer.PaymentMode.freeTrial()", { Transaction.Offer.PaymentMode.freeTrial } as @Sendable () -> Transaction.Offer.PaymentMode)
    } else {
        try обработать("StoreKit.Transaction.Offer.PaymentMode.freeTrial()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Offer.PaymentMode.rawValue(Transaction.Offer.PaymentMode)", { $0.rawValue } as @Sendable (Transaction.Offer.PaymentMode) -> String)
    } else {
        try обработать("StoreKit.Transaction.Offer.PaymentMode.rawValue(Transaction.Offer.PaymentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18243(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Offer.PaymentMode.init(rawValue:String)", { Transaction.Offer.PaymentMode(rawValue: $0) } as @Sendable (String) -> Transaction.Offer.PaymentMode)
    } else {
        try обработать("StoreKit.Transaction.Offer.PaymentMode.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Offer.PaymentMode.rawValue(Transaction.Offer.PaymentMode)", { $0.rawValue } as @Sendable (Transaction.Offer.PaymentMode) -> String)
    } else {
        try обработать("StoreKit.Transaction.Offer.PaymentMode.rawValue(Transaction.Offer.PaymentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18246(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OfferType.code()", { Transaction.OfferType.code } as @Sendable () -> Transaction.OfferType)
    } else {
        try обработать("StoreKit.Transaction.OfferType.code()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OfferType.rawValue(Transaction.OfferType)", { $0.rawValue } as @Sendable (Transaction.OfferType) -> Int)
    } else {
        try обработать("StoreKit.Transaction.OfferType.rawValue(Transaction.OfferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18249(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OfferType.init(rawValue:Int)", { Transaction.OfferType(rawValue: $0) } as @Sendable (Int) -> Transaction.OfferType)
    } else {
        try обработать("StoreKit.Transaction.OfferType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OfferType.rawValue(Transaction.OfferType)", { $0.rawValue } as @Sendable (Transaction.OfferType) -> Int)
    } else {
        try обработать("StoreKit.Transaction.OfferType.rawValue(Transaction.OfferType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18252(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OwnershipType.familyShared()", { Transaction.OwnershipType.familyShared } as @Sendable () -> Transaction.OwnershipType)
    } else {
        try обработать("StoreKit.Transaction.OwnershipType.familyShared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OwnershipType.rawValue(Transaction.OwnershipType)", { $0.rawValue } as @Sendable (Transaction.OwnershipType) -> String)
    } else {
        try обработать("StoreKit.Transaction.OwnershipType.rawValue(Transaction.OwnershipType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18255(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OwnershipType.init(rawValue:String)", { Transaction.OwnershipType(rawValue: $0) } as @Sendable (String) -> Transaction.OwnershipType)
    } else {
        try обработать("StoreKit.Transaction.OwnershipType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.OwnershipType.rawValue(Transaction.OwnershipType)", { $0.rawValue } as @Sendable (Transaction.OwnershipType) -> String)
    } else {
        try обработать("StoreKit.Transaction.OwnershipType.rawValue(Transaction.OwnershipType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18258(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Reason.purchase()", { Transaction.Reason.purchase } as @Sendable () -> Transaction.Reason)
    } else {
        try обработать("StoreKit.Transaction.Reason.purchase()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Reason.rawValue(Transaction.Reason)", { $0.rawValue } as @Sendable (Transaction.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.Reason.rawValue(Transaction.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18261(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Reason.init(rawValue:String)", { Transaction.Reason(rawValue: $0) } as @Sendable (String) -> Transaction.Reason)
    } else {
        try обработать("StoreKit.Transaction.Reason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.Reason.rawValue(Transaction.Reason)", { $0.rawValue } as @Sendable (Transaction.Reason) -> String)
    } else {
        try обработать("StoreKit.Transaction.Reason.rawValue(Transaction.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18264(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationReason.developerIssue()", { Transaction.RevocationReason.developerIssue } as @Sendable () -> Transaction.RevocationReason)
    } else {
        try обработать("StoreKit.Transaction.RevocationReason.developerIssue()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationReason.rawValue(Transaction.RevocationReason)", { $0.rawValue } as @Sendable (Transaction.RevocationReason) -> Int)
    } else {
        try обработать("StoreKit.Transaction.RevocationReason.rawValue(Transaction.RevocationReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18267(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationReason.init(rawValue:Int)", { Transaction.RevocationReason(rawValue: $0) } as @Sendable (Int) -> Transaction.RevocationReason)
    } else {
        try обработать("StoreKit.Transaction.RevocationReason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationReason.rawValue(Transaction.RevocationReason)", { $0.rawValue } as @Sendable (Transaction.RevocationReason) -> Int)
    } else {
        try обработать("StoreKit.Transaction.RevocationReason.rawValue(Transaction.RevocationReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18270(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationType.familyRevocation()", { Transaction.RevocationType.familyRevocation } as @Sendable () -> Transaction.RevocationType)
    } else {
        try обработать("StoreKit.Transaction.RevocationType.familyRevocation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationType.rawValue(Transaction.RevocationType)", { $0.rawValue } as @Sendable (Transaction.RevocationType) -> String)
    } else {
        try обработать("StoreKit.Transaction.RevocationType.rawValue(Transaction.RevocationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18273(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationType.init(rawValue:String)", { Transaction.RevocationType(rawValue: $0) } as @Sendable (String) -> Transaction.RevocationType)
    } else {
        try обработать("StoreKit.Transaction.RevocationType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Transaction.RevocationType.rawValue(Transaction.RevocationType)", { $0.rawValue } as @Sendable (Transaction.RevocationType) -> String)
    } else {
        try обработать("StoreKit.Transaction.RevocationType.rawValue(Transaction.RevocationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
