// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Darwin
import Foundation
import ImageIO

@MainActor func примерImageIO(_ значения: inout [String: String]) {
    let _: Int32.Type = Darwin.OSStatus.self
    значения["ImageIO.CGImageAnimationStatus.init(rawValue:Darwin.OSStatus)"] = String(CGImageAnimationStatus.allocationFailure.rawValue as Int32)
    значения["ImageIO.CGImageMetadataErrors.init(rawValue:Int32)"] = String(CGImageMetadataErrors.badArgument.rawValue as Int32)
    значения["ImageIO.CGImageMetadataType.init(rawValue:Int32)"] = String(CGImageMetadataType.alternateArray.rawValue as Int32)
    значения["ImageIO.CGImagePropertyOrientation.init(rawValue:UInt32)"] = String(CGImagePropertyOrientation.down.rawValue as UInt32)
    значения["ImageIO.CGImagePropertyTGACompression.init(rawValue:UInt32)"] = String(CGImagePropertyTGACompression.tgaCompressionNone.rawValue as UInt32)
    значения["ImageIO.CGImageSourceStatus.init(rawValue:Int32)"] = String(CGImageSourceStatus.statusComplete.rawValue as Int32)
}
