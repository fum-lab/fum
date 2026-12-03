// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import VideoSubscriberAccount
@MainActor func часть13080(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSAccountAccessStatus.denied()", { VSAccountAccessStatus.denied } as @Sendable () -> VSAccountAccessStatus)
    } else {
        try обработать("VideoSubscriberAccount.VSAccountAccessStatus.denied()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSAccountAccessStatus.rawValue(VSAccountAccessStatus)", { $0.rawValue } as @Sendable (VSAccountAccessStatus) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSAccountAccessStatus.rawValue(VSAccountAccessStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13083(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSAccountAccessStatus.init(rawValue:Int)", { VSAccountAccessStatus(rawValue: $0) } as @Sendable (Int) -> VSAccountAccessStatus?)
    } else {
        try обработать("VideoSubscriberAccount.VSAccountAccessStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSAccountAccessStatus.rawValue(VSAccountAccessStatus)", { $0.rawValue } as @Sendable (VSAccountAccessStatus) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSAccountAccessStatus.rawValue(VSAccountAccessStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13086(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSError.Code.accessNotGranted()", { VSError.Code.accessNotGranted } as @Sendable () -> VSError.Code)
    } else {
        try обработать("VideoSubscriberAccount.VSError.Code.accessNotGranted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSError.Code.rawValue(VSError.Code)", { $0.rawValue } as @Sendable (VSError.Code) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSError.Code.rawValue(VSError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13089(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSError.Code.init(rawValue:Int)", { VSError.Code(rawValue: $0) } as @Sendable (Int) -> VSError.Code?)
    } else {
        try обработать("VideoSubscriberAccount.VSError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSError.Code.rawValue(VSError.Code)", { $0.rawValue } as @Sendable (VSError.Code) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSError.Code.rawValue(VSError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13092(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSSubscriptionAccessLevel.freeWithAccount()", { VSSubscriptionAccessLevel.freeWithAccount } as @Sendable () -> VSSubscriptionAccessLevel)
    } else {
        try обработать("VideoSubscriberAccount.VSSubscriptionAccessLevel.freeWithAccount()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSSubscriptionAccessLevel.rawValue(VSSubscriptionAccessLevel)", { $0.rawValue } as @Sendable (VSSubscriptionAccessLevel) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSSubscriptionAccessLevel.rawValue(VSSubscriptionAccessLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13095(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSSubscriptionAccessLevel.init(rawValue:Int)", { VSSubscriptionAccessLevel(rawValue: $0) } as @Sendable (Int) -> VSSubscriptionAccessLevel?)
    } else {
        try обработать("VideoSubscriberAccount.VSSubscriptionAccessLevel.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSSubscriptionAccessLevel.rawValue(VSSubscriptionAccessLevel)", { $0.rawValue } as @Sendable (VSSubscriptionAccessLevel) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSSubscriptionAccessLevel.rawValue(VSSubscriptionAccessLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13098(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccountManager.QueryOptions.allDevices()", { VSUserAccountManager.QueryOptions.allDevices } as @Sendable () -> VSUserAccountManager.QueryOptions)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccountManager.QueryOptions.allDevices()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccountManager.QueryOptions.rawValue(VSUserAccountManager.QueryOptions)", { $0.rawValue } as @Sendable (VSUserAccountManager.QueryOptions) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccountManager.QueryOptions.rawValue(VSUserAccountManager.QueryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13101(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccountManager.QueryOptions.init(rawValue:Int)", { VSUserAccountManager.QueryOptions(rawValue: $0) } as @Sendable (Int) -> VSUserAccountManager.QueryOptions)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccountManager.QueryOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccountManager.QueryOptions.rawValue(VSUserAccountManager.QueryOptions)", { $0.rawValue } as @Sendable (VSUserAccountManager.QueryOptions) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccountManager.QueryOptions.rawValue(VSUserAccountManager.QueryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
