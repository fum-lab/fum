// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import MediaToolbox

extension КаталогAPI {
    mutating func б2527b8bf7e6bdc35a75f1e06() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAudioMixInputParameters.audioTapProcessor(AVAudioMixInputParameters)", "MediaToolbox.MTAudioProcessingTap?", "{ $0.audioTapProcessor } as @MainActor @Sendable (AVAudioMixInputParameters) -> MediaToolbox.MTAudioProcessingTap?", { $0.audioTapProcessor } as @MainActor @Sendable (AVAudioMixInputParameters) -> MediaToolbox.MTAudioProcessingTap?, зависимости: ["MediaToolbox"], главныйАктор: true)
        добавить("AVFoundation.AVMutableAudioMixInputParameters.audioTapProcessor(AVMutableAudioMixInputParameters)", "MediaToolbox.MTAudioProcessingTap?", "{ $0.audioTapProcessor } as @MainActor @Sendable (AVMutableAudioMixInputParameters) -> MediaToolbox.MTAudioProcessingTap?", { $0.audioTapProcessor } as @MainActor @Sendable (AVMutableAudioMixInputParameters) -> MediaToolbox.MTAudioProcessingTap?, зависимости: ["MediaToolbox"], главныйАктор: true)
        добавитьИзменение("AVFoundation.AVMutableAudioMixInputParameters.audioTapProcessor(AVMutableAudioMixInputParameters,MediaToolbox.MTAudioProcessingTap?) set", "Void", "{ $0.audioTapProcessor = $1 } as @MainActor @Sendable (inout AVMutableAudioMixInputParameters, MediaToolbox.MTAudioProcessingTap?) -> Void", { $0.audioTapProcessor = $1 } as @MainActor @Sendable (inout AVMutableAudioMixInputParameters, MediaToolbox.MTAudioProcessingTap?) -> Void, зависимости: ["MediaToolbox"], главныйАктор: true)
    }
}
