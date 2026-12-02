// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import ObjectiveC

extension КаталогAPI {
    mutating func бfc9057971cc2b3b7640a8882() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.enableAdvancedDucking(AVAudioVoiceProcessingOtherAudioDuckingConfiguration)", "ObjectiveC.ObjCBool", "{ $0.enableAdvancedDucking } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration) -> ObjectiveC.ObjCBool", { $0.enableAdvancedDucking } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration) -> ObjectiveC.ObjCBool, зависимости: ["ObjectiveC"])
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.init(enableAdvancedDucking:ObjectiveC.ObjCBool,duckingLevel:AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level)", "AVAudioVoiceProcessingOtherAudioDuckingConfiguration", "{ AVAudioVoiceProcessingOtherAudioDuckingConfiguration(enableAdvancedDucking: $0, duckingLevel: $1) } as @Sendable (ObjectiveC.ObjCBool, AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> AVAudioVoiceProcessingOtherAudioDuckingConfiguration", { AVAudioVoiceProcessingOtherAudioDuckingConfiguration(enableAdvancedDucking: $0, duckingLevel: $1) } as @Sendable (ObjectiveC.ObjCBool, AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> AVAudioVoiceProcessingOtherAudioDuckingConfiguration, зависимости: ["ObjectiveC"])
    }
}
