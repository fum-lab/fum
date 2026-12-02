// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import CoreAudioTypes
import Foundation

extension КаталогAPI {
    mutating func модуль4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioChannelLayout.init(layoutTag:CoreAudioTypes.AudioChannelLayoutTag)", "AVAudioChannelLayout?", "{ AVAudioChannelLayout(layoutTag: $0) } as @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> AVAudioChannelLayout?", { AVAudioChannelLayout(layoutTag: $0) } as @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> AVAudioChannelLayout?, зависимости: ["CoreAudioTypes"])
        добавить("AVFAudio.AVAudioChannelLayout.layoutTag(AVAudioChannelLayout)", "CoreAudioTypes.AudioChannelLayoutTag", "{ $0.layoutTag } as @Sendable (AVAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag", { $0.layoutTag } as @Sendable (AVAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag, зависимости: ["CoreAudioTypes"])
        добавить("AVFAudio.AVAudioSessionChannelDescription.channelLabel(AVAudioSessionChannelDescription)", "CoreAudioTypes.AudioChannelLabel", "{ $0.channelLabel } as @Sendable (AVAudioSessionChannelDescription) -> CoreAudioTypes.AudioChannelLabel", { $0.channelLabel } as @Sendable (AVAudioSessionChannelDescription) -> CoreAudioTypes.AudioChannelLabel, зависимости: ["CoreAudioTypes"])
    }
}
