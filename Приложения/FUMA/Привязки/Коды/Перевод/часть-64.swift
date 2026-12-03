// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreWLAN
import Foundation
@MainActor func часть5976(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelBand.band2GHz()", { CWChannelBand.band2GHz } as @Sendable () -> CWChannelBand)
    } else {
        try обработать("CoreWLAN.CWChannelBand.band2GHz()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelBand.rawValue(CWChannelBand)", { $0.rawValue } as @Sendable (CWChannelBand) -> Int)
    } else {
        try обработать("CoreWLAN.CWChannelBand.rawValue(CWChannelBand)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5979(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelBand.init(rawValue:Int)", { CWChannelBand(rawValue: $0) } as @Sendable (Int) -> CWChannelBand?)
    } else {
        try обработать("CoreWLAN.CWChannelBand.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelBand.rawValue(CWChannelBand)", { $0.rawValue } as @Sendable (CWChannelBand) -> Int)
    } else {
        try обработать("CoreWLAN.CWChannelBand.rawValue(CWChannelBand)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5982(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelWidth.width160MHz()", { CWChannelWidth.width160MHz } as @Sendable () -> CWChannelWidth)
    } else {
        try обработать("CoreWLAN.CWChannelWidth.width160MHz()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelWidth.rawValue(CWChannelWidth)", { $0.rawValue } as @Sendable (CWChannelWidth) -> Int)
    } else {
        try обработать("CoreWLAN.CWChannelWidth.rawValue(CWChannelWidth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5985(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelWidth.init(rawValue:Int)", { CWChannelWidth(rawValue: $0) } as @Sendable (Int) -> CWChannelWidth?)
    } else {
        try обработать("CoreWLAN.CWChannelWidth.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWChannelWidth.rawValue(CWChannelWidth)", { $0.rawValue } as @Sendable (CWChannelWidth) -> Int)
    } else {
        try обработать("CoreWLAN.CWChannelWidth.rawValue(CWChannelWidth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5988(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWCipherKeyFlags.multicast()", { CWCipherKeyFlags.multicast } as @Sendable () -> CWCipherKeyFlags)
    } else {
        try обработать("CoreWLAN.CWCipherKeyFlags.multicast()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWCipherKeyFlags.rawValue(CWCipherKeyFlags)", { $0.rawValue } as @Sendable (CWCipherKeyFlags) -> UInt)
    } else {
        try обработать("CoreWLAN.CWCipherKeyFlags.rawValue(CWCipherKeyFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5991(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWCipherKeyFlags.init(rawValue:UInt)", { CWCipherKeyFlags(rawValue: $0) } as @Sendable (UInt) -> CWCipherKeyFlags)
    } else {
        try обработать("CoreWLAN.CWCipherKeyFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWCipherKeyFlags.rawValue(CWCipherKeyFlags)", { $0.rawValue } as @Sendable (CWCipherKeyFlags) -> UInt)
    } else {
        try обработать("CoreWLAN.CWCipherKeyFlags.rawValue(CWCipherKeyFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5994(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWErr.cwAssociationDeniedErr()", { CWErr.cwAssociationDeniedErr } as @Sendable () -> CWErr)
    } else {
        try обработать("CoreWLAN.CWErr.cwAssociationDeniedErr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWErr.rawValue(CWErr)", { $0.rawValue } as @Sendable (CWErr) -> Int)
    } else {
        try обработать("CoreWLAN.CWErr.rawValue(CWErr)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5997(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWErr.init(rawValue:Int)", { CWErr(rawValue: $0) } as @Sendable (Int) -> CWErr?)
    } else {
        try обработать("CoreWLAN.CWErr.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWErr.rawValue(CWErr)", { $0.rawValue } as @Sendable (CWErr) -> Int)
    } else {
        try обработать("CoreWLAN.CWErr.rawValue(CWErr)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6000(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWEventType.bssidDidChange()", { CWEventType.bssidDidChange } as @Sendable () -> CWEventType)
    } else {
        try обработать("CoreWLAN.CWEventType.bssidDidChange()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWEventType.rawValue(CWEventType)", { $0.rawValue } as @Sendable (CWEventType) -> Int)
    } else {
        try обработать("CoreWLAN.CWEventType.rawValue(CWEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6003(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWEventType.init(rawValue:Int)", { CWEventType(rawValue: $0) } as @Sendable (Int) -> CWEventType?)
    } else {
        try обработать("CoreWLAN.CWEventType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWEventType.rawValue(CWEventType)", { $0.rawValue } as @Sendable (CWEventType) -> Int)
    } else {
        try обработать("CoreWLAN.CWEventType.rawValue(CWEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6006(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWInterfaceMode.IBSS()", { CWInterfaceMode.IBSS } as @Sendable () -> CWInterfaceMode)
    } else {
        try обработать("CoreWLAN.CWInterfaceMode.IBSS()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWInterfaceMode.rawValue(CWInterfaceMode)", { $0.rawValue } as @Sendable (CWInterfaceMode) -> Int)
    } else {
        try обработать("CoreWLAN.CWInterfaceMode.rawValue(CWInterfaceMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6009(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWInterfaceMode.init(rawValue:Int)", { CWInterfaceMode(rawValue: $0) } as @Sendable (Int) -> CWInterfaceMode?)
    } else {
        try обработать("CoreWLAN.CWInterfaceMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWInterfaceMode.rawValue(CWInterfaceMode)", { $0.rawValue } as @Sendable (CWInterfaceMode) -> Int)
    } else {
        try обработать("CoreWLAN.CWInterfaceMode.rawValue(CWInterfaceMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6012(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWKeychainDomain.none()", { CWKeychainDomain.none } as @Sendable () -> CWKeychainDomain)
    } else {
        try обработать("CoreWLAN.CWKeychainDomain.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWKeychainDomain.rawValue(CWKeychainDomain)", { $0.rawValue } as @Sendable (CWKeychainDomain) -> Int)
    } else {
        try обработать("CoreWLAN.CWKeychainDomain.rawValue(CWKeychainDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6015(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWKeychainDomain.init(rawValue:Int)", { CWKeychainDomain(rawValue: $0) } as @Sendable (Int) -> CWKeychainDomain?)
    } else {
        try обработать("CoreWLAN.CWKeychainDomain.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWKeychainDomain.rawValue(CWKeychainDomain)", { $0.rawValue } as @Sendable (CWKeychainDomain) -> Int)
    } else {
        try обработать("CoreWLAN.CWKeychainDomain.rawValue(CWKeychainDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6018(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWPHYMode.mode11a()", { CWPHYMode.mode11a } as @Sendable () -> CWPHYMode)
    } else {
        try обработать("CoreWLAN.CWPHYMode.mode11a()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWPHYMode.rawValue(CWPHYMode)", { $0.rawValue } as @Sendable (CWPHYMode) -> Int)
    } else {
        try обработать("CoreWLAN.CWPHYMode.rawValue(CWPHYMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6021(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWPHYMode.init(rawValue:Int)", { CWPHYMode(rawValue: $0) } as @Sendable (Int) -> CWPHYMode?)
    } else {
        try обработать("CoreWLAN.CWPHYMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWPHYMode.rawValue(CWPHYMode)", { $0.rawValue } as @Sendable (CWPHYMode) -> Int)
    } else {
        try обработать("CoreWLAN.CWPHYMode.rawValue(CWPHYMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6024(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWSecurity.OWE()", { CWSecurity.OWE } as @Sendable () -> CWSecurity)
    } else {
        try обработать("CoreWLAN.CWSecurity.OWE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWSecurity.rawValue(CWSecurity)", { $0.rawValue } as @Sendable (CWSecurity) -> Int)
    } else {
        try обработать("CoreWLAN.CWSecurity.rawValue(CWSecurity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6027(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWSecurity.init(rawValue:Int)", { CWSecurity(rawValue: $0) } as @Sendable (Int) -> CWSecurity?)
    } else {
        try обработать("CoreWLAN.CWSecurity.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreWLAN.CWSecurity.rawValue(CWSecurity)", { $0.rawValue } as @Sendable (CWSecurity) -> Int)
    } else {
        try обработать("CoreWLAN.CWSecurity.rawValue(CWSecurity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
