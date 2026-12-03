// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9c5d80156c4b89052513ee3c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAudioUnitProperty_SpatialMixerEnableHeadTracking() get", "AudioUnitPropertyID", "{ AudioToolbox.kAudioUnitProperty_SpatialMixerEnableHeadTracking } as @Sendable () -> AudioUnitPropertyID", { AudioToolbox.kAudioUnitProperty_SpatialMixerEnableHeadTracking } as @Sendable () -> AudioUnitPropertyID)
    }
}
#endif
