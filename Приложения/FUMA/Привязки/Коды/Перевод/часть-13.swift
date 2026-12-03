// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AppIntents
import Foundation
import HealthKit
@MainActor func часть1308(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.AudioContext.WorkoutIntensityLevel.high()", { AudioContext.WorkoutIntensityLevel.high } as @Sendable () -> AudioContext.WorkoutIntensityLevel)
    } else {
        try обработать("AppIntents.AudioContext.WorkoutIntensityLevel.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.AudioContext.WorkoutIntensityLevel.rawValue(AudioContext.WorkoutIntensityLevel)", { $0.rawValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> UInt)
    } else {
        try обработать("AppIntents.AudioContext.WorkoutIntensityLevel.rawValue(AudioContext.WorkoutIntensityLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1311(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.AudioContext.WorkoutIntensityLevel.init(rawValue:UInt)", { AudioContext.WorkoutIntensityLevel(rawValue: $0) } as @Sendable (UInt) -> AudioContext.WorkoutIntensityLevel)
    } else {
        try обработать("AppIntents.AudioContext.WorkoutIntensityLevel.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.AudioContext.WorkoutIntensityLevel.rawValue(AudioContext.WorkoutIntensityLevel)", { $0.rawValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> UInt)
    } else {
        try обработать("AppIntents.AudioContext.WorkoutIntensityLevel.rawValue(AudioContext.WorkoutIntensityLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
