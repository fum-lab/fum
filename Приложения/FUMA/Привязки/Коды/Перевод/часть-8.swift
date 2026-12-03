// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AccessoryAccess
import Foundation
@MainActor func часть984(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAError.Code.accessoryListenerAlreadyRegistered()", { AAError.Code.accessoryListenerAlreadyRegistered } as @Sendable () -> AAError.Code)
    } else {
        try обработать("AccessoryAccess.AAError.Code.accessoryListenerAlreadyRegistered()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAError.Code.rawValue(AAError.Code)", { $0.rawValue } as @Sendable (AAError.Code) -> Int)
    } else {
        try обработать("AccessoryAccess.AAError.Code.rawValue(AAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть987(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAError.Code.init(rawValue:Int)", { AAError.Code(rawValue: $0) } as @Sendable (Int) -> AAError.Code?)
    } else {
        try обработать("AccessoryAccess.AAError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAError.Code.rawValue(AAError.Code)", { $0.rawValue } as @Sendable (AAError.Code) -> Int)
    } else {
        try обработать("AccessoryAccess.AAError.Code.rawValue(AAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть990(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.matchAll()", { AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.matchAll } as @Sendable () -> AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)
    } else {
        try обработать("AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.matchAll()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.rawValue(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)", { $0.rawValue } as @Sendable (AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption) -> Int)
    } else {
        try обработать("AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.rawValue(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть993(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.init(rawValue:Int)", { AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption(rawValue: $0) } as @Sendable (Int) -> AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption?)
    } else {
        try обработать("AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.rawValue(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)", { $0.rawValue } as @Sendable (AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption) -> Int)
    } else {
        try обработать("AccessoryAccess.AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption.rawValue(AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
