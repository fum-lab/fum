// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import VideoSubscriberAccount
@MainActor func часть16365(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16368(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16371(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16374(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16377(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16380(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16383(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.AccountType.free()", { VSUserAccount.AccountType.free } as @Sendable () -> VSUserAccount.AccountType)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.AccountType.free()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.AccountType.rawValue(VSUserAccount.AccountType)", { $0.rawValue } as @Sendable (VSUserAccount.AccountType) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.AccountType.rawValue(VSUserAccount.AccountType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16386(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.AccountType.init(rawValue:Int)", { VSUserAccount.AccountType(rawValue: $0) } as @Sendable (Int) -> VSUserAccount.AccountType?)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.AccountType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.AccountType.rawValue(VSUserAccount.AccountType)", { $0.rawValue } as @Sendable (VSUserAccount.AccountType) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.AccountType.rawValue(VSUserAccount.AccountType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16389(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.mobile()", { VSUserAccount.OriginatingDeviceCategory.mobile } as @Sendable () -> VSUserAccount.OriginatingDeviceCategory)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.mobile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.rawValue(VSUserAccount.OriginatingDeviceCategory)", { $0.rawValue } as @Sendable (VSUserAccount.OriginatingDeviceCategory) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.rawValue(VSUserAccount.OriginatingDeviceCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16392(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.init(rawValue:Int)", { VSUserAccount.OriginatingDeviceCategory(rawValue: $0) } as @Sendable (Int) -> VSUserAccount.OriginatingDeviceCategory?)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.rawValue(VSUserAccount.OriginatingDeviceCategory)", { $0.rawValue } as @Sendable (VSUserAccount.OriginatingDeviceCategory) -> Int)
    } else {
        try обработать("VideoSubscriberAccount.VSUserAccount.OriginatingDeviceCategory.rawValue(VSUserAccount.OriginatingDeviceCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16395(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть16398(_ память: inout ПамятьAPI) throws {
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
