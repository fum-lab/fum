// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreImage
import Foundation

@MainActor func примерCoreImage(_ числа: inout [String: String]) {
    числа["CoreImage.CIDataMatrixCodeDescriptor.ECCVersion.init(rawValue:Int)"] = String(CIDataMatrixCodeDescriptor.ECCVersion.v000.rawValue as Int)
    числа["CoreImage.CIFormat.init(rawValue:Int32)"] = String(CIFormat.A16.rawValue as Int32)
    числа["CoreImage.CIQRCodeDescriptor.ErrorCorrectionLevel.init(rawValue:Int)"] = String(CIQRCodeDescriptor.ErrorCorrectionLevel.levelH.rawValue as Int)
    числа["CoreImage.CIRenderDestinationAlphaMode.init(rawValue:UInt)"] = String(CIRenderDestinationAlphaMode.none.rawValue as UInt)
}
