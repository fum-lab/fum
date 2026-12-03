// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreMIDI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf0ca420c14577689f53d7446_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.AUAudioUnit.disableProfile(AUAudioUnit,CoreMIDI.MIDICIProfile,UInt8,MIDIChannelNumber) throws", "Void", "{ try $0.disableProfile($1, cable: $2, onChannel: $3) } as @MainActor @Sendable (AUAudioUnit, CoreMIDI.MIDICIProfile, UInt8, MIDIChannelNumber) throws -> Void", { try $0.disableProfile($1, cable: $2, onChannel: $3) } as @MainActor @Sendable (AUAudioUnit, CoreMIDI.MIDICIProfile, UInt8, MIDIChannelNumber) throws -> Void, зависимости: ["CoreMIDI"], главныйАктор: true)
        добавить("AudioToolbox.AUAudioUnit.enable(AUAudioUnit,CoreMIDI.MIDICIProfile,UInt8,MIDIChannelNumber) throws", "Void", "{ try $0.enable($1, cable: $2, onChannel: $3) } as @MainActor @Sendable (AUAudioUnit, CoreMIDI.MIDICIProfile, UInt8, MIDIChannelNumber) throws -> Void", { try $0.enable($1, cable: $2, onChannel: $3) } as @MainActor @Sendable (AUAudioUnit, CoreMIDI.MIDICIProfile, UInt8, MIDIChannelNumber) throws -> Void, зависимости: ["CoreMIDI"], главныйАктор: true)
        добавить("AudioToolbox.AUAudioUnit.profileState(AUAudioUnit,UInt8,MIDIChannelNumber)", "CoreMIDI.MIDICIProfileState", "{ $0.profileState(forCable: $1, channel: $2) } as @MainActor @Sendable (AUAudioUnit, UInt8, MIDIChannelNumber) -> CoreMIDI.MIDICIProfileState", { $0.profileState(forCable: $1, channel: $2) } as @MainActor @Sendable (AUAudioUnit, UInt8, MIDIChannelNumber) -> CoreMIDI.MIDICIProfileState, зависимости: ["CoreMIDI"], главныйАктор: true)
    }
}
#endif
