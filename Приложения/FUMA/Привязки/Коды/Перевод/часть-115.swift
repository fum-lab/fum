// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import LiveCommunicationKit
@MainActor func часть11430(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LiveCommunicationKit.LiveAssistanceLaunchReason.additionalInfo()", { LiveAssistanceLaunchReason.additionalInfo } as @Sendable () -> LiveAssistanceLaunchReason)
    } else {
        try обработать("LiveCommunicationKit.LiveAssistanceLaunchReason.additionalInfo()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LiveCommunicationKit.LiveAssistanceLaunchReason.rawValue(LiveAssistanceLaunchReason)", { $0.rawValue } as @Sendable (LiveAssistanceLaunchReason) -> String)
    } else {
        try обработать("LiveCommunicationKit.LiveAssistanceLaunchReason.rawValue(LiveAssistanceLaunchReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11433(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LiveCommunicationKit.LiveAssistanceLaunchReason.init(rawValue:String)", { LiveAssistanceLaunchReason(rawValue: $0) } as @Sendable (String) -> LiveAssistanceLaunchReason?)
    } else {
        try обработать("LiveCommunicationKit.LiveAssistanceLaunchReason.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LiveCommunicationKit.LiveAssistanceLaunchReason.rawValue(LiveAssistanceLaunchReason)", { $0.rawValue } as @Sendable (LiveAssistanceLaunchReason) -> String)
    } else {
        try обработать("LiveCommunicationKit.LiveAssistanceLaunchReason.rawValue(LiveAssistanceLaunchReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
