// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMedia
import Foundation

@MainActor func примерCoreMedia(_ значения: inout [String: String]) {
    let _: UInt32.Type = CMAttachmentMode.self
    let _: UInt32.Type = CMAudioFormatDescriptionMask.self
    let _: UInt32.Type = CMTextDisplayFlags.self
    значения["CoreMedia.CMAttachmentBearerAttachments.Mode.init(rawValue:CMAttachmentMode)"] = String(CMAttachmentBearerAttachments.Mode.shouldNotPropagate.rawValue as UInt32)
    значения["CoreMedia.CMBlockBuffer.Flags.init(rawValue:UInt32)"] = String(CMBlockBuffer.Flags.alwaysCopyData.rawValue as UInt32)
    значения["CoreMedia.CMDroppedFrameReason.Info.init(rawValue:String)"] = String(CMDroppedFrameReason.Info.cameraModeSwitch.rawValue as String)
    значения["CoreMedia.CMDroppedFrameReason.init(rawValue:String)"] = String(CMDroppedFrameReason.discontinuity.rawValue as String)
    значения["CoreMedia.CMFormatDescription.EqualityMask.init(rawValue:CMAudioFormatDescriptionMask)"] = String(CMFormatDescription.EqualityMask.all.rawValue as UInt32)
    значения["CoreMedia.CMFormatDescription.Extensions.Value.FontFace.init(rawValue:UInt8)"] = String(CMFormatDescription.Extensions.Value.FontFace.all.rawValue as UInt8)
    значения["CoreMedia.CMFormatDescription.Extensions.Value.MPEG2VideoProfile.init(rawValue:Int32)"] = String(CMFormatDescription.Extensions.Value.MPEG2VideoProfile.hdv_1080i50.rawValue as UInt32)
    значения["CoreMedia.CMFormatDescription.Extensions.Value.TextDisplayFlags.init(rawValue:CMTextDisplayFlags)"] = String(CMFormatDescription.Extensions.Value.TextDisplayFlags.allSubtitlesForced.rawValue as UInt32)
    значения["CoreMedia.CMFormatDescription.Extensions.Value.TextJustification.init(rawValue:Int8)"] = String(CMFormatDescription.Extensions.Value.TextJustification.bottom.rawValue as Int8)
    значения["CoreMedia.CMFormatDescription.TimeCode.Flag.init(rawValue:UInt32)"] = String(CMFormatDescription.TimeCode.Flag.dropFrame.rawValue as UInt32)
    значения["CoreMedia.CMPackingType.init(rawValue:UInt64)"] = String(CMPackingType.none.rawValue as UInt64)
    значения["CoreMedia.CMProjectionType.init(rawValue:UInt64)"] = String(CMProjectionType.equirectangular.rawValue as UInt64)
    значения["CoreMedia.CMSampleBuffer.Flags.init(rawValue:UInt32)"] = String(CMSampleBuffer.Flags.audioBufferListAssure16ByteAlignment.rawValue as UInt32)
    значения["CoreMedia.CMStereoViewComponents.init(rawValue:UInt64)"] = String(CMStereoViewComponents.leftEye.rawValue as UInt64)
    значения["CoreMedia.CMStereoViewInterpretationOptions.init(rawValue:UInt64)"] = String(CMStereoViewInterpretationOptions.additionalViews.rawValue as UInt64)
    значения["CoreMedia.CMStillImageLensStabilization.init(rawValue:String)"] = String(CMStillImageLensStabilization.active.rawValue as String)
    значения["CoreMedia.CMTimeFlags.init(rawValue:UInt32)"] = String(CMTimeFlags.hasBeenRounded.rawValue as UInt32)
    значения["CoreMedia.CMTimeRoundingMethod.init(rawValue:UInt32)"] = String(CMTimeRoundingMethod.default.rawValue as UInt32)
}
