// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcaa5428e5ee8a2d5068cd663_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.rawAttachmentValueRepresentation(AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
