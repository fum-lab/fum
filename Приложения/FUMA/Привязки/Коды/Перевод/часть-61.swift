// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreTelephony
import Foundation
@MainActor func часть5730(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularDataRestrictedState.notRestricted()", { CTCellularDataRestrictedState.notRestricted } as @Sendable () -> CTCellularDataRestrictedState)
    } else {
        try обработать("CoreTelephony.CTCellularDataRestrictedState.notRestricted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularDataRestrictedState.rawValue(CTCellularDataRestrictedState)", { $0.rawValue } as @Sendable (CTCellularDataRestrictedState) -> UInt)
    } else {
        try обработать("CoreTelephony.CTCellularDataRestrictedState.rawValue(CTCellularDataRestrictedState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5733(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularDataRestrictedState.init(rawValue:UInt)", { CTCellularDataRestrictedState(rawValue: $0) } as @Sendable (UInt) -> CTCellularDataRestrictedState?)
    } else {
        try обработать("CoreTelephony.CTCellularDataRestrictedState.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularDataRestrictedState.rawValue(CTCellularDataRestrictedState)", { $0.rawValue } as @Sendable (CTCellularDataRestrictedState) -> UInt)
    } else {
        try обработать("CoreTelephony.CTCellularDataRestrictedState.rawValue(CTCellularDataRestrictedState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5736(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanCapability.dataAndVoice()", { CTCellularPlanCapability.dataAndVoice } as @Sendable () -> CTCellularPlanCapability)
    } else {
        try обработать("CoreTelephony.CTCellularPlanCapability.dataAndVoice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanCapability.rawValue(CTCellularPlanCapability)", { $0.rawValue } as @Sendable (CTCellularPlanCapability) -> Int)
    } else {
        try обработать("CoreTelephony.CTCellularPlanCapability.rawValue(CTCellularPlanCapability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5739(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanCapability.init(rawValue:Int)", { CTCellularPlanCapability(rawValue: $0) } as @Sendable (Int) -> CTCellularPlanCapability?)
    } else {
        try обработать("CoreTelephony.CTCellularPlanCapability.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanCapability.rawValue(CTCellularPlanCapability)", { $0.rawValue } as @Sendable (CTCellularPlanCapability) -> Int)
    } else {
        try обработать("CoreTelephony.CTCellularPlanCapability.rawValue(CTCellularPlanCapability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5742(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanProvisioningAddPlanResult.cancel()", { CTCellularPlanProvisioningAddPlanResult.cancel } as @Sendable () -> CTCellularPlanProvisioningAddPlanResult)
    } else {
        try обработать("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.cancel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanProvisioningAddPlanResult.rawValue(CTCellularPlanProvisioningAddPlanResult)", { $0.rawValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> UInt)
    } else {
        try обработать("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.rawValue(CTCellularPlanProvisioningAddPlanResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5745(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanProvisioningAddPlanResult.init(rawValue:UInt)", { CTCellularPlanProvisioningAddPlanResult(rawValue: $0) } as @Sendable (UInt) -> CTCellularPlanProvisioningAddPlanResult?)
    } else {
        try обработать("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreTelephony.CTCellularPlanProvisioningAddPlanResult.rawValue(CTCellularPlanProvisioningAddPlanResult)", { $0.rawValue } as @Sendable (CTCellularPlanProvisioningAddPlanResult) -> UInt)
    } else {
        try обработать("CoreTelephony.CTCellularPlanProvisioningAddPlanResult.rawValue(CTCellularPlanProvisioningAddPlanResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
