// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import CreateMLComponents
import Foundation

extension КаталогAPI {
    mutating func б703fa7ccb5c87206acdaf0c5() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.AudioConvertingTransformer.init(targetFormat:AVFAudio.AVAudioFormat)", "AudioConvertingTransformer", "{ AudioConvertingTransformer(targetFormat: $0) } as @Sendable (AVFAudio.AVAudioFormat) -> AudioConvertingTransformer", { AudioConvertingTransformer(targetFormat: $0) } as @Sendable (AVFAudio.AVAudioFormat) -> AudioConvertingTransformer, зависимости: ["AVFAudio"])
        добавить("CreateMLComponents.AudioConvertingTransformer.targetFormat(AudioConvertingTransformer)", "AVFAudio.AVAudioFormat", "{ $0.targetFormat } as @Sendable (AudioConvertingTransformer) -> AVFAudio.AVAudioFormat", { $0.targetFormat } as @Sendable (AudioConvertingTransformer) -> AVFAudio.AVAudioFormat, зависимости: ["AVFAudio"])
        добавить("CreateMLComponents.AudioPreprocessingError.incompatibleTargetFormatForConversion(inputFormat:AVFAudio.AVAudioFormat,targetFormat:AVFAudio.AVAudioFormat)", "AudioPreprocessingError", "{ AudioPreprocessingError.incompatibleTargetFormatForConversion(inputFormat: $0, targetFormat: $1) } as @Sendable (AVFAudio.AVAudioFormat, AVFAudio.AVAudioFormat) -> AudioPreprocessingError", { AudioPreprocessingError.incompatibleTargetFormatForConversion(inputFormat: $0, targetFormat: $1) } as @Sendable (AVFAudio.AVAudioFormat, AVFAudio.AVAudioFormat) -> AudioPreprocessingError, зависимости: ["AVFAudio"])
    }
}
