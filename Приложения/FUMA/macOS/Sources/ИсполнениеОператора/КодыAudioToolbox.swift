// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAudioToolbox() {
        часть0()
        часть48()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("AudioToolbox.AU3DMixerAttenuationCurve.rawValue(AU3DMixerAttenuationCurve)", "UInt32", "{ $0.rawValue } as @Sendable (AU3DMixerAttenuationCurve) -> UInt32", { $0.rawValue } as @Sendable (AU3DMixerAttenuationCurve) -> UInt32)
        добавить("AudioToolbox.AU3DMixerRenderingFlags.rawValue(AU3DMixerRenderingFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AU3DMixerRenderingFlags) -> UInt32", { $0.rawValue } as @Sendable (AU3DMixerRenderingFlags) -> UInt32)
        добавить("AudioToolbox.AUAudioMixRenderingStyle.rawValue(AUAudioMixRenderingStyle)", "UInt32", "{ $0.rawValue } as @Sendable (AUAudioMixRenderingStyle) -> UInt32", { $0.rawValue } as @Sendable (AUAudioMixRenderingStyle) -> UInt32)
        добавить("AudioToolbox.AUAudioUnitBusType.rawValue(AUAudioUnitBusType)", "Int", "{ $0.rawValue } as @Sendable (AUAudioUnitBusType) -> Int", { $0.rawValue } as @Sendable (AUAudioUnitBusType) -> Int)
        добавить("AudioToolbox.AUHostTransportStateFlags.rawValue(AUHostTransportStateFlags)", "UInt", "{ $0.rawValue } as @Sendable (AUHostTransportStateFlags) -> UInt", { $0.rawValue } as @Sendable (AUHostTransportStateFlags) -> UInt)
        добавить("AudioToolbox.AUParameterAutomationEventType.rawValue(AUParameterAutomationEventType)", "UInt32", "{ $0.rawValue } as @Sendable (AUParameterAutomationEventType) -> UInt32", { $0.rawValue } as @Sendable (AUParameterAutomationEventType) -> UInt32)
        добавить("AudioToolbox.AUParameterEventType.rawValue(AUParameterEventType)", "UInt32", "{ $0.rawValue } as @Sendable (AUParameterEventType) -> UInt32", { $0.rawValue } as @Sendable (AUParameterEventType) -> UInt32)
        добавить("AudioToolbox.AUParameterMIDIMappingFlags.rawValue(AUParameterMIDIMappingFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AUParameterMIDIMappingFlags) -> UInt32", { $0.rawValue } as @Sendable (AUParameterMIDIMappingFlags) -> UInt32)
        добавить("AudioToolbox.AURenderEventType.rawValue(AURenderEventType)", "UInt8", "{ $0.rawValue } as @Sendable (AURenderEventType) -> UInt8", { $0.rawValue } as @Sendable (AURenderEventType) -> UInt8)
        добавить("AudioToolbox.AUReverbRoomType.rawValue(AUReverbRoomType)", "UInt32", "{ $0.rawValue } as @Sendable (AUReverbRoomType) -> UInt32", { $0.rawValue } as @Sendable (AUReverbRoomType) -> UInt32)
        добавить("AudioToolbox.AUScheduledAudioSliceFlags.rawValue(AUScheduledAudioSliceFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AUScheduledAudioSliceFlags) -> UInt32", { $0.rawValue } as @Sendable (AUScheduledAudioSliceFlags) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerAttenuationCurve.rawValue(AUSpatialMixerAttenuationCurve)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerAttenuationCurve) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerAttenuationCurve) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerOutputType.rawValue(AUSpatialMixerOutputType)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerOutputType) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerOutputType) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.rawValue(AUSpatialMixerPersonalizedHRTFMode)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerPersonalizedHRTFMode) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerPersonalizedHRTFMode) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerPointSourceInHeadMode.rawValue(AUSpatialMixerPointSourceInHeadMode)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerPointSourceInHeadMode) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerPointSourceInHeadMode) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerRenderingFlags.rawValue(AUSpatialMixerRenderingFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerRenderingFlags) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerRenderingFlags) -> UInt32)
        добавить("AudioToolbox.AUSpatialMixerSourceMode.rawValue(AUSpatialMixerSourceMode)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatialMixerSourceMode) -> UInt32", { $0.rawValue } as @Sendable (AUSpatialMixerSourceMode) -> UInt32)
        добавить("AudioToolbox.AUSpatializationAlgorithm.rawValue(AUSpatializationAlgorithm)", "UInt32", "{ $0.rawValue } as @Sendable (AUSpatializationAlgorithm) -> UInt32", { $0.rawValue } as @Sendable (AUSpatializationAlgorithm) -> UInt32)
        добавить("AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.rawValue(AUVoiceIOOtherAudioDuckingLevel)", "UInt32", "{ $0.rawValue } as @Sendable (AUVoiceIOOtherAudioDuckingLevel) -> UInt32", { $0.rawValue } as @Sendable (AUVoiceIOOtherAudioDuckingLevel) -> UInt32)
        добавить("AudioToolbox.AUVoiceIOSpeechActivityEvent.rawValue(AUVoiceIOSpeechActivityEvent)", "UInt32", "{ $0.rawValue } as @Sendable (AUVoiceIOSpeechActivityEvent) -> UInt32", { $0.rawValue } as @Sendable (AUVoiceIOSpeechActivityEvent) -> UInt32)
        добавить("AudioToolbox.AudioBalanceFadeType.rawValue(AudioBalanceFadeType)", "UInt32", "{ $0.rawValue } as @Sendable (AudioBalanceFadeType) -> UInt32", { $0.rawValue } as @Sendable (AudioBalanceFadeType) -> UInt32)
        добавить("AudioToolbox.AudioBytePacketTranslationFlags.rawValue(AudioBytePacketTranslationFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioBytePacketTranslationFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioBytePacketTranslationFlags) -> UInt32)
        добавить("AudioToolbox.AudioComponentFlags.rawValue(AudioComponentFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioComponentFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioComponentFlags) -> UInt32)
        добавить("AudioToolbox.AudioComponentInstantiationOptions.rawValue(AudioComponentInstantiationOptions)", "UInt32", "{ $0.rawValue } as @Sendable (AudioComponentInstantiationOptions) -> UInt32", { $0.rawValue } as @Sendable (AudioComponentInstantiationOptions) -> UInt32)
        добавить("AudioToolbox.AudioComponentValidationResult.rawValue(AudioComponentValidationResult)", "UInt32", "{ $0.rawValue } as @Sendable (AudioComponentValidationResult) -> UInt32", { $0.rawValue } as @Sendable (AudioComponentValidationResult) -> UInt32)
        добавить("AudioToolbox.AudioConverterOptions.rawValue(AudioConverterOptions)", "UInt32", "{ $0.rawValue } as @Sendable (AudioConverterOptions) -> UInt32", { $0.rawValue } as @Sendable (AudioConverterOptions) -> UInt32)
        добавить("AudioToolbox.AudioFileFlags.rawValue(AudioFileFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioFileFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioFileFlags) -> UInt32)
        добавить("AudioToolbox.AudioFilePermissions.rawValue(AudioFilePermissions)", "Int8", "{ $0.rawValue } as @Sendable (AudioFilePermissions) -> Int8", { $0.rawValue } as @Sendable (AudioFilePermissions) -> Int8)
        добавить("AudioToolbox.AudioFileRegionFlags.rawValue(AudioFileRegionFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioFileRegionFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioFileRegionFlags) -> UInt32)
        добавить("AudioToolbox.AudioFileStreamParseFlags.rawValue(AudioFileStreamParseFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioFileStreamParseFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioFileStreamParseFlags) -> UInt32)
        добавить("AudioToolbox.AudioFileStreamPropertyFlags.rawValue(AudioFileStreamPropertyFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioFileStreamPropertyFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioFileStreamPropertyFlags) -> UInt32)
        добавить("AudioToolbox.AudioFileStreamSeekFlags.rawValue(AudioFileStreamSeekFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioFileStreamSeekFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioFileStreamSeekFlags) -> UInt32)
        добавить("AudioToolbox.AudioPanningMode.rawValue(AudioPanningMode)", "UInt32", "{ $0.rawValue } as @Sendable (AudioPanningMode) -> UInt32", { $0.rawValue } as @Sendable (AudioPanningMode) -> UInt32)
        добавить("AudioToolbox.AudioQueueProcessingTapFlags.rawValue(AudioQueueProcessingTapFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioQueueProcessingTapFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioQueueProcessingTapFlags) -> UInt32)
        добавить("AudioToolbox.AudioSettingsFlags.rawValue(AudioSettingsFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioSettingsFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioSettingsFlags) -> UInt32)
        добавить("AudioToolbox.AudioUnitEventType.rawValue(AudioUnitEventType)", "UInt32", "{ $0.rawValue } as @Sendable (AudioUnitEventType) -> UInt32", { $0.rawValue } as @Sendable (AudioUnitEventType) -> UInt32)
        добавить("AudioToolbox.AudioUnitParameterOptions.rawValue(AudioUnitParameterOptions)", "UInt32", "{ $0.rawValue } as @Sendable (AudioUnitParameterOptions) -> UInt32", { $0.rawValue } as @Sendable (AudioUnitParameterOptions) -> UInt32)
        добавить("AudioToolbox.AudioUnitParameterUnit.rawValue(AudioUnitParameterUnit)", "UInt32", "{ $0.rawValue } as @Sendable (AudioUnitParameterUnit) -> UInt32", { $0.rawValue } as @Sendable (AudioUnitParameterUnit) -> UInt32)
        добавить("AudioToolbox.AudioUnitRemoteControlEvent.rawValue(AudioUnitRemoteControlEvent)", "UInt32", "{ $0.rawValue } as @Sendable (AudioUnitRemoteControlEvent) -> UInt32", { $0.rawValue } as @Sendable (AudioUnitRemoteControlEvent) -> UInt32)
        добавить("AudioToolbox.AudioUnitRenderActionFlags.rawValue(AudioUnitRenderActionFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioUnitRenderActionFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioUnitRenderActionFlags) -> UInt32)
        добавить("AudioToolbox.CAClockMessage.rawValue(CAClockMessage)", "UInt32", "{ $0.rawValue } as @Sendable (CAClockMessage) -> UInt32", { $0.rawValue } as @Sendable (CAClockMessage) -> UInt32)
        добавить("AudioToolbox.CAClockPropertyID.rawValue(CAClockPropertyID)", "UInt32", "{ $0.rawValue } as @Sendable (CAClockPropertyID) -> UInt32", { $0.rawValue } as @Sendable (CAClockPropertyID) -> UInt32)
        добавить("AudioToolbox.CAClockSyncMode.rawValue(CAClockSyncMode)", "UInt32", "{ $0.rawValue } as @Sendable (CAClockSyncMode) -> UInt32", { $0.rawValue } as @Sendable (CAClockSyncMode) -> UInt32)
        добавить("AudioToolbox.CAClockTimeFormat.rawValue(CAClockTimeFormat)", "UInt32", "{ $0.rawValue } as @Sendable (CAClockTimeFormat) -> UInt32", { $0.rawValue } as @Sendable (CAClockTimeFormat) -> UInt32)
        добавить("AudioToolbox.CAClockTimebase.rawValue(CAClockTimebase)", "UInt32", "{ $0.rawValue } as @Sendable (CAClockTimebase) -> UInt32", { $0.rawValue } as @Sendable (CAClockTimebase) -> UInt32)
        добавить("AudioToolbox.CAFFormatFlags.rawValue(CAFFormatFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CAFFormatFlags) -> UInt32", { $0.rawValue } as @Sendable (CAFFormatFlags) -> UInt32)
        добавить("AudioToolbox.CAFRegionFlags.rawValue(CAFRegionFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CAFRegionFlags) -> UInt32", { $0.rawValue } as @Sendable (CAFRegionFlags) -> UInt32)
        добавить("AudioToolbox.MusicSequenceFileFlags.rawValue(MusicSequenceFileFlags)", "UInt32", "{ $0.rawValue } as @Sendable (MusicSequenceFileFlags) -> UInt32", { $0.rawValue } as @Sendable (MusicSequenceFileFlags) -> UInt32)
    }

    @available(macOS 27.3, *)
    private mutating func часть48() {
        добавить("AudioToolbox.MusicSequenceFileTypeID.rawValue(MusicSequenceFileTypeID)", "UInt32", "{ $0.rawValue } as @Sendable (MusicSequenceFileTypeID) -> UInt32", { $0.rawValue } as @Sendable (MusicSequenceFileTypeID) -> UInt32)
        добавить("AudioToolbox.MusicSequenceLoadFlags.rawValue(MusicSequenceLoadFlags)", "UInt32", "{ $0.rawValue } as @Sendable (MusicSequenceLoadFlags) -> UInt32", { $0.rawValue } as @Sendable (MusicSequenceLoadFlags) -> UInt32)
        добавить("AudioToolbox.MusicSequenceType.rawValue(MusicSequenceType)", "UInt32", "{ $0.rawValue } as @Sendable (MusicSequenceType) -> UInt32", { $0.rawValue } as @Sendable (MusicSequenceType) -> UInt32)
    }
}
#endif
