// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation

extension КаталогAPI {
    mutating func б0bf652a3ba4db7e2e532b8f5() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioSession.renderingMode(AVAudioSession)", "AVAudioSession.RenderingMode", "{ $0.renderingMode } as @Sendable (AVAudioSession) -> AVAudioSession.RenderingMode", { $0.renderingMode } as @Sendable (AVAudioSession) -> AVAudioSession.RenderingMode)
        добавить("AVFAudio.AVAudioSession.supportedOutputChannelLayouts(AVAudioSession)", "[AVAudioChannelLayout]", "{ $0.supportedOutputChannelLayouts } as @Sendable (AVAudioSession) -> [AVAudioChannelLayout]", { $0.supportedOutputChannelLayouts } as @Sendable (AVAudioSession) -> [AVAudioChannelLayout])
        добавить("AVFAudio.AVAudioSessionInterruptionOptionKey() get", "String", "{ AVFAudio.AVAudioSessionInterruptionOptionKey } as @Sendable () -> String", { AVFAudio.AVAudioSessionInterruptionOptionKey } as @Sendable () -> String)
        добавить("AVFAudio.AVAudioSessionInterruptionReasonKey() get", "String", "{ AVFAudio.AVAudioSessionInterruptionReasonKey } as @Sendable () -> String", { AVFAudio.AVAudioSessionInterruptionReasonKey } as @Sendable () -> String)
        добавить("AVFAudio.AVAudioSessionInterruptionTypeKey() get", "String", "{ AVFAudio.AVAudioSessionInterruptionTypeKey } as @Sendable () -> String", { AVFAudio.AVAudioSessionInterruptionTypeKey } as @Sendable () -> String)
        добавить("AVFAudio.AVAudioSessionRenderingModeNewRenderingModeKey() get", "String", "{ AVFAudio.AVAudioSessionRenderingModeNewRenderingModeKey } as @Sendable () -> String", { AVFAudio.AVAudioSessionRenderingModeNewRenderingModeKey } as @Sendable () -> String)
    }
}
