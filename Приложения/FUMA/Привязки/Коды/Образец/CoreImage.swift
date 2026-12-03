// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreImage
import Foundation

@MainActor func примерCoreImage(_ значения: inout [String: String]) {
    значения["CoreImage.CIContextOption.init(rawValue:String)"] = String(CIContextOption.allowLowPower.rawValue as String)
    значения["CoreImage.CIDataMatrixCodeDescriptor.ECCVersion.init(rawValue:Int)"] = String(CIDataMatrixCodeDescriptor.ECCVersion.v000.rawValue as Int)
    значения["CoreImage.CIDynamicRangeOption.init(rawValue:String)"] = String(CIDynamicRangeOption.constrainedHigh.rawValue as String)
    значения["CoreImage.CIFormat.init(rawValue:Int32)"] = String(CIFormat.A16.rawValue as Int32)
    значения["CoreImage.CIImageAutoAdjustmentOption.init(rawValue:String)"] = String(CIImageAutoAdjustmentOption.crop.rawValue as String)
    значения["CoreImage.CIImageOption.init(rawValue:String)"] = String(CIImageOption.applyCleanAperture.rawValue as String)
    значения["CoreImage.CIImageRepresentationOption.init(rawValue:String)"] = String(CIImageRepresentationOption.avDepthData.rawValue as String)
    значения["CoreImage.CIQRCodeDescriptor.ErrorCorrectionLevel.init(rawValue:Int)"] = String(CIQRCodeDescriptor.ErrorCorrectionLevel.levelH.rawValue as Int)
    значения["CoreImage.CIRAWDecoderVersion.init(rawValue:String)"] = String(CIRAWDecoderVersion.none.rawValue as String)
    значения["CoreImage.CIRenderDestinationAlphaMode.init(rawValue:UInt)"] = String(CIRenderDestinationAlphaMode.none.rawValue as UInt)
}
