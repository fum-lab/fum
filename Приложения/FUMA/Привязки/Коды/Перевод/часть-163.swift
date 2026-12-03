// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SecurityInterface
@MainActor func часть15651(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFAuthorizationViewState.init(rawValue:UInt32)", { SFAuthorizationViewState(rawValue: $0) } as @Sendable (UInt32) -> SFAuthorizationViewState)
    } else {
        try обработать("SecurityInterface.SFAuthorizationViewState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFAuthorizationViewState.rawValue(SFAuthorizationViewState)", { $0.rawValue } as @Sendable (SFAuthorizationViewState) -> UInt32)
    } else {
        try обработать("SecurityInterface.SFAuthorizationViewState.rawValue(SFAuthorizationViewState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15654(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFButtonType.init(rawValue:UInt32)", { SFButtonType(rawValue: $0) } as @Sendable (UInt32) -> SFButtonType)
    } else {
        try обработать("SecurityInterface.SFButtonType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFButtonType.rawValue(SFButtonType)", { $0.rawValue } as @Sendable (SFButtonType) -> UInt32)
    } else {
        try обработать("SecurityInterface.SFButtonType.rawValue(SFButtonType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15657(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFViewType.init(rawValue:UInt32)", { SFViewType(rawValue: $0) } as @Sendable (UInt32) -> SFViewType)
    } else {
        try обработать("SecurityInterface.SFViewType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SecurityInterface.SFViewType.rawValue(SFViewType)", { $0.rawValue } as @Sendable (SFViewType) -> UInt32)
    } else {
        try обработать("SecurityInterface.SFViewType.rawValue(SFViewType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
