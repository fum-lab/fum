// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AVFAudio
import Darwin
import Foundation

@MainActor func примерAVFAudio(_ числа: inout [String: String]) {
    let _: Int32.Type = Darwin.OSStatus.self
    числа["AVFAudio.AVAudio3DMixingPointSourceInHeadMode.init(rawValue:Int)"] = String(AVAudio3DMixingPointSourceInHeadMode.bypass.rawValue as Int)
    числа["AVFAudio.AVAudio3DMixingRenderingAlgorithm.init(rawValue:Int)"] = String(AVAudio3DMixingRenderingAlgorithm.HRTF.rawValue as Int)
    числа["AVFAudio.AVAudio3DMixingSourceMode.init(rawValue:Int)"] = String(AVAudio3DMixingSourceMode.ambienceBed.rawValue as Int)
    числа["AVFAudio.AVAudioApplication.MicrophoneInjectionPermission.init(rawValue:Int)"] = String(AVAudioApplication.MicrophoneInjectionPermission.denied.rawValue as Int)
    числа["AVFAudio.AVAudioApplication.recordPermission.init(rawValue:Int)"] = String(AVAudioApplication.recordPermission.denied.rawValue as Int)
    числа["AVFAudio.AVAudioCommonFormat.init(rawValue:UInt)"] = String(AVAudioCommonFormat.otherFormat.rawValue as UInt)
    числа["AVFAudio.AVAudioContentSource.init(rawValue:Int)"] = String(AVAudioContentSource.alarm_Spatial.rawValue as Int)
    числа["AVFAudio.AVAudioConverterInputStatus.init(rawValue:Int)"] = String(AVAudioConverterInputStatus.endOfStream.rawValue as Int)
    числа["AVFAudio.AVAudioConverterOutputStatus.init(rawValue:Int)"] = String(AVAudioConverterOutputStatus.endOfStream.rawValue as Int)
    числа["AVFAudio.AVAudioConverterPrimeMethod.init(rawValue:Int)"] = String(AVAudioConverterPrimeMethod.none.rawValue as Int)
    числа["AVFAudio.AVAudioDynamicRangeControlConfiguration.init(rawValue:Int)"] = String(AVAudioDynamicRangeControlConfiguration.capture.rawValue as Int)
    числа["AVFAudio.AVAudioEngineManualRenderingError.init(rawValue:Darwin.OSStatus)"] = String(AVAudioEngineManualRenderingError.initialized.rawValue as Int32)
    числа["AVFAudio.AVAudioEngineManualRenderingMode.init(rawValue:Int)"] = String(AVAudioEngineManualRenderingMode.offline.rawValue as Int)
    числа["AVFAudio.AVAudioEngineManualRenderingStatus.init(rawValue:Int)"] = String(AVAudioEngineManualRenderingStatus.cannotDoInCurrentContext.rawValue as Int)
    числа["AVFAudio.AVAudioEnvironmentDistanceAttenuationModel.init(rawValue:Int)"] = String(AVAudioEnvironmentDistanceAttenuationModel.exponential.rawValue as Int)
    числа["AVFAudio.AVAudioEnvironmentOutputType.init(rawValue:Int)"] = String(AVAudioEnvironmentOutputType.auto.rawValue as Int)
    числа["AVFAudio.AVAudioPlayerNodeBufferOptions.init(rawValue:UInt)"] = String(AVAudioPlayerNodeBufferOptions.interrupts.rawValue as UInt)
    числа["AVFAudio.AVAudioPlayerNodeCompletionCallbackType.init(rawValue:Int)"] = String(AVAudioPlayerNodeCompletionCallbackType.dataConsumed.rawValue as Int)
    числа["AVFAudio.AVAudioQuality.init(rawValue:Int)"] = String(AVAudioQuality.high.rawValue as Int)
    числа["AVFAudio.AVAudioRoutingArbiter.Category.init(rawValue:Int)"] = String(AVAudioRoutingArbiter.Category.playAndRecord.rawValue as Int)
    числа["AVFAudio.AVAudioSessionActivationOptions.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in AVAudioSessionActivationOptions(rawValue: n).rawValue }
    числа["AVFAudio.AVAudioSessionDeactivationOptions.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in AVAudioSessionDeactivationOptions(rawValue: n).rawValue }
    числа["AVFAudio.AVAudioUnitDistortionPreset.init(rawValue:Int)"] = String(AVAudioUnitDistortionPreset.drumsBitBrush.rawValue as Int)
    числа["AVFAudio.AVAudioUnitEQFilterType.init(rawValue:Int)"] = String(AVAudioUnitEQFilterType.bandPass.rawValue as Int)
    числа["AVFAudio.AVAudioUnitReverbPreset.init(rawValue:Int)"] = String(AVAudioUnitReverbPreset.cathedral.rawValue as Int)
    числа["AVFAudio.AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.init(rawValue:Int)"] = String(AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level.max.rawValue as Int)
    числа["AVFAudio.AVAudioVoiceProcessingSpeechActivityEvent.init(rawValue:Int)"] = String(AVAudioVoiceProcessingSpeechActivityEvent.ended.rawValue as Int)
    числа["AVFAudio.AVMIDIControlChangeEvent.MessageType.init(rawValue:Int)"] = String(AVMIDIControlChangeEvent.MessageType.RPN_LSB.rawValue as Int)
    числа["AVFAudio.AVMIDIMetaEvent.EventType.init(rawValue:Int)"] = String(AVMIDIMetaEvent.EventType.copyright.rawValue as Int)
    числа["AVFAudio.AVMusicSequenceLoadOptions.init(rawValue:UInt)"] = String(AVMusicSequenceLoadOptions.smf_ChannelsToTracks.rawValue as UInt)
    числа["AVFAudio.AVMusicTrackLoopCount.init(rawValue:Int)"] = String(AVMusicTrackLoopCount.forever.rawValue as Int)
    числа["AVFAudio.AVSpeechBoundary.init(rawValue:Int)"] = String(AVSpeechBoundary.immediate.rawValue as Int)
    числа["AVFAudio.AVSpeechSynthesisMarker.Mark.init(rawValue:Int)"] = String(AVSpeechSynthesisMarker.Mark.bookmark.rawValue as Int)
    числа["AVFAudio.AVSpeechSynthesisVoice.Traits.init(rawValue:UInt)"] = String(AVSpeechSynthesisVoice.Traits.isNoveltyVoice.rawValue as UInt)
    числа["AVFAudio.AVSpeechSynthesisVoiceGender.init(rawValue:Int)"] = String(AVSpeechSynthesisVoiceGender.female.rawValue as Int)
    числа["AVFAudio.AVSpeechSynthesisVoiceQuality.init(rawValue:Int)"] = String(AVSpeechSynthesisVoiceQuality.enhanced.rawValue as Int)
    числа["AVFAudio.AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus.init(rawValue:UInt)"] = String(AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus.authorized.rawValue as UInt)
}
