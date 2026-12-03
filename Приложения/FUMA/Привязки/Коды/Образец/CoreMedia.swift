// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMedia
import Foundation

@MainActor func примерCoreMedia(_ числа: inout [String: String]) {
    числа["CoreMedia.CMFormatDescription.Extensions.Value.MPEG2VideoProfile.init(rawValue:Int32)"] = String(CMFormatDescription.Extensions.Value.MPEG2VideoProfile.hdv_1080i50.rawValue as UInt32)
    числа["CoreMedia.CMPackingType.init(rawValue:UInt64)"] = String(CMPackingType.none.rawValue as UInt64)
    числа["CoreMedia.CMProjectionType.init(rawValue:UInt64)"] = String(CMProjectionType.equirectangular.rawValue as UInt64)
    числа["CoreMedia.CMStereoViewComponents.init(rawValue:UInt64)"] = String(CMStereoViewComponents.leftEye.rawValue as UInt64)
    числа["CoreMedia.CMStereoViewInterpretationOptions.init(rawValue:UInt64)"] = String(CMStereoViewInterpretationOptions.additionalViews.rawValue as UInt64)
    числа["CoreMedia.CMTimeFlags.init(rawValue:UInt32)"] = String(CMTimeFlags.hasBeenRounded.rawValue as UInt32)
    числа["CoreMedia.CMTimeRoundingMethod.init(rawValue:UInt32)"] = String(CMTimeRoundingMethod.default.rawValue as UInt32)
}
