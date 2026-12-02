// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreAudio
import Foundation

extension КаталогAPI {
    mutating func б74e59b56a50ac996bbdcc70b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainBalance } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
        добавить("AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceDeviceProperty_VirtualMainVolume } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
        добавить("AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted() get", "CoreAudio.AudioObjectPropertySelector", "{ AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted } as @Sendable () -> CoreAudio.AudioObjectPropertySelector", { AudioToolbox.kAudioHardwareServiceProperty_ServiceRestarted } as @Sendable () -> CoreAudio.AudioObjectPropertySelector, зависимости: ["CoreAudio"])
    }
}
