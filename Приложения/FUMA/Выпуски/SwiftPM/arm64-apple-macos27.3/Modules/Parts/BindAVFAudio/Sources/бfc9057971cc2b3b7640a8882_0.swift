// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfc9057971cc2b3b7640a8882_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.enableAdvancedDucking(AVAudioVoiceProcessingOtherAudioDuckingConfiguration)", "ObjectiveC.ObjCBool", "{ $0.enableAdvancedDucking } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration) -> ObjectiveC.ObjCBool", { $0.enableAdvancedDucking } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration) -> ObjectiveC.ObjCBool, зависимости: ["ObjectiveC"])
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.init(enableAdvancedDucking:ObjectiveC.ObjCBool,duckingLevel:AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level)", "AVAudioVoiceProcessingOtherAudioDuckingConfiguration", "{ AVAudioVoiceProcessingOtherAudioDuckingConfiguration(enableAdvancedDucking: $0, duckingLevel: $1) } as @Sendable (ObjectiveC.ObjCBool, AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> AVAudioVoiceProcessingOtherAudioDuckingConfiguration", { AVAudioVoiceProcessingOtherAudioDuckingConfiguration(enableAdvancedDucking: $0, duckingLevel: $1) } as @Sendable (ObjectiveC.ObjCBool, AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> AVAudioVoiceProcessingOtherAudioDuckingConfiguration, зависимости: ["ObjectiveC"])
    }
}
#endif
