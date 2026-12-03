// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import StoreKit
import SwiftUI
@MainActor func часть18189(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionRelationship.all()", { Product.SubscriptionRelationship.all } as @MainActor @Sendable () -> Product.SubscriptionRelationship)
    } else {
        try обработать("StoreKit.Product.SubscriptionRelationship.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionRelationship.rawValue(Product.SubscriptionRelationship)", { $0.rawValue } as @MainActor @Sendable (Product.SubscriptionRelationship) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionRelationship.rawValue(Product.SubscriptionRelationship)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionRelationship.init(rawValue:Int)", { Product.SubscriptionRelationship(rawValue: $0) } as @MainActor @Sendable (Int) -> Product.SubscriptionRelationship)
    } else {
        try обработать("StoreKit.Product.SubscriptionRelationship.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.Product.SubscriptionRelationship.rawValue(Product.SubscriptionRelationship)", { $0.rawValue } as @MainActor @Sendable (Product.SubscriptionRelationship) -> Int)
    } else {
        try обработать("StoreKit.Product.SubscriptionRelationship.rawValue(Product.SubscriptionRelationship)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
