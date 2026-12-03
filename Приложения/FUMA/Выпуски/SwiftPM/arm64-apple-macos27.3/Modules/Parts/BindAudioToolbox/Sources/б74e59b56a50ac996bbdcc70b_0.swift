// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreAudio
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б74e59b56a50ac996bbdcc70b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
        добавить("AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
        добавить("AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
    }
}
#endif
