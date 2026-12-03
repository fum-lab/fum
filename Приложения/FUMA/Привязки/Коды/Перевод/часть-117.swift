// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MachO
@MainActor func часть11478(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.FALSE()", { DYLD_BOOL.FALSE } as @Sendable () -> DYLD_BOOL)
    } else {
        try обработать("MachO.DYLD_BOOL.FALSE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.rawValue(DYLD_BOOL)", { $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32)
    } else {
        try обработать("MachO.DYLD_BOOL.rawValue(DYLD_BOOL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11481(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.init(rawValue:UInt32)", { DYLD_BOOL(rawValue: $0) } as @Sendable (UInt32) -> DYLD_BOOL?)
    } else {
        try обработать("MachO.DYLD_BOOL.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.rawValue(DYLD_BOOL)", { $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32)
    } else {
        try обработать("MachO.DYLD_BOOL.rawValue(DYLD_BOOL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11484(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSLinkEditErrors.init(rawValue:UInt32)", { NSLinkEditErrors(rawValue: $0) } as @Sendable (UInt32) -> NSLinkEditErrors)
    } else {
        try обработать("MachO.NSLinkEditErrors.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSLinkEditErrors.rawValue(NSLinkEditErrors)", { $0.rawValue } as @Sendable (NSLinkEditErrors) -> UInt32)
    } else {
        try обработать("MachO.NSLinkEditErrors.rawValue(NSLinkEditErrors)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11487(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSObjectFileImageReturnCode.init(rawValue:UInt32)", { NSObjectFileImageReturnCode(rawValue: $0) } as @Sendable (UInt32) -> NSObjectFileImageReturnCode)
    } else {
        try обработать("MachO.NSObjectFileImageReturnCode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSObjectFileImageReturnCode.rawValue(NSObjectFileImageReturnCode)", { $0.rawValue } as @Sendable (NSObjectFileImageReturnCode) -> UInt32)
    } else {
        try обработать("MachO.NSObjectFileImageReturnCode.rawValue(NSObjectFileImageReturnCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11490(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSOtherErrorNumbers.init(rawValue:UInt32)", { NSOtherErrorNumbers(rawValue: $0) } as @Sendable (UInt32) -> NSOtherErrorNumbers)
    } else {
        try обработать("MachO.NSOtherErrorNumbers.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.NSOtherErrorNumbers.rawValue(NSOtherErrorNumbers)", { $0.rawValue } as @Sendable (NSOtherErrorNumbers) -> UInt32)
    } else {
        try обработать("MachO.NSOtherErrorNumbers.rawValue(NSOtherErrorNumbers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11493(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.dyld_image_mode.init(rawValue:UInt32)", { dyld_image_mode(rawValue: $0) } as @Sendable (UInt32) -> dyld_image_mode)
    } else {
        try обработать("MachO.dyld_image_mode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.dyld_image_mode.rawValue(dyld_image_mode)", { $0.rawValue } as @Sendable (dyld_image_mode) -> UInt32)
    } else {
        try обработать("MachO.dyld_image_mode.rawValue(dyld_image_mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11496(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_arm.init(rawValue:UInt32)", { reloc_type_arm(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_arm)
    } else {
        try обработать("MachO.reloc_type_arm.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_arm.rawValue(reloc_type_arm)", { $0.rawValue } as @Sendable (reloc_type_arm) -> UInt32)
    } else {
        try обработать("MachO.reloc_type_arm.rawValue(reloc_type_arm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11499(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_arm64.init(rawValue:UInt32)", { reloc_type_arm64(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_arm64)
    } else {
        try обработать("MachO.reloc_type_arm64.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_arm64.rawValue(reloc_type_arm64)", { $0.rawValue } as @Sendable (reloc_type_arm64) -> UInt32)
    } else {
        try обработать("MachO.reloc_type_arm64.rawValue(reloc_type_arm64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11502(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_generic.init(rawValue:UInt32)", { reloc_type_generic(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_generic)
    } else {
        try обработать("MachO.reloc_type_generic.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_generic.rawValue(reloc_type_generic)", { $0.rawValue } as @Sendable (reloc_type_generic) -> UInt32)
    } else {
        try обработать("MachO.reloc_type_generic.rawValue(reloc_type_generic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11505(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_x86_64.init(rawValue:UInt32)", { reloc_type_x86_64(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_x86_64)
    } else {
        try обработать("MachO.reloc_type_x86_64.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.reloc_type_x86_64.rawValue(reloc_type_x86_64)", { $0.rawValue } as @Sendable (reloc_type_x86_64) -> UInt32)
    } else {
        try обработать("MachO.reloc_type_x86_64.rawValue(reloc_type_x86_64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
