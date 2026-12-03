// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import CoreAudioTypes
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б23c36c69920de2d39c5f7b15_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioChannelLayout.init(layoutTag:CoreAudioTypes.AudioChannelLayoutTag)", "AVAudioChannelLayout?", "{ AVAudioChannelLayout(layoutTag: $0) } as @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> AVAudioChannelLayout?", { AVAudioChannelLayout(layoutTag: $0) } as @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> AVAudioChannelLayout?, зависимости: ["CoreAudioTypes"])
        добавить("AVFAudio.AVAudioChannelLayout.layoutTag(AVAudioChannelLayout)", "CoreAudioTypes.AudioChannelLayoutTag", "{ $0.layoutTag } as @Sendable (AVAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag", { $0.layoutTag } as @Sendable (AVAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag, зависимости: ["CoreAudioTypes"])
    }
}
#endif
