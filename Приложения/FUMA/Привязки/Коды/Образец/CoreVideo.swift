// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreVideo
import Foundation

@MainActor func примерCoreVideo(_ числа: inout [String: String]) {
    let _: UInt64.Type = CVOptionFlags.self
    let _: Int32.Type = CVReturn.self
    let _: UInt32.Type = OSType.self
    числа["CoreVideo.CVAttachmentMode.init(rawValue:UInt32)"] = String(CVAttachmentMode.shouldNotPropagate.rawValue as UInt32)
    числа["CoreVideo.CVError.init(rawValue:CVReturn)"] = String(CVError.allocationFailed.rawValue as Int32)
    числа["CoreVideo.CVPixelBufferLockFlags.init(rawValue:CVOptionFlags)"] = String(CVPixelBufferLockFlags.readOnly.rawValue as UInt64)
    числа["CoreVideo.CVPixelBufferPoolFlushFlags.init(rawValue:CVOptionFlags)"] = String(CVPixelBufferPoolFlushFlags.excessBuffers.rawValue as UInt64)
    числа["CoreVideo.CVPixelFormatDescription.Compatibility.init(rawValue:Int)"] = String(CVPixelFormatDescription.Compatibility.cgBitmapContext.rawValue as Int)
    числа["CoreVideo.CVPixelFormatDescription.Components.init(rawValue:Int)"] = String(CVPixelFormatDescription.Components.alpha.rawValue as Int)
    числа["CoreVideo.CVPixelFormatType.init(rawValue:OSType)"] = подобрать { (n: UInt32) -> UInt32? in CVPixelFormatType(rawValue: n).rawValue }
    числа["CoreVideo.CVSMPTETimeFlags.init(rawValue:UInt32)"] = String(CVSMPTETimeFlags.running.rawValue as UInt32)
    числа["CoreVideo.CVSMPTETimeType.init(rawValue:UInt32)"] = String(CVSMPTETimeType.type24.rawValue as UInt32)
    числа["CoreVideo.CVSenselArrayPattern.init(rawValue:Int)"] = String(CVSenselArrayPattern.bayerBGGR.rawValue as Int)
    числа["CoreVideo.CVTimeFlags.init(rawValue:Int32)"] = String(CVTimeFlags.isIndefinite.rawValue as Int32)
    числа["CoreVideo.CVTimeStampFlags.init(rawValue:UInt64)"] = String(CVTimeStampFlags.bottomField.rawValue as UInt64)
}
