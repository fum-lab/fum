// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Darwin
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAVFAudio() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AVFAudio.AVAudio3DMixingPointSourceInHeadMode.rawValue(AVAudio3DMixingPointSourceInHeadMode)", "Int", "{ $0.rawValue } as @Sendable (AVAudio3DMixingPointSourceInHeadMode) -> Int", { $0.rawValue } as @Sendable (AVAudio3DMixingPointSourceInHeadMode) -> Int)
        добавить("AVFAudio.AVAudio3DMixingRenderingAlgorithm.rawValue(AVAudio3DMixingRenderingAlgorithm)", "Int", "{ $0.rawValue } as @Sendable (AVAudio3DMixingRenderingAlgorithm) -> Int", { $0.rawValue } as @Sendable (AVAudio3DMixingRenderingAlgorithm) -> Int)
        добавить("AVFAudio.AVAudio3DMixingSourceMode.rawValue(AVAudio3DMixingSourceMode)", "Int", "{ $0.rawValue } as @Sendable (AVAudio3DMixingSourceMode) -> Int", { $0.rawValue } as @Sendable (AVAudio3DMixingSourceMode) -> Int)
        добавить("AVFAudio.AVAudioApplication.MicrophoneInjectionPermission.rawValue(AVAudioApplication.MicrophoneInjectionPermission)", "Int", "{ $0.rawValue } as @Sendable (AVAudioApplication.MicrophoneInjectionPermission) -> Int", { $0.rawValue } as @Sendable (AVAudioApplication.MicrophoneInjectionPermission) -> Int)
        добавить("AVFAudio.AVAudioApplication.recordPermission.rawValue(AVAudioApplication.recordPermission)", "Int", "{ $0.rawValue } as @Sendable (AVAudioApplication.recordPermission) -> Int", { $0.rawValue } as @Sendable (AVAudioApplication.recordPermission) -> Int)
        добавить("AVFAudio.AVAudioCommonFormat.rawValue(AVAudioCommonFormat)", "UInt", "{ $0.rawValue } as @Sendable (AVAudioCommonFormat) -> UInt", { $0.rawValue } as @Sendable (AVAudioCommonFormat) -> UInt)
        добавить("AVFAudio.AVAudioContentSource.rawValue(AVAudioContentSource)", "Int", "{ $0.rawValue } as @Sendable (AVAudioContentSource) -> Int", { $0.rawValue } as @Sendable (AVAudioContentSource) -> Int)
        добавить("AVFAudio.AVAudioConverterInputStatus.rawValue(AVAudioConverterInputStatus)", "Int", "{ $0.rawValue } as @Sendable (AVAudioConverterInputStatus) -> Int", { $0.rawValue } as @Sendable (AVAudioConverterInputStatus) -> Int)
        добавить("AVFAudio.AVAudioConverterOutputStatus.rawValue(AVAudioConverterOutputStatus)", "Int", "{ $0.rawValue } as @Sendable (AVAudioConverterOutputStatus) -> Int", { $0.rawValue } as @Sendable (AVAudioConverterOutputStatus) -> Int)
        добавить("AVFAudio.AVAudioConverterPrimeMethod.rawValue(AVAudioConverterPrimeMethod)", "Int", "{ $0.rawValue } as @Sendable (AVAudioConverterPrimeMethod) -> Int", { $0.rawValue } as @Sendable (AVAudioConverterPrimeMethod) -> Int)
        добавить("AVFAudio.AVAudioDynamicRangeControlConfiguration.rawValue(AVAudioDynamicRangeControlConfiguration)", "Int", "{ $0.rawValue } as @Sendable (AVAudioDynamicRangeControlConfiguration) -> Int", { $0.rawValue } as @Sendable (AVAudioDynamicRangeControlConfiguration) -> Int)
        добавить("AVFAudio.AVAudioEngineManualRenderingError.rawValue(AVAudioEngineManualRenderingError)", "Int32", "{ $0.rawValue } as @Sendable (AVAudioEngineManualRenderingError) -> Int32", { $0.rawValue } as @Sendable (AVAudioEngineManualRenderingError) -> Int32)
        добавить("AVFAudio.AVAudioEngineManualRenderingMode.rawValue(AVAudioEngineManualRenderingMode)", "Int", "{ $0.rawValue } as @Sendable (AVAudioEngineManualRenderingMode) -> Int", { $0.rawValue } as @Sendable (AVAudioEngineManualRenderingMode) -> Int)
        добавить("AVFAudio.AVAudioEngineManualRenderingStatus.rawValue(AVAudioEngineManualRenderingStatus)", "Int", "{ $0.rawValue } as @Sendable (AVAudioEngineManualRenderingStatus) -> Int", { $0.rawValue } as @Sendable (AVAudioEngineManualRenderingStatus) -> Int)
        добавить("AVFAudio.AVAudioEnvironmentDistanceAttenuationModel.rawValue(AVAudioEnvironmentDistanceAttenuationModel)", "Int", "{ $0.rawValue } as @Sendable (AVAudioEnvironmentDistanceAttenuationModel) -> Int", { $0.rawValue } as @Sendable (AVAudioEnvironmentDistanceAttenuationModel) -> Int)
        добавить("AVFAudio.AVAudioEnvironmentOutputType.rawValue(AVAudioEnvironmentOutputType)", "Int", "{ $0.rawValue } as @Sendable (AVAudioEnvironmentOutputType) -> Int", { $0.rawValue } as @Sendable (AVAudioEnvironmentOutputType) -> Int)
        добавить("AVFAudio.AVAudioPlayerNodeBufferOptions.rawValue(AVAudioPlayerNodeBufferOptions)", "UInt", "{ $0.rawValue } as @Sendable (AVAudioPlayerNodeBufferOptions) -> UInt", { $0.rawValue } as @Sendable (AVAudioPlayerNodeBufferOptions) -> UInt)
        добавить("AVFAudio.AVAudioPlayerNodeCompletionCallbackType.rawValue(AVAudioPlayerNodeCompletionCallbackType)", "Int", "{ $0.rawValue } as @Sendable (AVAudioPlayerNodeCompletionCallbackType) -> Int", { $0.rawValue } as @Sendable (AVAudioPlayerNodeCompletionCallbackType) -> Int)
        добавить("AVFAudio.AVAudioQuality.rawValue(AVAudioQuality)", "Int", "{ $0.rawValue } as @Sendable (AVAudioQuality) -> Int", { $0.rawValue } as @Sendable (AVAudioQuality) -> Int)
        добавить("AVFAudio.AVAudioRoutingArbiter.Category.rawValue(AVAudioRoutingArbiter.Category)", "Int", "{ $0.rawValue } as @Sendable (AVAudioRoutingArbiter.Category) -> Int", { $0.rawValue } as @Sendable (AVAudioRoutingArbiter.Category) -> Int)
        добавить("AVFAudio.AVAudioSequencer.InfoDictionaryKey.rawValue(AVAudioSequencer.InfoDictionaryKey)", "String", "{ $0.rawValue } as @Sendable (AVAudioSequencer.InfoDictionaryKey) -> String", { $0.rawValue } as @Sendable (AVAudioSequencer.InfoDictionaryKey) -> String)
        добавить("AVFAudio.AVAudioSessionActivationOptions.rawValue(AVAudioSessionActivationOptions)", "UInt", "{ $0.rawValue } as @Sendable (AVAudioSessionActivationOptions) -> UInt", { $0.rawValue } as @Sendable (AVAudioSessionActivationOptions) -> UInt)
        добавить("AVFAudio.AVAudioSessionDeactivationOptions.rawValue(AVAudioSessionDeactivationOptions)", "UInt", "{ $0.rawValue } as @Sendable (AVAudioSessionDeactivationOptions) -> UInt", { $0.rawValue } as @Sendable (AVAudioSessionDeactivationOptions) -> UInt)
        добавить("AVFAudio.AVAudioUnitDistortionPreset.rawValue(AVAudioUnitDistortionPreset)", "Int", "{ $0.rawValue } as @Sendable (AVAudioUnitDistortionPreset) -> Int", { $0.rawValue } as @Sendable (AVAudioUnitDistortionPreset) -> Int)
        добавить("AVFAudio.AVAudioUnitEQFilterType.rawValue(AVAudioUnitEQFilterType)", "Int", "{ $0.rawValue } as @Sendable (AVAudioUnitEQFilterType) -> Int", { $0.rawValue } as @Sendable (AVAudioUnitEQFilterType) -> Int)
        добавить("AVFAudio.AVAudioUnitReverbPreset.rawValue(AVAudioUnitReverbPreset)", "Int", "{ $0.rawValue } as @Sendable (AVAudioUnitReverbPreset) -> Int", { $0.rawValue } as @Sendable (AVAudioUnitReverbPreset) -> Int)
        добавить("AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.rawValue(AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level)", "Int", "{ $0.rawValue } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> Int", { $0.rawValue } as @Sendable (AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level) -> Int)
        добавить("AVFAudio.AVAudioVoiceProcessingSpeechActivityEvent.rawValue(AVAudioVoiceProcessingSpeechActivityEvent)", "Int", "{ $0.rawValue } as @Sendable (AVAudioVoiceProcessingSpeechActivityEvent) -> Int", { $0.rawValue } as @Sendable (AVAudioVoiceProcessingSpeechActivityEvent) -> Int)
        добавить("AVFAudio.AVMIDIControlChangeEvent.MessageType.rawValue(AVMIDIControlChangeEvent.MessageType)", "Int", "{ $0.rawValue } as @Sendable (AVMIDIControlChangeEvent.MessageType) -> Int", { $0.rawValue } as @Sendable (AVMIDIControlChangeEvent.MessageType) -> Int)
        добавить("AVFAudio.AVMIDIMetaEvent.EventType.rawValue(AVMIDIMetaEvent.EventType)", "Int", "{ $0.rawValue } as @Sendable (AVMIDIMetaEvent.EventType) -> Int", { $0.rawValue } as @Sendable (AVMIDIMetaEvent.EventType) -> Int)
        добавить("AVFAudio.AVMusicSequenceLoadOptions.rawValue(AVMusicSequenceLoadOptions)", "UInt", "{ $0.rawValue } as @Sendable (AVMusicSequenceLoadOptions) -> UInt", { $0.rawValue } as @Sendable (AVMusicSequenceLoadOptions) -> UInt)
        добавить("AVFAudio.AVMusicTrackLoopCount.rawValue(AVMusicTrackLoopCount)", "Int", "{ $0.rawValue } as @Sendable (AVMusicTrackLoopCount) -> Int", { $0.rawValue } as @Sendable (AVMusicTrackLoopCount) -> Int)
        добавить("AVFAudio.AVSpeechBoundary.rawValue(AVSpeechBoundary)", "Int", "{ $0.rawValue } as @Sendable (AVSpeechBoundary) -> Int", { $0.rawValue } as @Sendable (AVSpeechBoundary) -> Int)
        добавить("AVFAudio.AVSpeechSynthesisMarker.Mark.rawValue(AVSpeechSynthesisMarker.Mark)", "Int", "{ $0.rawValue } as @Sendable (AVSpeechSynthesisMarker.Mark) -> Int", { $0.rawValue } as @Sendable (AVSpeechSynthesisMarker.Mark) -> Int)
        добавить("AVFAudio.AVSpeechSynthesisVoice.Traits.rawValue(AVSpeechSynthesisVoice.Traits)", "UInt", "{ $0.rawValue } as @Sendable (AVSpeechSynthesisVoice.Traits) -> UInt", { $0.rawValue } as @Sendable (AVSpeechSynthesisVoice.Traits) -> UInt)
        добавить("AVFAudio.AVSpeechSynthesisVoiceGender.rawValue(AVSpeechSynthesisVoiceGender)", "Int", "{ $0.rawValue } as @Sendable (AVSpeechSynthesisVoiceGender) -> Int", { $0.rawValue } as @Sendable (AVSpeechSynthesisVoiceGender) -> Int)
        добавить("AVFAudio.AVSpeechSynthesisVoiceQuality.rawValue(AVSpeechSynthesisVoiceQuality)", "Int", "{ $0.rawValue } as @Sendable (AVSpeechSynthesisVoiceQuality) -> Int", { $0.rawValue } as @Sendable (AVSpeechSynthesisVoiceQuality) -> Int)
        добавить("AVFAudio.AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus.rawValue(AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus)", "UInt", "{ $0.rawValue } as @Sendable (AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus) -> UInt", { $0.rawValue } as @Sendable (AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus) -> UInt)
    }
}
#endif
