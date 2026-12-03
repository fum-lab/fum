// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreAudioTypes
import Foundation

@MainActor func примерCoreAudioTypes(_ значения: inout [String: String]) {
    значения["CoreAudioTypes.AudioChannelBitmap.init(rawValue:UInt32)"] = String(AudioChannelBitmap.bit_Center.rawValue as UInt32)
    значения["CoreAudioTypes.AudioChannelCoordinateIndex.init(rawValue:UInt32)"] = String(AudioChannelCoordinateIndex.coordinates_Azimuth.rawValue as UInt32)
    значения["CoreAudioTypes.AudioChannelFlags.init(rawValue:UInt32)"] = String(AudioChannelFlags.meters.rawValue as UInt32)
    значения["CoreAudioTypes.AudioTimeStampFlags.init(rawValue:UInt32)"] = String(AudioTimeStampFlags.hostTimeValid.rawValue as UInt32)
    значения["CoreAudioTypes.MPEG4ObjectID.init(rawValue:Int)"] = String(MPEG4ObjectID.AAC_LC.rawValue as Int)
    значения["CoreAudioTypes.SMPTETimeFlags.init(rawValue:UInt32)"] = String(SMPTETimeFlags.running.rawValue as UInt32)
    значения["CoreAudioTypes.SMPTETimeType.init(rawValue:UInt32)"] = String(SMPTETimeType.type2398.rawValue as UInt32)
}
