// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import vmnet
@MainActor func часть19806(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE()", { interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE } as @Sendable () -> interface_event_t)
    } else {
        try обработать("vmnet.interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.interface_event_t.rawValue(interface_event_t)", { $0.rawValue } as @Sendable (interface_event_t) -> UInt32)
    } else {
        try обработать("vmnet.interface_event_t.rawValue(interface_event_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19809(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.interface_event_t.init(rawValue:UInt32)", { interface_event_t(rawValue: $0) } as @Sendable (UInt32) -> interface_event_t)
    } else {
        try обработать("vmnet.interface_event_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.interface_event_t.rawValue(interface_event_t)", { $0.rawValue } as @Sendable (interface_event_t) -> UInt32)
    } else {
        try обработать("vmnet.interface_event_t.rawValue(interface_event_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19812(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.operating_modes_t.VMNET_BRIDGED_MODE()", { operating_modes_t.VMNET_BRIDGED_MODE } as @Sendable () -> operating_modes_t)
    } else {
        try обработать("vmnet.operating_modes_t.VMNET_BRIDGED_MODE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.operating_modes_t.rawValue(operating_modes_t)", { $0.rawValue } as @Sendable (operating_modes_t) -> UInt32)
    } else {
        try обработать("vmnet.operating_modes_t.rawValue(operating_modes_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19815(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.operating_modes_t.init(rawValue:UInt32)", { operating_modes_t(rawValue: $0) } as @Sendable (UInt32) -> operating_modes_t?)
    } else {
        try обработать("vmnet.operating_modes_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.operating_modes_t.rawValue(operating_modes_t)", { $0.rawValue } as @Sendable (operating_modes_t) -> UInt32)
    } else {
        try обработать("vmnet.operating_modes_t.rawValue(operating_modes_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19818(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.vmnet_return_t.VMNET_BUFFER_EXHAUSTED()", { vmnet_return_t.VMNET_BUFFER_EXHAUSTED } as @Sendable () -> vmnet_return_t)
    } else {
        try обработать("vmnet.vmnet_return_t.VMNET_BUFFER_EXHAUSTED()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.vmnet_return_t.rawValue(vmnet_return_t)", { $0.rawValue } as @Sendable (vmnet_return_t) -> UInt32)
    } else {
        try обработать("vmnet.vmnet_return_t.rawValue(vmnet_return_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19821(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.vmnet_return_t.init(rawValue:UInt32)", { vmnet_return_t(rawValue: $0) } as @Sendable (UInt32) -> vmnet_return_t?)
    } else {
        try обработать("vmnet.vmnet_return_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "vmnet.vmnet_return_t.rawValue(vmnet_return_t)", { $0.rawValue } as @Sendable (vmnet_return_t) -> UInt32)
    } else {
        try обработать("vmnet.vmnet_return_t.rawValue(vmnet_return_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
