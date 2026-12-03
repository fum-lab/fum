// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import HealthKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б183dea1eaf2b360ffddcd932_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.!=(AudioContext.WorkoutIntensityLevel,AudioContext.WorkoutIntensityLevel)", "Bool", "{ $0 != $1 } as @Sendable (AudioContext.WorkoutIntensityLevel, AudioContext.WorkoutIntensityLevel) -> Bool", { $0 != $1 } as @Sendable (AudioContext.WorkoutIntensityLevel, AudioContext.WorkoutIntensityLevel) -> Bool, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.==(AudioContext.WorkoutIntensityLevel,AudioContext.WorkoutIntensityLevel)", "Bool", "{ $0 == $1 } as @Sendable (AudioContext.WorkoutIntensityLevel, AudioContext.WorkoutIntensityLevel) -> Bool", { $0 == $1 } as @Sendable (AudioContext.WorkoutIntensityLevel, AudioContext.WorkoutIntensityLevel) -> Bool, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.hashValue(AudioContext.WorkoutIntensityLevel)", "Int", "{ $0.hashValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> Int", { $0.hashValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> Int, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.high()", "AudioContext.WorkoutIntensityLevel", "{ AudioContext.WorkoutIntensityLevel.high } as @Sendable () -> AudioContext.WorkoutIntensityLevel", { AudioContext.WorkoutIntensityLevel.high } as @Sendable () -> AudioContext.WorkoutIntensityLevel, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.init(rawValue:UInt)", "AudioContext.WorkoutIntensityLevel", "{ AudioContext.WorkoutIntensityLevel(rawValue: $0) } as @Sendable (UInt) -> AudioContext.WorkoutIntensityLevel", { AudioContext.WorkoutIntensityLevel(rawValue: $0) } as @Sendable (UInt) -> AudioContext.WorkoutIntensityLevel, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.low()", "AudioContext.WorkoutIntensityLevel", "{ AudioContext.WorkoutIntensityLevel.low } as @Sendable () -> AudioContext.WorkoutIntensityLevel", { AudioContext.WorkoutIntensityLevel.low } as @Sendable () -> AudioContext.WorkoutIntensityLevel, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.medium()", "AudioContext.WorkoutIntensityLevel", "{ AudioContext.WorkoutIntensityLevel.medium } as @Sendable () -> AudioContext.WorkoutIntensityLevel", { AudioContext.WorkoutIntensityLevel.medium } as @Sendable () -> AudioContext.WorkoutIntensityLevel, зависимости: ["HealthKit"])
        добавить("AppIntents.AudioContext.WorkoutIntensityLevel.rawValue(AudioContext.WorkoutIntensityLevel)", "UInt", "{ $0.rawValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> UInt", { $0.rawValue } as @Sendable (AudioContext.WorkoutIntensityLevel) -> UInt, зависимости: ["HealthKit"])
    }
}
#endif
