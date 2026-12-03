// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SafetyKit
@MainActor func часть17196(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAAuthorizationStatus.authorized()", { SAAuthorizationStatus.authorized } as @Sendable () -> SAAuthorizationStatus)
    } else {
        try обработать("SafetyKit.SAAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAAuthorizationStatus.rawValue(SAAuthorizationStatus)", { $0.rawValue } as @Sendable (SAAuthorizationStatus) -> Int)
    } else {
        try обработать("SafetyKit.SAAuthorizationStatus.rawValue(SAAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17199(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAAuthorizationStatus.init(rawValue:Int)", { SAAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> SAAuthorizationStatus?)
    } else {
        try обработать("SafetyKit.SAAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAAuthorizationStatus.rawValue(SAAuthorizationStatus)", { $0.rawValue } as @Sendable (SAAuthorizationStatus) -> Int)
    } else {
        try обработать("SafetyKit.SAAuthorizationStatus.rawValue(SAAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17202(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SACrashDetectionEvent.Response.attempted()", { SACrashDetectionEvent.Response.attempted } as @Sendable () -> SACrashDetectionEvent.Response)
    } else {
        try обработать("SafetyKit.SACrashDetectionEvent.Response.attempted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SACrashDetectionEvent.Response.rawValue(SACrashDetectionEvent.Response)", { $0.rawValue } as @Sendable (SACrashDetectionEvent.Response) -> Int)
    } else {
        try обработать("SafetyKit.SACrashDetectionEvent.Response.rawValue(SACrashDetectionEvent.Response)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17205(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SACrashDetectionEvent.Response.init(rawValue:Int)", { SACrashDetectionEvent.Response(rawValue: $0) } as @Sendable (Int) -> SACrashDetectionEvent.Response?)
    } else {
        try обработать("SafetyKit.SACrashDetectionEvent.Response.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SACrashDetectionEvent.Response.rawValue(SACrashDetectionEvent.Response)", { $0.rawValue } as @Sendable (SACrashDetectionEvent.Response) -> Int)
    } else {
        try обработать("SafetyKit.SACrashDetectionEvent.Response.rawValue(SACrashDetectionEvent.Response)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17208(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.active()", { SAEmergencyResponseManager.VoiceCallStatus.active } as @Sendable () -> SAEmergencyResponseManager.VoiceCallStatus)
    } else {
        try обработать("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.active()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.rawValue(SAEmergencyResponseManager.VoiceCallStatus)", { $0.rawValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int)
    } else {
        try обработать("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.rawValue(SAEmergencyResponseManager.VoiceCallStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17211(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.init(rawValue:Int)", { SAEmergencyResponseManager.VoiceCallStatus(rawValue: $0) } as @Sendable (Int) -> SAEmergencyResponseManager.VoiceCallStatus?)
    } else {
        try обработать("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.rawValue(SAEmergencyResponseManager.VoiceCallStatus)", { $0.rawValue } as @Sendable (SAEmergencyResponseManager.VoiceCallStatus) -> Int)
    } else {
        try обработать("SafetyKit.SAEmergencyResponseManager.VoiceCallStatus.rawValue(SAEmergencyResponseManager.VoiceCallStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17214(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAError.Code.invalidArgument()", { SAError.Code.invalidArgument } as @Sendable () -> SAError.Code)
    } else {
        try обработать("SafetyKit.SAError.Code.invalidArgument()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAError.Code.rawValue(SAError.Code)", { $0.rawValue } as @Sendable (SAError.Code) -> Int)
    } else {
        try обработать("SafetyKit.SAError.Code.rawValue(SAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17217(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAError.Code.init(rawValue:Int)", { SAError.Code(rawValue: $0) } as @Sendable (Int) -> SAError.Code?)
    } else {
        try обработать("SafetyKit.SAError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SafetyKit.SAError.Code.rawValue(SAError.Code)", { $0.rawValue } as @Sendable (SAError.Code) -> Int)
    } else {
        try обработать("SafetyKit.SAError.Code.rawValue(SAError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
