// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SystemConfiguration
@MainActor func часть16242(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionPPPStatus.authenticating()", { SCNetworkConnectionPPPStatus.authenticating } as @Sendable () -> SCNetworkConnectionPPPStatus)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionPPPStatus.authenticating()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionPPPStatus.rawValue(SCNetworkConnectionPPPStatus)", { $0.rawValue } as @Sendable (SCNetworkConnectionPPPStatus) -> Int32)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionPPPStatus.rawValue(SCNetworkConnectionPPPStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16245(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionPPPStatus.init(rawValue:Int32)", { SCNetworkConnectionPPPStatus(rawValue: $0) } as @Sendable (Int32) -> SCNetworkConnectionPPPStatus?)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionPPPStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionPPPStatus.rawValue(SCNetworkConnectionPPPStatus)", { $0.rawValue } as @Sendable (SCNetworkConnectionPPPStatus) -> Int32)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionPPPStatus.rawValue(SCNetworkConnectionPPPStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionStatus.connected()", { SCNetworkConnectionStatus.connected } as @Sendable () -> SCNetworkConnectionStatus)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionStatus.connected()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionStatus.rawValue(SCNetworkConnectionStatus)", { $0.rawValue } as @Sendable (SCNetworkConnectionStatus) -> Int32)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionStatus.rawValue(SCNetworkConnectionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16251(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionStatus.init(rawValue:Int32)", { SCNetworkConnectionStatus(rawValue: $0) } as @Sendable (Int32) -> SCNetworkConnectionStatus?)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkConnectionStatus.rawValue(SCNetworkConnectionStatus)", { $0.rawValue } as @Sendable (SCNetworkConnectionStatus) -> Int32)
    } else {
        try обработать("SystemConfiguration.SCNetworkConnectionStatus.rawValue(SCNetworkConnectionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16254(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkReachabilityFlags.connectionAutomatic()", { SCNetworkReachabilityFlags.connectionAutomatic } as @Sendable () -> SCNetworkReachabilityFlags)
    } else {
        try обработать("SystemConfiguration.SCNetworkReachabilityFlags.connectionAutomatic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkReachabilityFlags.rawValue(SCNetworkReachabilityFlags)", { $0.rawValue } as @Sendable (SCNetworkReachabilityFlags) -> UInt32)
    } else {
        try обработать("SystemConfiguration.SCNetworkReachabilityFlags.rawValue(SCNetworkReachabilityFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16257(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkReachabilityFlags.init(rawValue:UInt32)", { SCNetworkReachabilityFlags(rawValue: $0) } as @Sendable (UInt32) -> SCNetworkReachabilityFlags)
    } else {
        try обработать("SystemConfiguration.SCNetworkReachabilityFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCNetworkReachabilityFlags.rawValue(SCNetworkReachabilityFlags)", { $0.rawValue } as @Sendable (SCNetworkReachabilityFlags) -> UInt32)
    } else {
        try обработать("SystemConfiguration.SCNetworkReachabilityFlags.rawValue(SCNetworkReachabilityFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16260(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCPreferencesNotification.apply()", { SCPreferencesNotification.apply } as @Sendable () -> SCPreferencesNotification)
    } else {
        try обработать("SystemConfiguration.SCPreferencesNotification.apply()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCPreferencesNotification.rawValue(SCPreferencesNotification)", { $0.rawValue } as @Sendable (SCPreferencesNotification) -> UInt32)
    } else {
        try обработать("SystemConfiguration.SCPreferencesNotification.rawValue(SCPreferencesNotification)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16263(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCPreferencesNotification.init(rawValue:UInt32)", { SCPreferencesNotification(rawValue: $0) } as @Sendable (UInt32) -> SCPreferencesNotification)
    } else {
        try обработать("SystemConfiguration.SCPreferencesNotification.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemConfiguration.SCPreferencesNotification.rawValue(SCPreferencesNotification)", { $0.rawValue } as @Sendable (SCPreferencesNotification) -> UInt32)
    } else {
        try обработать("SystemConfiguration.SCPreferencesNotification.rawValue(SCPreferencesNotification)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
