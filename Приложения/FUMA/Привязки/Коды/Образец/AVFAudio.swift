// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AVFAudio
import Darwin
import Foundation

@MainActor func примерAVFAudio(_ значения: inout [String: String]) {
    let _: Int32.Type = Darwin.OSStatus.self
    значения["AVFAudio.AVAudio3DMixingPointSourceInHeadMode.init(rawValue:Int)"] = String(AVAudio3DMixingPointSourceInHeadMode.bypass.rawValue as Int)
    значения["AVFAudio.AVAudio3DMixingRenderingAlgorithm.init(rawValue:Int)"] = String(AVAudio3DMixingRenderingAlgorithm.HRTF.rawValue as Int)
    значения["AVFAudio.AVAudio3DMixingSourceMode.init(rawValue:Int)"] = String(AVAudio3DMixingSourceMode.ambienceBed.rawValue as Int)
    значения["AVFAudio.AVAudioApplication.MicrophoneInjectionPermission.init(rawValue:Int)"] = String(AVAudioApplication.MicrophoneInjectionPermission.denied.rawValue as Int)
    значения["AVFAudio.AVAudioApplication.recordPermission.init(rawValue:Int)"] = String(AVAudioApplication.recordPermission.denied.rawValue as Int)
    значения["AVFAudio.AVAudioCommonFormat.init(rawValue:UInt)"] = String(AVAudioCommonFormat.otherFormat.rawValue as UInt)
    значения["AVFAudio.AVAudioContentSource.init(rawValue:Int)"] = String(AVAudioContentSource.alarm_Spatial.rawValue as Int)
    значения["AVFAudio.AVAudioConverterInputStatus.init(rawValue:Int)"] = String(AVAudioConverterInputStatus.endOfStream.rawValue as Int)
    значения["AVFAudio.AVAudioConverterOutputStatus.init(rawValue:Int)"] = String(AVAudioConverterOutputStatus.endOfStream.rawValue as Int)
    значения["AVFAudio.AVAudioConverterPrimeMethod.init(rawValue:Int)"] = String(AVAudioConverterPrimeMethod.none.rawValue as Int)
    значения["AVFAudio.AVAudioDynamicRangeControlConfiguration.init(rawValue:Int)"] = String(AVAudioDynamicRangeControlConfiguration.capture.rawValue as Int)
    значения["AVFAudio.AVAudioEngineManualRenderingError.init(rawValue:Darwin.OSStatus)"] = String(AVAudioEngineManualRenderingError.initialized.rawValue as Int32)
    значения["AVFAudio.AVAudioEngineManualRenderingMode.init(rawValue:Int)"] = String(AVAudioEngineManualRenderingMode.offline.rawValue as Int)
    значения["AVFAudio.AVAudioEngineManualRenderingStatus.init(rawValue:Int)"] = String(AVAudioEngineManualRenderingStatus.cannotDoInCurrentContext.rawValue as Int)
    значения["AVFAudio.AVAudioEnvironmentDistanceAttenuationModel.init(rawValue:Int)"] = String(AVAudioEnvironmentDistanceAttenuationModel.exponential.rawValue as Int)
    значения["AVFAudio.AVAudioEnvironmentOutputType.init(rawValue:Int)"] = String(AVAudioEnvironmentOutputType.auto.rawValue as Int)
    значения["AVFAudio.AVAudioPlayerNodeBufferOptions.init(rawValue:UInt)"] = String(AVAudioPlayerNodeBufferOptions.interrupts.rawValue as UInt)
    значения["AVFAudio.AVAudioPlayerNodeCompletionCallbackType.init(rawValue:Int)"] = String(AVAudioPlayerNodeCompletionCallbackType.dataConsumed.rawValue as Int)
    значения["AVFAudio.AVAudioQuality.init(rawValue:Int)"] = String(AVAudioQuality.high.rawValue as Int)
    значения["AVFAudio.AVAudioRoutingArbiter.Category.init(rawValue:Int)"] = String(AVAudioRoutingArbiter.Category.playAndRecord.rawValue as Int)
    значения["AVFAudio.AVAudioSequencer.InfoDictionaryKey.init(rawValue:String)"] = String(AVAudioSequencer.InfoDictionaryKey.ISRC.rawValue as String)
    значения["AVFAudio.AVAudioSessionActivationOptions.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in AVAudioSessionActivationOptions(rawValue: n).rawValue }
    значения["AVFAudio.AVAudioSessionDeactivationOptions.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in AVAudioSessionDeactivationOptions(rawValue: n).rawValue }
    значения["AVFAudio.AVAudioUnitDistortionPreset.init(rawValue:Int)"] = String(AVAudioUnitDistortionPreset.drumsBitBrush.rawValue as Int)
    значения["AVFAudio.AVAudioUnitEQFilterType.init(rawValue:Int)"] = String(AVAudioUnitEQFilterType.bandPass.rawValue as Int)
    значения["AVFAudio.AVAudioUnitReverbPreset.init(rawValue:Int)"] = String(AVAudioUnitReverbPreset.cathedral.rawValue as Int)
    значения["AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.init(rawValue:Int)"] = String(AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.max.rawValue as Int)
    значения["AVFAudio.AVAudioVoiceProcessingSpeechActivityEvent.init(rawValue:Int)"] = String(AVAudioVoiceProcessingSpeechActivityEvent.ended.rawValue as Int)
    значения["AVFAudio.AVMIDIControlChangeEvent.MessageType.init(rawValue:Int)"] = String(AVMIDIControlChangeEvent.MessageType.RPN_LSB.rawValue as Int)
    значения["AVFAudio.AVMIDIMetaEvent.EventType.init(rawValue:Int)"] = String(AVMIDIMetaEvent.EventType.copyright.rawValue as Int)
    значения["AVFAudio.AVMusicSequenceLoadOptions.init(rawValue:UInt)"] = String(AVMusicSequenceLoadOptions.smf_ChannelsToTracks.rawValue as UInt)
    значения["AVFAudio.AVMusicTrackLoopCount.init(rawValue:Int)"] = String(AVMusicTrackLoopCount.forever.rawValue as Int)
    значения["AVFAudio.AVSpeechBoundary.init(rawValue:Int)"] = String(AVSpeechBoundary.immediate.rawValue as Int)
    значения["AVFAudio.AVSpeechSynthesisMarker.Mark.init(rawValue:Int)"] = String(AVSpeechSynthesisMarker.Mark.bookmark.rawValue as Int)
    значения["AVFAudio.AVSpeechSynthesisVoice.Traits.init(rawValue:UInt)"] = String(AVSpeechSynthesisVoice.Traits.isNoveltyVoice.rawValue as UInt)
    значения["AVFAudio.AVSpeechSynthesisVoiceGender.init(rawValue:Int)"] = String(AVSpeechSynthesisVoiceGender.female.rawValue as Int)
    значения["AVFAudio.AVSpeechSynthesisVoiceQuality.init(rawValue:Int)"] = String(AVSpeechSynthesisVoiceQuality.enhanced.rawValue as Int)
    значения["AVFAudio.AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus.init(rawValue:UInt)"] = String(AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus.authorized.rawValue as UInt)
}
