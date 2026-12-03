// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import AudioToolbox
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9d75f4e2f6431d1415df5571_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.AUAudioUnit.shouldChange(AUAudioUnit,AVFAudio.AVAudioFormat,AUAudioUnitBus)", "Bool", "{ $0.shouldChange(to: $1, for: $2) } as @MainActor @Sendable (AUAudioUnit, AVFAudio.AVAudioFormat, AUAudioUnitBus) -> Bool", { $0.shouldChange(to: $1, for: $2) } as @MainActor @Sendable (AUAudioUnit, AVFAudio.AVAudioFormat, AUAudioUnitBus) -> Bool, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("AudioToolbox.AUAudioUnitBus.format(AUAudioUnitBus)", "AVFAudio.AVAudioFormat", "{ $0.format } as @MainActor @Sendable (AUAudioUnitBus) -> AVFAudio.AVAudioFormat", { $0.format } as @MainActor @Sendable (AUAudioUnitBus) -> AVFAudio.AVAudioFormat, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("AudioToolbox.AUAudioUnitBus.init(format:AVFAudio.AVAudioFormat) throws", "AUAudioUnitBus", "{ try AUAudioUnitBus(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) throws -> AUAudioUnitBus", { try AUAudioUnitBus(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) throws -> AUAudioUnitBus, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("AudioToolbox.AUAudioUnitBus.setFormat(AUAudioUnitBus,AVFAudio.AVAudioFormat) throws", "Void", "{ try $0.setFormat($1) } as @MainActor @Sendable (AUAudioUnitBus, AVFAudio.AVAudioFormat) throws -> Void", { try $0.setFormat($1) } as @MainActor @Sendable (AUAudioUnitBus, AVFAudio.AVAudioFormat) throws -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
#endif
