// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMedia
import Foundation

@MainActor func примерCoreMedia(_ числа: inout [String: String]) {
    let _: UInt32.Type = CMAttachmentMode.self
    let _: UInt32.Type = CMAudioFormatDescriptionMask.self
    let _: UInt32.Type = CMTextDisplayFlags.self
    числа["CoreMedia.CMAttachmentBearerAttachments.Mode.init(rawValue:CMAttachmentMode)"] = String(CMAttachmentBearerAttachments.Mode.shouldNotPropagate.rawValue as UInt32)
    числа["CoreMedia.CMBlockBuffer.Flags.init(rawValue:UInt32)"] = String(CMBlockBuffer.Flags.alwaysCopyData.rawValue as UInt32)
    числа["CoreMedia.CMFormatDescription.EqualityMask.init(rawValue:CMAudioFormatDescriptionMask)"] = String(CMFormatDescription.EqualityMask.all.rawValue as UInt32)
    числа["CoreMedia.CMFormatDescription.Extensions.Value.FontFace.init(rawValue:UInt8)"] = String(CMFormatDescription.Extensions.Value.FontFace.all.rawValue as UInt8)
    числа["CoreMedia.CMFormatDescription.Extensions.Value.MPEG2VideoProfile.init(rawValue:Int32)"] = String(CMFormatDescription.Extensions.Value.MPEG2VideoProfile.hdv_1080i50.rawValue as UInt32)
    числа["CoreMedia.CMFormatDescription.Extensions.Value.TextDisplayFlags.init(rawValue:CMTextDisplayFlags)"] = String(CMFormatDescription.Extensions.Value.TextDisplayFlags.allSubtitlesForced.rawValue as UInt32)
    числа["CoreMedia.CMFormatDescription.Extensions.Value.TextJustification.init(rawValue:Int8)"] = String(CMFormatDescription.Extensions.Value.TextJustification.bottom.rawValue as Int8)
    числа["CoreMedia.CMFormatDescription.TimeCode.Flag.init(rawValue:UInt32)"] = String(CMFormatDescription.TimeCode.Flag.dropFrame.rawValue as UInt32)
    числа["CoreMedia.CMPackingType.init(rawValue:UInt64)"] = String(CMPackingType.none.rawValue as UInt64)
    числа["CoreMedia.CMProjectionType.init(rawValue:UInt64)"] = String(CMProjectionType.equirectangular.rawValue as UInt64)
    числа["CoreMedia.CMSampleBuffer.Flags.init(rawValue:UInt32)"] = String(CMSampleBuffer.Flags.audioBufferListAssure16ByteAlignment.rawValue as UInt32)
    числа["CoreMedia.CMStereoViewComponents.init(rawValue:UInt64)"] = String(CMStereoViewComponents.leftEye.rawValue as UInt64)
    числа["CoreMedia.CMStereoViewInterpretationOptions.init(rawValue:UInt64)"] = String(CMStereoViewInterpretationOptions.additionalViews.rawValue as UInt64)
    числа["CoreMedia.CMTimeFlags.init(rawValue:UInt32)"] = String(CMTimeFlags.hasBeenRounded.rawValue as UInt32)
    числа["CoreMedia.CMTimeRoundingMethod.init(rawValue:UInt32)"] = String(CMTimeRoundingMethod.default.rawValue as UInt32)
}
