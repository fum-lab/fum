// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AppTrackingTransparency
import Foundation
@MainActor func часть2859(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.authorized()", { ATTrackingManager.AuthorizationStatus.authorized } as @Sendable () -> ATTrackingManager.AuthorizationStatus)
    } else {
        try обработать("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.rawValue(ATTrackingManager.AuthorizationStatus)", { $0.rawValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> UInt)
    } else {
        try обработать("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.rawValue(ATTrackingManager.AuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2862(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.init(rawValue:UInt)", { ATTrackingManager.AuthorizationStatus(rawValue: $0) } as @Sendable (UInt) -> ATTrackingManager.AuthorizationStatus?)
    } else {
        try обработать("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.rawValue(ATTrackingManager.AuthorizationStatus)", { $0.rawValue } as @Sendable (ATTrackingManager.AuthorizationStatus) -> UInt)
    } else {
        try обработать("AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.rawValue(ATTrackingManager.AuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
