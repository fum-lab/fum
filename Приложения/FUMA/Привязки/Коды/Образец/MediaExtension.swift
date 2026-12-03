// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MediaExtension

@MainActor func примерMediaExtension(_ значения: inout [String: String]) {
    значения["MediaExtension.MEDecodeFrameStatus.init(rawValue:UInt)"] = String(MEDecodeFrameStatus.frameDropped.rawValue as UInt)
    значения["MediaExtension.MEError.Code.init(rawValue:Int)"] = String(MEError.Code.allocationFailure.rawValue as Int)
    значения["MediaExtension.MEFileInfo.FragmentsStatus.init(rawValue:Int)"] = String(MEFileInfo.FragmentsStatus.containsFragments.rawValue as Int)
    значения["MediaExtension.MEFormatReaderParseAdditionalFragmentsStatus.init(rawValue:UInt)"] = String(MEFormatReaderParseAdditionalFragmentsStatus.fragmentAdded.rawValue as UInt)
}
