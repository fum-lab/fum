// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreVideo
import Foundation

@MainActor func примерCoreVideo(_ значения: inout [String: String]) {
    let _: UInt64.Type = CVOptionFlags.self
    let _: Int32.Type = CVReturn.self
    let _: UInt32.Type = OSType.self
    значения["CoreVideo.CVAttachmentMode.init(rawValue:UInt32)"] = String(CVAttachmentMode.shouldNotPropagate.rawValue as UInt32)
    значения["CoreVideo.CVError.init(rawValue:CVReturn)"] = String(CVError.allocationFailed.rawValue as Int32)
    значения["CoreVideo.CVImageAlphaChannelMode.init(rawValue:String)"] = String(CVImageAlphaChannelMode.premultipliedAlpha.rawValue as String)
    значения["CoreVideo.CVImageChromaField.ChromaSubsampling.init(rawValue:String)"] = подобрать { (n: String) -> String? in CVImageChromaField.ChromaSubsampling(rawValue: n)?.rawValue }
    значения["CoreVideo.CVImageChromaField.SampleLocation.init(rawValue:String)"] = String(CVImageChromaField.SampleLocation.bottom.rawValue as String)
    значения["CoreVideo.CVImageColorPrimaries.init(rawValue:String)"] = String(CVImageColorPrimaries.dci_P3.rawValue as String)
    значения["CoreVideo.CVImageFieldDetail.init(rawValue:String)"] = String(CVImageFieldDetail.spatialFirstLineEarly.rawValue as String)
    значения["CoreVideo.CVImageLogTransferFunction.init(rawValue:String)"] = String(CVImageLogTransferFunction.appleLog.rawValue as String)
    значения["CoreVideo.CVImageTransferFunction.init(rawValue:String)"] = String(CVImageTransferFunction.itu_R_2020.rawValue as String)
    значения["CoreVideo.CVImageYCbCrMatrix.init(rawValue:String)"] = String(CVImageYCbCrMatrix.itu_R_2020.rawValue as String)
    значения["CoreVideo.CVPixelBufferLockFlags.init(rawValue:CVOptionFlags)"] = String(CVPixelBufferLockFlags.readOnly.rawValue as UInt64)
    значения["CoreVideo.CVPixelBufferPoolFlushFlags.init(rawValue:CVOptionFlags)"] = String(CVPixelBufferPoolFlushFlags.excessBuffers.rawValue as UInt64)
    значения["CoreVideo.CVPixelFormatDescription.Compatibility.init(rawValue:Int)"] = String(CVPixelFormatDescription.Compatibility.cgBitmapContext.rawValue as Int)
    значения["CoreVideo.CVPixelFormatDescription.Components.init(rawValue:Int)"] = String(CVPixelFormatDescription.Components.alpha.rawValue as Int)
    значения["CoreVideo.CVPixelFormatType.init(rawValue:OSType)"] = подобрать { (n: UInt32) -> UInt32? in CVPixelFormatType(rawValue: n).rawValue }
    значения["CoreVideo.CVSMPTETimeFlags.init(rawValue:UInt32)"] = String(CVSMPTETimeFlags.running.rawValue as UInt32)
    значения["CoreVideo.CVSMPTETimeType.init(rawValue:UInt32)"] = String(CVSMPTETimeType.type24.rawValue as UInt32)
    значения["CoreVideo.CVSenselArrayPattern.init(rawValue:Int)"] = String(CVSenselArrayPattern.bayerBGGR.rawValue as Int)
    значения["CoreVideo.CVTimeFlags.init(rawValue:Int32)"] = String(CVTimeFlags.isIndefinite.rawValue as Int32)
    значения["CoreVideo.CVTimeStampFlags.init(rawValue:UInt64)"] = String(CVTimeStampFlags.bottomField.rawValue as UInt64)
}
