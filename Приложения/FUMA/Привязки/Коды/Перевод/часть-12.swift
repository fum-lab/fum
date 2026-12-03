// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AudioToolbox
import Foundation
@MainActor func часть2559(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerAttenuationCurve.k3DMixerAttenuationCurve_Exponential()", { AU3DMixerAttenuationCurve.k3DMixerAttenuationCurve_Exponential } as @Sendable () -> AU3DMixerAttenuationCurve)
    } else {
        try обработать("AudioToolbox.AU3DMixerAttenuationCurve.k3DMixerAttenuationCurve_Exponential()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerAttenuationCurve.rawValue(AU3DMixerAttenuationCurve)", { $0.rawValue } as @Sendable (AU3DMixerAttenuationCurve) -> UInt32)
    } else {
        try обработать("AudioToolbox.AU3DMixerAttenuationCurve.rawValue(AU3DMixerAttenuationCurve)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2562(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerAttenuationCurve.init(rawValue:UInt32)", { AU3DMixerAttenuationCurve(rawValue: $0) } as @Sendable (UInt32) -> AU3DMixerAttenuationCurve?)
    } else {
        try обработать("AudioToolbox.AU3DMixerAttenuationCurve.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerAttenuationCurve.rawValue(AU3DMixerAttenuationCurve)", { $0.rawValue } as @Sendable (AU3DMixerAttenuationCurve) -> UInt32)
    } else {
        try обработать("AudioToolbox.AU3DMixerAttenuationCurve.rawValue(AU3DMixerAttenuationCurve)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2565(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerRenderingFlags.k3DMixerRenderingFlags_ConstantReverbBlend()", { AU3DMixerRenderingFlags.k3DMixerRenderingFlags_ConstantReverbBlend } as @Sendable () -> AU3DMixerRenderingFlags)
    } else {
        try обработать("AudioToolbox.AU3DMixerRenderingFlags.k3DMixerRenderingFlags_ConstantReverbBlend()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerRenderingFlags.rawValue(AU3DMixerRenderingFlags)", { $0.rawValue } as @Sendable (AU3DMixerRenderingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AU3DMixerRenderingFlags.rawValue(AU3DMixerRenderingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2568(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerRenderingFlags.init(rawValue:UInt32)", { AU3DMixerRenderingFlags(rawValue: $0) } as @Sendable (UInt32) -> AU3DMixerRenderingFlags)
    } else {
        try обработать("AudioToolbox.AU3DMixerRenderingFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AU3DMixerRenderingFlags.rawValue(AU3DMixerRenderingFlags)", { $0.rawValue } as @Sendable (AU3DMixerRenderingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AU3DMixerRenderingFlags.rawValue(AU3DMixerRenderingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2571(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioMixRenderingStyle.audioMixRenderingStyle_Cinematic()", { AUAudioMixRenderingStyle.audioMixRenderingStyle_Cinematic } as @Sendable () -> AUAudioMixRenderingStyle)
    } else {
        try обработать("AudioToolbox.AUAudioMixRenderingStyle.audioMixRenderingStyle_Cinematic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioMixRenderingStyle.rawValue(AUAudioMixRenderingStyle)", { $0.rawValue } as @Sendable (AUAudioMixRenderingStyle) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUAudioMixRenderingStyle.rawValue(AUAudioMixRenderingStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2574(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioMixRenderingStyle.init(rawValue:UInt32)", { AUAudioMixRenderingStyle(rawValue: $0) } as @Sendable (UInt32) -> AUAudioMixRenderingStyle?)
    } else {
        try обработать("AudioToolbox.AUAudioMixRenderingStyle.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioMixRenderingStyle.rawValue(AUAudioMixRenderingStyle)", { $0.rawValue } as @Sendable (AUAudioMixRenderingStyle) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUAudioMixRenderingStyle.rawValue(AUAudioMixRenderingStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2577(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioUnitBusType.input()", { AUAudioUnitBusType.input } as @Sendable () -> AUAudioUnitBusType)
    } else {
        try обработать("AudioToolbox.AUAudioUnitBusType.input()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioUnitBusType.rawValue(AUAudioUnitBusType)", { $0.rawValue } as @Sendable (AUAudioUnitBusType) -> Int)
    } else {
        try обработать("AudioToolbox.AUAudioUnitBusType.rawValue(AUAudioUnitBusType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2580(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioUnitBusType.init(rawValue:Int)", { AUAudioUnitBusType(rawValue: $0) } as @Sendable (Int) -> AUAudioUnitBusType?)
    } else {
        try обработать("AudioToolbox.AUAudioUnitBusType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUAudioUnitBusType.rawValue(AUAudioUnitBusType)", { $0.rawValue } as @Sendable (AUAudioUnitBusType) -> Int)
    } else {
        try обработать("AudioToolbox.AUAudioUnitBusType.rawValue(AUAudioUnitBusType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2583(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUHostTransportStateFlags.changed()", { AUHostTransportStateFlags.changed } as @Sendable () -> AUHostTransportStateFlags)
    } else {
        try обработать("AudioToolbox.AUHostTransportStateFlags.changed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUHostTransportStateFlags.rawValue(AUHostTransportStateFlags)", { $0.rawValue } as @Sendable (AUHostTransportStateFlags) -> UInt)
    } else {
        try обработать("AudioToolbox.AUHostTransportStateFlags.rawValue(AUHostTransportStateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2586(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUHostTransportStateFlags.init(rawValue:UInt)", { AUHostTransportStateFlags(rawValue: $0) } as @Sendable (UInt) -> AUHostTransportStateFlags)
    } else {
        try обработать("AudioToolbox.AUHostTransportStateFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUHostTransportStateFlags.rawValue(AUHostTransportStateFlags)", { $0.rawValue } as @Sendable (AUHostTransportStateFlags) -> UInt)
    } else {
        try обработать("AudioToolbox.AUHostTransportStateFlags.rawValue(AUHostTransportStateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2589(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterAutomationEventType.release()", { AUParameterAutomationEventType.release } as @Sendable () -> AUParameterAutomationEventType)
    } else {
        try обработать("AudioToolbox.AUParameterAutomationEventType.release()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterAutomationEventType.rawValue(AUParameterAutomationEventType)", { $0.rawValue } as @Sendable (AUParameterAutomationEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterAutomationEventType.rawValue(AUParameterAutomationEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2592(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterAutomationEventType.init(rawValue:UInt32)", { AUParameterAutomationEventType(rawValue: $0) } as @Sendable (UInt32) -> AUParameterAutomationEventType?)
    } else {
        try обработать("AudioToolbox.AUParameterAutomationEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterAutomationEventType.rawValue(AUParameterAutomationEventType)", { $0.rawValue } as @Sendable (AUParameterAutomationEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterAutomationEventType.rawValue(AUParameterAutomationEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2595(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterEventType.parameterEvent_Immediate()", { AUParameterEventType.parameterEvent_Immediate } as @Sendable () -> AUParameterEventType)
    } else {
        try обработать("AudioToolbox.AUParameterEventType.parameterEvent_Immediate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterEventType.rawValue(AUParameterEventType)", { $0.rawValue } as @Sendable (AUParameterEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterEventType.rawValue(AUParameterEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2598(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterEventType.init(rawValue:UInt32)", { AUParameterEventType(rawValue: $0) } as @Sendable (UInt32) -> AUParameterEventType?)
    } else {
        try обработать("AudioToolbox.AUParameterEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterEventType.rawValue(AUParameterEventType)", { $0.rawValue } as @Sendable (AUParameterEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterEventType.rawValue(AUParameterEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2601(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterMIDIMappingFlags.anyChannelFlag()", { AUParameterMIDIMappingFlags.anyChannelFlag } as @Sendable () -> AUParameterMIDIMappingFlags)
    } else {
        try обработать("AudioToolbox.AUParameterMIDIMappingFlags.anyChannelFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterMIDIMappingFlags.rawValue(AUParameterMIDIMappingFlags)", { $0.rawValue } as @Sendable (AUParameterMIDIMappingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterMIDIMappingFlags.rawValue(AUParameterMIDIMappingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2604(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterMIDIMappingFlags.init(rawValue:UInt32)", { AUParameterMIDIMappingFlags(rawValue: $0) } as @Sendable (UInt32) -> AUParameterMIDIMappingFlags)
    } else {
        try обработать("AudioToolbox.AUParameterMIDIMappingFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUParameterMIDIMappingFlags.rawValue(AUParameterMIDIMappingFlags)", { $0.rawValue } as @Sendable (AUParameterMIDIMappingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUParameterMIDIMappingFlags.rawValue(AUParameterMIDIMappingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2607(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AURenderEventType.MIDI()", { AURenderEventType.MIDI } as @Sendable () -> AURenderEventType)
    } else {
        try обработать("AudioToolbox.AURenderEventType.MIDI()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AURenderEventType.rawValue(AURenderEventType)", { $0.rawValue } as @Sendable (AURenderEventType) -> UInt8)
    } else {
        try обработать("AudioToolbox.AURenderEventType.rawValue(AURenderEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2610(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AURenderEventType.init(rawValue:UInt8)", { AURenderEventType(rawValue: $0) } as @Sendable (UInt8) -> AURenderEventType?)
    } else {
        try обработать("AudioToolbox.AURenderEventType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AURenderEventType.rawValue(AURenderEventType)", { $0.rawValue } as @Sendable (AURenderEventType) -> UInt8)
    } else {
        try обработать("AudioToolbox.AURenderEventType.rawValue(AURenderEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2613(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUReverbRoomType.reverbRoomType_Cathedral()", { AUReverbRoomType.reverbRoomType_Cathedral } as @Sendable () -> AUReverbRoomType)
    } else {
        try обработать("AudioToolbox.AUReverbRoomType.reverbRoomType_Cathedral()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUReverbRoomType.rawValue(AUReverbRoomType)", { $0.rawValue } as @Sendable (AUReverbRoomType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUReverbRoomType.rawValue(AUReverbRoomType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2616(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUReverbRoomType.init(rawValue:UInt32)", { AUReverbRoomType(rawValue: $0) } as @Sendable (UInt32) -> AUReverbRoomType?)
    } else {
        try обработать("AudioToolbox.AUReverbRoomType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUReverbRoomType.rawValue(AUReverbRoomType)", { $0.rawValue } as @Sendable (AUReverbRoomType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUReverbRoomType.rawValue(AUReverbRoomType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2619(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUScheduledAudioSliceFlags.scheduledAudioSliceFlag_BeganToRender()", { AUScheduledAudioSliceFlags.scheduledAudioSliceFlag_BeganToRender } as @Sendable () -> AUScheduledAudioSliceFlags)
    } else {
        try обработать("AudioToolbox.AUScheduledAudioSliceFlags.scheduledAudioSliceFlag_BeganToRender()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUScheduledAudioSliceFlags.rawValue(AUScheduledAudioSliceFlags)", { $0.rawValue } as @Sendable (AUScheduledAudioSliceFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUScheduledAudioSliceFlags.rawValue(AUScheduledAudioSliceFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2622(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUScheduledAudioSliceFlags.init(rawValue:UInt32)", { AUScheduledAudioSliceFlags(rawValue: $0) } as @Sendable (UInt32) -> AUScheduledAudioSliceFlags)
    } else {
        try обработать("AudioToolbox.AUScheduledAudioSliceFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUScheduledAudioSliceFlags.rawValue(AUScheduledAudioSliceFlags)", { $0.rawValue } as @Sendable (AUScheduledAudioSliceFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUScheduledAudioSliceFlags.rawValue(AUScheduledAudioSliceFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2625(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerAttenuationCurve.spatialMixerAttenuationCurve_Exponential()", { AUSpatialMixerAttenuationCurve.spatialMixerAttenuationCurve_Exponential } as @Sendable () -> AUSpatialMixerAttenuationCurve)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerAttenuationCurve.spatialMixerAttenuationCurve_Exponential()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerAttenuationCurve.rawValue(AUSpatialMixerAttenuationCurve)", { $0.rawValue } as @Sendable (AUSpatialMixerAttenuationCurve) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerAttenuationCurve.rawValue(AUSpatialMixerAttenuationCurve)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2628(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerAttenuationCurve.init(rawValue:UInt32)", { AUSpatialMixerAttenuationCurve(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerAttenuationCurve?)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerAttenuationCurve.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerAttenuationCurve.rawValue(AUSpatialMixerAttenuationCurve)", { $0.rawValue } as @Sendable (AUSpatialMixerAttenuationCurve) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerAttenuationCurve.rawValue(AUSpatialMixerAttenuationCurve)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2631(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerOutputType.spatialMixerOutputType_BuiltInSpeakers()", { AUSpatialMixerOutputType.spatialMixerOutputType_BuiltInSpeakers } as @Sendable () -> AUSpatialMixerOutputType)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerOutputType.spatialMixerOutputType_BuiltInSpeakers()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerOutputType.rawValue(AUSpatialMixerOutputType)", { $0.rawValue } as @Sendable (AUSpatialMixerOutputType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerOutputType.rawValue(AUSpatialMixerOutputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2634(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerOutputType.init(rawValue:UInt32)", { AUSpatialMixerOutputType(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerOutputType?)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerOutputType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerOutputType.rawValue(AUSpatialMixerOutputType)", { $0.rawValue } as @Sendable (AUSpatialMixerOutputType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerOutputType.rawValue(AUSpatialMixerOutputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2637(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.auto()", { AUSpatialMixerPersonalizedHRTFMode.auto } as @Sendable () -> AUSpatialMixerPersonalizedHRTFMode)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.auto()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.rawValue(AUSpatialMixerPersonalizedHRTFMode)", { $0.rawValue } as @Sendable (AUSpatialMixerPersonalizedHRTFMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.rawValue(AUSpatialMixerPersonalizedHRTFMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2640(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.init(rawValue:UInt32)", { AUSpatialMixerPersonalizedHRTFMode(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerPersonalizedHRTFMode?)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.rawValue(AUSpatialMixerPersonalizedHRTFMode)", { $0.rawValue } as @Sendable (AUSpatialMixerPersonalizedHRTFMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPersonalizedHRTFMode.rawValue(AUSpatialMixerPersonalizedHRTFMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2643(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPointSourceInHeadMode.spatialMixerPointSourceInHeadMode_Bypass()", { AUSpatialMixerPointSourceInHeadMode.spatialMixerPointSourceInHeadMode_Bypass } as @Sendable () -> AUSpatialMixerPointSourceInHeadMode)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPointSourceInHeadMode.spatialMixerPointSourceInHeadMode_Bypass()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPointSourceInHeadMode.rawValue(AUSpatialMixerPointSourceInHeadMode)", { $0.rawValue } as @Sendable (AUSpatialMixerPointSourceInHeadMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPointSourceInHeadMode.rawValue(AUSpatialMixerPointSourceInHeadMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2646(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPointSourceInHeadMode.init(rawValue:UInt32)", { AUSpatialMixerPointSourceInHeadMode(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerPointSourceInHeadMode?)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPointSourceInHeadMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerPointSourceInHeadMode.rawValue(AUSpatialMixerPointSourceInHeadMode)", { $0.rawValue } as @Sendable (AUSpatialMixerPointSourceInHeadMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerPointSourceInHeadMode.rawValue(AUSpatialMixerPointSourceInHeadMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2649(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerRenderingFlags.spatialMixerRenderingFlags_DistanceAttenuation()", { AUSpatialMixerRenderingFlags.spatialMixerRenderingFlags_DistanceAttenuation } as @Sendable () -> AUSpatialMixerRenderingFlags)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerRenderingFlags.spatialMixerRenderingFlags_DistanceAttenuation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerRenderingFlags.rawValue(AUSpatialMixerRenderingFlags)", { $0.rawValue } as @Sendable (AUSpatialMixerRenderingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerRenderingFlags.rawValue(AUSpatialMixerRenderingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2652(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerRenderingFlags.init(rawValue:UInt32)", { AUSpatialMixerRenderingFlags(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerRenderingFlags)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerRenderingFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerRenderingFlags.rawValue(AUSpatialMixerRenderingFlags)", { $0.rawValue } as @Sendable (AUSpatialMixerRenderingFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerRenderingFlags.rawValue(AUSpatialMixerRenderingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2655(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerSourceMode.spatialMixerSourceMode_AmbienceBed()", { AUSpatialMixerSourceMode.spatialMixerSourceMode_AmbienceBed } as @Sendable () -> AUSpatialMixerSourceMode)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerSourceMode.spatialMixerSourceMode_AmbienceBed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerSourceMode.rawValue(AUSpatialMixerSourceMode)", { $0.rawValue } as @Sendable (AUSpatialMixerSourceMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerSourceMode.rawValue(AUSpatialMixerSourceMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2658(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerSourceMode.init(rawValue:UInt32)", { AUSpatialMixerSourceMode(rawValue: $0) } as @Sendable (UInt32) -> AUSpatialMixerSourceMode?)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerSourceMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatialMixerSourceMode.rawValue(AUSpatialMixerSourceMode)", { $0.rawValue } as @Sendable (AUSpatialMixerSourceMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatialMixerSourceMode.rawValue(AUSpatialMixerSourceMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2661(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatializationAlgorithm.spatializationAlgorithm_EqualPowerPanning()", { AUSpatializationAlgorithm.spatializationAlgorithm_EqualPowerPanning } as @Sendable () -> AUSpatializationAlgorithm)
    } else {
        try обработать("AudioToolbox.AUSpatializationAlgorithm.spatializationAlgorithm_EqualPowerPanning()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatializationAlgorithm.rawValue(AUSpatializationAlgorithm)", { $0.rawValue } as @Sendable (AUSpatializationAlgorithm) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatializationAlgorithm.rawValue(AUSpatializationAlgorithm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2664(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatializationAlgorithm.init(rawValue:UInt32)", { AUSpatializationAlgorithm(rawValue: $0) } as @Sendable (UInt32) -> AUSpatializationAlgorithm?)
    } else {
        try обработать("AudioToolbox.AUSpatializationAlgorithm.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUSpatializationAlgorithm.rawValue(AUSpatializationAlgorithm)", { $0.rawValue } as @Sendable (AUSpatializationAlgorithm) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUSpatializationAlgorithm.rawValue(AUSpatializationAlgorithm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2667(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.max()", { AUVoiceIOOtherAudioDuckingLevel.max } as @Sendable () -> AUVoiceIOOtherAudioDuckingLevel)
    } else {
        try обработать("AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.max()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.rawValue(AUVoiceIOOtherAudioDuckingLevel)", { $0.rawValue } as @Sendable (AUVoiceIOOtherAudioDuckingLevel) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.rawValue(AUVoiceIOOtherAudioDuckingLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2670(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.init(rawValue:UInt32)", { AUVoiceIOOtherAudioDuckingLevel(rawValue: $0) } as @Sendable (UInt32) -> AUVoiceIOOtherAudioDuckingLevel?)
    } else {
        try обработать("AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.rawValue(AUVoiceIOOtherAudioDuckingLevel)", { $0.rawValue } as @Sendable (AUVoiceIOOtherAudioDuckingLevel) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUVoiceIOOtherAudioDuckingLevel.rawValue(AUVoiceIOOtherAudioDuckingLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2673(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOSpeechActivityEvent.hasEnded()", { AUVoiceIOSpeechActivityEvent.hasEnded } as @Sendable () -> AUVoiceIOSpeechActivityEvent)
    } else {
        try обработать("AudioToolbox.AUVoiceIOSpeechActivityEvent.hasEnded()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOSpeechActivityEvent.rawValue(AUVoiceIOSpeechActivityEvent)", { $0.rawValue } as @Sendable (AUVoiceIOSpeechActivityEvent) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUVoiceIOSpeechActivityEvent.rawValue(AUVoiceIOSpeechActivityEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2676(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOSpeechActivityEvent.init(rawValue:UInt32)", { AUVoiceIOSpeechActivityEvent(rawValue: $0) } as @Sendable (UInt32) -> AUVoiceIOSpeechActivityEvent?)
    } else {
        try обработать("AudioToolbox.AUVoiceIOSpeechActivityEvent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AUVoiceIOSpeechActivityEvent.rawValue(AUVoiceIOSpeechActivityEvent)", { $0.rawValue } as @Sendable (AUVoiceIOSpeechActivityEvent) -> UInt32)
    } else {
        try обработать("AudioToolbox.AUVoiceIOSpeechActivityEvent.rawValue(AUVoiceIOSpeechActivityEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2679(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBalanceFadeType.equalPower()", { AudioBalanceFadeType.equalPower } as @Sendable () -> AudioBalanceFadeType)
    } else {
        try обработать("AudioToolbox.AudioBalanceFadeType.equalPower()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBalanceFadeType.rawValue(AudioBalanceFadeType)", { $0.rawValue } as @Sendable (AudioBalanceFadeType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioBalanceFadeType.rawValue(AudioBalanceFadeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2682(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBalanceFadeType.init(rawValue:UInt32)", { AudioBalanceFadeType(rawValue: $0) } as @Sendable (UInt32) -> AudioBalanceFadeType?)
    } else {
        try обработать("AudioToolbox.AudioBalanceFadeType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBalanceFadeType.rawValue(AudioBalanceFadeType)", { $0.rawValue } as @Sendable (AudioBalanceFadeType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioBalanceFadeType.rawValue(AudioBalanceFadeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2685(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBytePacketTranslationFlags.bytePacketTranslationFlag_IsEstimate()", { AudioBytePacketTranslationFlags.bytePacketTranslationFlag_IsEstimate } as @Sendable () -> AudioBytePacketTranslationFlags)
    } else {
        try обработать("AudioToolbox.AudioBytePacketTranslationFlags.bytePacketTranslationFlag_IsEstimate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBytePacketTranslationFlags.rawValue(AudioBytePacketTranslationFlags)", { $0.rawValue } as @Sendable (AudioBytePacketTranslationFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioBytePacketTranslationFlags.rawValue(AudioBytePacketTranslationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2688(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBytePacketTranslationFlags.init(rawValue:UInt32)", { AudioBytePacketTranslationFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioBytePacketTranslationFlags)
    } else {
        try обработать("AudioToolbox.AudioBytePacketTranslationFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioBytePacketTranslationFlags.rawValue(AudioBytePacketTranslationFlags)", { $0.rawValue } as @Sendable (AudioBytePacketTranslationFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioBytePacketTranslationFlags.rawValue(AudioBytePacketTranslationFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2691(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentFlags.canLoadInProcess()", { AudioComponentFlags.canLoadInProcess } as @Sendable () -> AudioComponentFlags)
    } else {
        try обработать("AudioToolbox.AudioComponentFlags.canLoadInProcess()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentFlags.rawValue(AudioComponentFlags)", { $0.rawValue } as @Sendable (AudioComponentFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentFlags.rawValue(AudioComponentFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2694(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentFlags.init(rawValue:UInt32)", { AudioComponentFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioComponentFlags)
    } else {
        try обработать("AudioToolbox.AudioComponentFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentFlags.rawValue(AudioComponentFlags)", { $0.rawValue } as @Sendable (AudioComponentFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentFlags.rawValue(AudioComponentFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2697(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentInstantiationOptions.loadInProcess()", { AudioComponentInstantiationOptions.loadInProcess } as @Sendable () -> AudioComponentInstantiationOptions)
    } else {
        try обработать("AudioToolbox.AudioComponentInstantiationOptions.loadInProcess()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentInstantiationOptions.rawValue(AudioComponentInstantiationOptions)", { $0.rawValue } as @Sendable (AudioComponentInstantiationOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentInstantiationOptions.rawValue(AudioComponentInstantiationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2700(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentInstantiationOptions.init(rawValue:UInt32)", { AudioComponentInstantiationOptions(rawValue: $0) } as @Sendable (UInt32) -> AudioComponentInstantiationOptions)
    } else {
        try обработать("AudioToolbox.AudioComponentInstantiationOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentInstantiationOptions.rawValue(AudioComponentInstantiationOptions)", { $0.rawValue } as @Sendable (AudioComponentInstantiationOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentInstantiationOptions.rawValue(AudioComponentInstantiationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2703(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentValidationResult.failed()", { AudioComponentValidationResult.failed } as @Sendable () -> AudioComponentValidationResult)
    } else {
        try обработать("AudioToolbox.AudioComponentValidationResult.failed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentValidationResult.rawValue(AudioComponentValidationResult)", { $0.rawValue } as @Sendable (AudioComponentValidationResult) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentValidationResult.rawValue(AudioComponentValidationResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2706(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentValidationResult.init(rawValue:UInt32)", { AudioComponentValidationResult(rawValue: $0) } as @Sendable (UInt32) -> AudioComponentValidationResult?)
    } else {
        try обработать("AudioToolbox.AudioComponentValidationResult.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioComponentValidationResult.rawValue(AudioComponentValidationResult)", { $0.rawValue } as @Sendable (AudioComponentValidationResult) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioComponentValidationResult.rawValue(AudioComponentValidationResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2709(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioConverterOptions.unbuffered()", { AudioConverterOptions.unbuffered } as @Sendable () -> AudioConverterOptions)
    } else {
        try обработать("AudioToolbox.AudioConverterOptions.unbuffered()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioConverterOptions.rawValue(AudioConverterOptions)", { $0.rawValue } as @Sendable (AudioConverterOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioConverterOptions.rawValue(AudioConverterOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2712(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioConverterOptions.init(rawValue:UInt32)", { AudioConverterOptions(rawValue: $0) } as @Sendable (UInt32) -> AudioConverterOptions)
    } else {
        try обработать("AudioToolbox.AudioConverterOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioConverterOptions.rawValue(AudioConverterOptions)", { $0.rawValue } as @Sendable (AudioConverterOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioConverterOptions.rawValue(AudioConverterOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2715(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileFlags.dontPageAlignAudioData()", { AudioFileFlags.dontPageAlignAudioData } as @Sendable () -> AudioFileFlags)
    } else {
        try обработать("AudioToolbox.AudioFileFlags.dontPageAlignAudioData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileFlags.rawValue(AudioFileFlags)", { $0.rawValue } as @Sendable (AudioFileFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileFlags.rawValue(AudioFileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2718(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileFlags.init(rawValue:UInt32)", { AudioFileFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioFileFlags)
    } else {
        try обработать("AudioToolbox.AudioFileFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileFlags.rawValue(AudioFileFlags)", { $0.rawValue } as @Sendable (AudioFileFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileFlags.rawValue(AudioFileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2721(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFilePermissions.readPermission()", { AudioFilePermissions.readPermission } as @Sendable () -> AudioFilePermissions)
    } else {
        try обработать("AudioToolbox.AudioFilePermissions.readPermission()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFilePermissions.rawValue(AudioFilePermissions)", { $0.rawValue } as @Sendable (AudioFilePermissions) -> Int8)
    } else {
        try обработать("AudioToolbox.AudioFilePermissions.rawValue(AudioFilePermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2724(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFilePermissions.init(rawValue:Int8)", { AudioFilePermissions(rawValue: $0) } as @Sendable (Int8) -> AudioFilePermissions?)
    } else {
        try обработать("AudioToolbox.AudioFilePermissions.init(rawValue:Int8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFilePermissions.rawValue(AudioFilePermissions)", { $0.rawValue } as @Sendable (AudioFilePermissions) -> Int8)
    } else {
        try обработать("AudioToolbox.AudioFilePermissions.rawValue(AudioFilePermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2727(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileRegionFlags.loopEnable()", { AudioFileRegionFlags.loopEnable } as @Sendable () -> AudioFileRegionFlags)
    } else {
        try обработать("AudioToolbox.AudioFileRegionFlags.loopEnable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileRegionFlags.rawValue(AudioFileRegionFlags)", { $0.rawValue } as @Sendable (AudioFileRegionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileRegionFlags.rawValue(AudioFileRegionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2730(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileRegionFlags.init(rawValue:UInt32)", { AudioFileRegionFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioFileRegionFlags)
    } else {
        try обработать("AudioToolbox.AudioFileRegionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileRegionFlags.rawValue(AudioFileRegionFlags)", { $0.rawValue } as @Sendable (AudioFileRegionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileRegionFlags.rawValue(AudioFileRegionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2733(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamParseFlags.discontinuity()", { AudioFileStreamParseFlags.discontinuity } as @Sendable () -> AudioFileStreamParseFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamParseFlags.discontinuity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamParseFlags.rawValue(AudioFileStreamParseFlags)", { $0.rawValue } as @Sendable (AudioFileStreamParseFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamParseFlags.rawValue(AudioFileStreamParseFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2736(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamParseFlags.init(rawValue:UInt32)", { AudioFileStreamParseFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioFileStreamParseFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamParseFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamParseFlags.rawValue(AudioFileStreamParseFlags)", { $0.rawValue } as @Sendable (AudioFileStreamParseFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamParseFlags.rawValue(AudioFileStreamParseFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2739(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamPropertyFlags.cacheProperty()", { AudioFileStreamPropertyFlags.cacheProperty } as @Sendable () -> AudioFileStreamPropertyFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamPropertyFlags.cacheProperty()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamPropertyFlags.rawValue(AudioFileStreamPropertyFlags)", { $0.rawValue } as @Sendable (AudioFileStreamPropertyFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamPropertyFlags.rawValue(AudioFileStreamPropertyFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2742(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamPropertyFlags.init(rawValue:UInt32)", { AudioFileStreamPropertyFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioFileStreamPropertyFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamPropertyFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamPropertyFlags.rawValue(AudioFileStreamPropertyFlags)", { $0.rawValue } as @Sendable (AudioFileStreamPropertyFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamPropertyFlags.rawValue(AudioFileStreamPropertyFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2745(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamSeekFlags.offsetIsEstimated()", { AudioFileStreamSeekFlags.offsetIsEstimated } as @Sendable () -> AudioFileStreamSeekFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamSeekFlags.offsetIsEstimated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamSeekFlags.rawValue(AudioFileStreamSeekFlags)", { $0.rawValue } as @Sendable (AudioFileStreamSeekFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamSeekFlags.rawValue(AudioFileStreamSeekFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2748(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamSeekFlags.init(rawValue:UInt32)", { AudioFileStreamSeekFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioFileStreamSeekFlags)
    } else {
        try обработать("AudioToolbox.AudioFileStreamSeekFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioFileStreamSeekFlags.rawValue(AudioFileStreamSeekFlags)", { $0.rawValue } as @Sendable (AudioFileStreamSeekFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioFileStreamSeekFlags.rawValue(AudioFileStreamSeekFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2751(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioPanningMode.panningMode_SoundField()", { AudioPanningMode.panningMode_SoundField } as @Sendable () -> AudioPanningMode)
    } else {
        try обработать("AudioToolbox.AudioPanningMode.panningMode_SoundField()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioPanningMode.rawValue(AudioPanningMode)", { $0.rawValue } as @Sendable (AudioPanningMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioPanningMode.rawValue(AudioPanningMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2754(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioPanningMode.init(rawValue:UInt32)", { AudioPanningMode(rawValue: $0) } as @Sendable (UInt32) -> AudioPanningMode?)
    } else {
        try обработать("AudioToolbox.AudioPanningMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioPanningMode.rawValue(AudioPanningMode)", { $0.rawValue } as @Sendable (AudioPanningMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioPanningMode.rawValue(AudioPanningMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2757(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioQueueProcessingTapFlags.endOfStream()", { AudioQueueProcessingTapFlags.endOfStream } as @Sendable () -> AudioQueueProcessingTapFlags)
    } else {
        try обработать("AudioToolbox.AudioQueueProcessingTapFlags.endOfStream()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioQueueProcessingTapFlags.rawValue(AudioQueueProcessingTapFlags)", { $0.rawValue } as @Sendable (AudioQueueProcessingTapFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioQueueProcessingTapFlags.rawValue(AudioQueueProcessingTapFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2760(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioQueueProcessingTapFlags.init(rawValue:UInt32)", { AudioQueueProcessingTapFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioQueueProcessingTapFlags)
    } else {
        try обработать("AudioToolbox.AudioQueueProcessingTapFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioQueueProcessingTapFlags.rawValue(AudioQueueProcessingTapFlags)", { $0.rawValue } as @Sendable (AudioQueueProcessingTapFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioQueueProcessingTapFlags.rawValue(AudioQueueProcessingTapFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2763(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioSettingsFlags.expertParameter()", { AudioSettingsFlags.expertParameter } as @Sendable () -> AudioSettingsFlags)
    } else {
        try обработать("AudioToolbox.AudioSettingsFlags.expertParameter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioSettingsFlags.rawValue(AudioSettingsFlags)", { $0.rawValue } as @Sendable (AudioSettingsFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioSettingsFlags.rawValue(AudioSettingsFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2766(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioSettingsFlags.init(rawValue:UInt32)", { AudioSettingsFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioSettingsFlags)
    } else {
        try обработать("AudioToolbox.AudioSettingsFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioSettingsFlags.rawValue(AudioSettingsFlags)", { $0.rawValue } as @Sendable (AudioSettingsFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioSettingsFlags.rawValue(AudioSettingsFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2769(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitEventType.beginParameterChangeGesture()", { AudioUnitEventType.beginParameterChangeGesture } as @Sendable () -> AudioUnitEventType)
    } else {
        try обработать("AudioToolbox.AudioUnitEventType.beginParameterChangeGesture()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitEventType.rawValue(AudioUnitEventType)", { $0.rawValue } as @Sendable (AudioUnitEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitEventType.rawValue(AudioUnitEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2772(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitEventType.init(rawValue:UInt32)", { AudioUnitEventType(rawValue: $0) } as @Sendable (UInt32) -> AudioUnitEventType?)
    } else {
        try обработать("AudioToolbox.AudioUnitEventType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitEventType.rawValue(AudioUnitEventType)", { $0.rawValue } as @Sendable (AudioUnitEventType) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitEventType.rawValue(AudioUnitEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2775(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterOptions.flag_CFNameRelease()", { AudioUnitParameterOptions.flag_CFNameRelease } as @Sendable () -> AudioUnitParameterOptions)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterOptions.flag_CFNameRelease()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterOptions.rawValue(AudioUnitParameterOptions)", { $0.rawValue } as @Sendable (AudioUnitParameterOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterOptions.rawValue(AudioUnitParameterOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2778(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterOptions.init(rawValue:UInt32)", { AudioUnitParameterOptions(rawValue: $0) } as @Sendable (UInt32) -> AudioUnitParameterOptions)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterOptions.rawValue(AudioUnitParameterOptions)", { $0.rawValue } as @Sendable (AudioUnitParameterOptions) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterOptions.rawValue(AudioUnitParameterOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2781(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterUnit.BPM()", { AudioUnitParameterUnit.BPM } as @Sendable () -> AudioUnitParameterUnit)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterUnit.BPM()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterUnit.rawValue(AudioUnitParameterUnit)", { $0.rawValue } as @Sendable (AudioUnitParameterUnit) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterUnit.rawValue(AudioUnitParameterUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2784(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterUnit.init(rawValue:UInt32)", { AudioUnitParameterUnit(rawValue: $0) } as @Sendable (UInt32) -> AudioUnitParameterUnit?)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterUnit.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitParameterUnit.rawValue(AudioUnitParameterUnit)", { $0.rawValue } as @Sendable (AudioUnitParameterUnit) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitParameterUnit.rawValue(AudioUnitParameterUnit)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2787(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRemoteControlEvent.rewind()", { AudioUnitRemoteControlEvent.rewind } as @Sendable () -> AudioUnitRemoteControlEvent)
    } else {
        try обработать("AudioToolbox.AudioUnitRemoteControlEvent.rewind()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRemoteControlEvent.rawValue(AudioUnitRemoteControlEvent)", { $0.rawValue } as @Sendable (AudioUnitRemoteControlEvent) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitRemoteControlEvent.rawValue(AudioUnitRemoteControlEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2790(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRemoteControlEvent.init(rawValue:UInt32)", { AudioUnitRemoteControlEvent(rawValue: $0) } as @Sendable (UInt32) -> AudioUnitRemoteControlEvent?)
    } else {
        try обработать("AudioToolbox.AudioUnitRemoteControlEvent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRemoteControlEvent.rawValue(AudioUnitRemoteControlEvent)", { $0.rawValue } as @Sendable (AudioUnitRemoteControlEvent) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitRemoteControlEvent.rawValue(AudioUnitRemoteControlEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2793(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRenderActionFlags.offlineUnitRenderAction_Complete()", { AudioUnitRenderActionFlags.offlineUnitRenderAction_Complete } as @Sendable () -> AudioUnitRenderActionFlags)
    } else {
        try обработать("AudioToolbox.AudioUnitRenderActionFlags.offlineUnitRenderAction_Complete()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRenderActionFlags.rawValue(AudioUnitRenderActionFlags)", { $0.rawValue } as @Sendable (AudioUnitRenderActionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitRenderActionFlags.rawValue(AudioUnitRenderActionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2796(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRenderActionFlags.init(rawValue:UInt32)", { AudioUnitRenderActionFlags(rawValue: $0) } as @Sendable (UInt32) -> AudioUnitRenderActionFlags)
    } else {
        try обработать("AudioToolbox.AudioUnitRenderActionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.AudioUnitRenderActionFlags.rawValue(AudioUnitRenderActionFlags)", { $0.rawValue } as @Sendable (AudioUnitRenderActionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.AudioUnitRenderActionFlags.rawValue(AudioUnitRenderActionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2799(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockMessage.armed()", { CAClockMessage.armed } as @Sendable () -> CAClockMessage)
    } else {
        try обработать("AudioToolbox.CAClockMessage.armed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockMessage.rawValue(CAClockMessage)", { $0.rawValue } as @Sendable (CAClockMessage) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockMessage.rawValue(CAClockMessage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2802(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockMessage.init(rawValue:UInt32)", { CAClockMessage(rawValue: $0) } as @Sendable (UInt32) -> CAClockMessage?)
    } else {
        try обработать("AudioToolbox.CAClockMessage.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockMessage.rawValue(CAClockMessage)", { $0.rawValue } as @Sendable (CAClockMessage) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockMessage.rawValue(CAClockMessage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2805(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockPropertyID.internalTimebase()", { CAClockPropertyID.internalTimebase } as @Sendable () -> CAClockPropertyID)
    } else {
        try обработать("AudioToolbox.CAClockPropertyID.internalTimebase()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockPropertyID.rawValue(CAClockPropertyID)", { $0.rawValue } as @Sendable (CAClockPropertyID) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockPropertyID.rawValue(CAClockPropertyID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2808(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockPropertyID.init(rawValue:UInt32)", { CAClockPropertyID(rawValue: $0) } as @Sendable (UInt32) -> CAClockPropertyID?)
    } else {
        try обработать("AudioToolbox.CAClockPropertyID.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockPropertyID.rawValue(CAClockPropertyID)", { $0.rawValue } as @Sendable (CAClockPropertyID) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockPropertyID.rawValue(CAClockPropertyID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2811(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockSyncMode.midiClockTransport()", { CAClockSyncMode.midiClockTransport } as @Sendable () -> CAClockSyncMode)
    } else {
        try обработать("AudioToolbox.CAClockSyncMode.midiClockTransport()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockSyncMode.rawValue(CAClockSyncMode)", { $0.rawValue } as @Sendable (CAClockSyncMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockSyncMode.rawValue(CAClockSyncMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2814(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockSyncMode.init(rawValue:UInt32)", { CAClockSyncMode(rawValue: $0) } as @Sendable (UInt32) -> CAClockSyncMode?)
    } else {
        try обработать("AudioToolbox.CAClockSyncMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockSyncMode.rawValue(CAClockSyncMode)", { $0.rawValue } as @Sendable (CAClockSyncMode) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockSyncMode.rawValue(CAClockSyncMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2817(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimeFormat.absoluteSeconds()", { CAClockTimeFormat.absoluteSeconds } as @Sendable () -> CAClockTimeFormat)
    } else {
        try обработать("AudioToolbox.CAClockTimeFormat.absoluteSeconds()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimeFormat.rawValue(CAClockTimeFormat)", { $0.rawValue } as @Sendable (CAClockTimeFormat) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockTimeFormat.rawValue(CAClockTimeFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2820(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimeFormat.init(rawValue:UInt32)", { CAClockTimeFormat(rawValue: $0) } as @Sendable (UInt32) -> CAClockTimeFormat?)
    } else {
        try обработать("AudioToolbox.CAClockTimeFormat.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimeFormat.rawValue(CAClockTimeFormat)", { $0.rawValue } as @Sendable (CAClockTimeFormat) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockTimeFormat.rawValue(CAClockTimeFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2823(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimebase.audioDevice()", { CAClockTimebase.audioDevice } as @Sendable () -> CAClockTimebase)
    } else {
        try обработать("AudioToolbox.CAClockTimebase.audioDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimebase.rawValue(CAClockTimebase)", { $0.rawValue } as @Sendable (CAClockTimebase) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockTimebase.rawValue(CAClockTimebase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2826(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimebase.init(rawValue:UInt32)", { CAClockTimebase(rawValue: $0) } as @Sendable (UInt32) -> CAClockTimebase?)
    } else {
        try обработать("AudioToolbox.CAClockTimebase.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAClockTimebase.rawValue(CAClockTimebase)", { $0.rawValue } as @Sendable (CAClockTimebase) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAClockTimebase.rawValue(CAClockTimebase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2829(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFFormatFlags.linearPCMFormatFlagIsFloat()", { CAFFormatFlags.linearPCMFormatFlagIsFloat } as @Sendable () -> CAFFormatFlags)
    } else {
        try обработать("AudioToolbox.CAFFormatFlags.linearPCMFormatFlagIsFloat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFFormatFlags.rawValue(CAFFormatFlags)", { $0.rawValue } as @Sendable (CAFFormatFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAFFormatFlags.rawValue(CAFFormatFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2832(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFFormatFlags.init(rawValue:UInt32)", { CAFFormatFlags(rawValue: $0) } as @Sendable (UInt32) -> CAFFormatFlags)
    } else {
        try обработать("AudioToolbox.CAFFormatFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFFormatFlags.rawValue(CAFFormatFlags)", { $0.rawValue } as @Sendable (CAFFormatFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAFFormatFlags.rawValue(CAFFormatFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2835(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFRegionFlags.loopEnable()", { CAFRegionFlags.loopEnable } as @Sendable () -> CAFRegionFlags)
    } else {
        try обработать("AudioToolbox.CAFRegionFlags.loopEnable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFRegionFlags.rawValue(CAFRegionFlags)", { $0.rawValue } as @Sendable (CAFRegionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAFRegionFlags.rawValue(CAFRegionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2838(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFRegionFlags.init(rawValue:UInt32)", { CAFRegionFlags(rawValue: $0) } as @Sendable (UInt32) -> CAFRegionFlags)
    } else {
        try обработать("AudioToolbox.CAFRegionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.CAFRegionFlags.rawValue(CAFRegionFlags)", { $0.rawValue } as @Sendable (CAFRegionFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.CAFRegionFlags.rawValue(CAFRegionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2841(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileFlags.eraseFile()", { MusicSequenceFileFlags.eraseFile } as @Sendable () -> MusicSequenceFileFlags)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileFlags.eraseFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileFlags.rawValue(MusicSequenceFileFlags)", { $0.rawValue } as @Sendable (MusicSequenceFileFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileFlags.rawValue(MusicSequenceFileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2844(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileFlags.init(rawValue:UInt32)", { MusicSequenceFileFlags(rawValue: $0) } as @Sendable (UInt32) -> MusicSequenceFileFlags)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileFlags.rawValue(MusicSequenceFileFlags)", { $0.rawValue } as @Sendable (MusicSequenceFileFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileFlags.rawValue(MusicSequenceFileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2847(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileTypeID.anyType()", { MusicSequenceFileTypeID.anyType } as @Sendable () -> MusicSequenceFileTypeID)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileTypeID.anyType()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileTypeID.rawValue(MusicSequenceFileTypeID)", { $0.rawValue } as @Sendable (MusicSequenceFileTypeID) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileTypeID.rawValue(MusicSequenceFileTypeID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2850(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileTypeID.init(rawValue:UInt32)", { MusicSequenceFileTypeID(rawValue: $0) } as @Sendable (UInt32) -> MusicSequenceFileTypeID?)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileTypeID.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceFileTypeID.rawValue(MusicSequenceFileTypeID)", { $0.rawValue } as @Sendable (MusicSequenceFileTypeID) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceFileTypeID.rawValue(MusicSequenceFileTypeID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2853(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceLoadFlags.smf_ChannelsToTracks()", { MusicSequenceLoadFlags.smf_ChannelsToTracks } as @Sendable () -> MusicSequenceLoadFlags)
    } else {
        try обработать("AudioToolbox.MusicSequenceLoadFlags.smf_ChannelsToTracks()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceLoadFlags.rawValue(MusicSequenceLoadFlags)", { $0.rawValue } as @Sendable (MusicSequenceLoadFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceLoadFlags.rawValue(MusicSequenceLoadFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2856(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceLoadFlags.init(rawValue:UInt32)", { MusicSequenceLoadFlags(rawValue: $0) } as @Sendable (UInt32) -> MusicSequenceLoadFlags)
    } else {
        try обработать("AudioToolbox.MusicSequenceLoadFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceLoadFlags.rawValue(MusicSequenceLoadFlags)", { $0.rawValue } as @Sendable (MusicSequenceLoadFlags) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceLoadFlags.rawValue(MusicSequenceLoadFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2859(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceType.beats()", { MusicSequenceType.beats } as @Sendable () -> MusicSequenceType)
    } else {
        try обработать("AudioToolbox.MusicSequenceType.beats()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceType.rawValue(MusicSequenceType)", { $0.rawValue } as @Sendable (MusicSequenceType) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceType.rawValue(MusicSequenceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть2862(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceType.init(rawValue:UInt32)", { MusicSequenceType(rawValue: $0) } as @Sendable (UInt32) -> MusicSequenceType?)
    } else {
        try обработать("AudioToolbox.MusicSequenceType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AudioToolbox.MusicSequenceType.rawValue(MusicSequenceType)", { $0.rawValue } as @Sendable (MusicSequenceType) -> UInt32)
    } else {
        try обработать("AudioToolbox.MusicSequenceType.rawValue(MusicSequenceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
