// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MediaExtension

@MainActor func примерMediaExtension(_ числа: inout [String: String]) {
    числа["MediaExtension.MEDecodeFrameStatus.init(rawValue:UInt)"] = String(MEDecodeFrameStatus.frameDropped.rawValue as UInt)
    числа["MediaExtension.MEError.Code.init(rawValue:Int)"] = String(MEError.Code.allocationFailure.rawValue as Int)
    числа["MediaExtension.MEFileInfo.FragmentsStatus.init(rawValue:Int)"] = String(MEFileInfo.FragmentsStatus.containsFragments.rawValue as Int)
    числа["MediaExtension.MEFormatReaderParseAdditionalFragmentsStatus.init(rawValue:UInt)"] = String(MEFormatReaderParseAdditionalFragmentsStatus.fragmentAdded.rawValue as UInt)
}
