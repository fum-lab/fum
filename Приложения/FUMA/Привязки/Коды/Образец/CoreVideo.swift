// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreVideo
import Foundation

@MainActor func примерCoreVideo(_ числа: inout [String: String]) {
    числа["CoreVideo.CVAttachmentMode.init(rawValue:UInt32)"] = String(CVAttachmentMode.shouldNotPropagate.rawValue as UInt32)
    числа["CoreVideo.CVSMPTETimeFlags.init(rawValue:UInt32)"] = String(CVSMPTETimeFlags.running.rawValue as UInt32)
    числа["CoreVideo.CVSMPTETimeType.init(rawValue:UInt32)"] = String(CVSMPTETimeType.type24.rawValue as UInt32)
    числа["CoreVideo.CVTimeFlags.init(rawValue:Int32)"] = String(CVTimeFlags.isIndefinite.rawValue as Int32)
    числа["CoreVideo.CVTimeStampFlags.init(rawValue:UInt64)"] = String(CVTimeStampFlags.bottomField.rawValue as UInt64)
}
