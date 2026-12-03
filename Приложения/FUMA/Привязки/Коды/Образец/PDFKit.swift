// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PDFKit

@MainActor func примерPDFKit(_ числа: inout [String: String]) {
    числа["PDFKit.PDFAccessPermissions.init(rawValue:UInt)"] = String(PDFAccessPermissions.allowsCommenting.rawValue as UInt)
    числа["PDFKit.PDFActionNamedName.init(rawValue:Int)"] = String(PDFActionNamedName.find.rawValue as Int)
    числа["PDFKit.PDFAreaOfInterest.init(rawValue:Int)"] = String(PDFAreaOfInterest.annotationArea.rawValue as Int)
    числа["PDFKit.PDFBorderStyle.init(rawValue:Int)"] = String(PDFBorderStyle.beveled.rawValue as Int)
    числа["PDFKit.PDFDisplayBox.init(rawValue:Int)"] = String(PDFDisplayBox.artBox.rawValue as Int)
    числа["PDFKit.PDFDisplayDirection.init(rawValue:Int)"] = String(PDFDisplayDirection.horizontal.rawValue as Int)
    числа["PDFKit.PDFDisplayMode.init(rawValue:Int)"] = String(PDFDisplayMode.singlePage.rawValue as Int)
    числа["PDFKit.PDFDocumentPermissions.init(rawValue:Int)"] = String(PDFDocumentPermissions.none.rawValue as Int)
    числа["PDFKit.PDFInterpolationQuality.init(rawValue:Int)"] = String(PDFInterpolationQuality.high.rawValue as Int)
    числа["PDFKit.PDFLineStyle.init(rawValue:Int)"] = String(PDFLineStyle.circle.rawValue as Int)
    числа["PDFKit.PDFMarkupType.init(rawValue:Int)"] = String(PDFMarkupType.highlight.rawValue as Int)
    числа["PDFKit.PDFPrintScalingMode.init(rawValue:Int)"] = String(PDFPrintScalingMode.pageScaleDownToFit.rawValue as Int)
    числа["PDFKit.PDFSelectionGranularity.init(rawValue:UInt)"] = String(PDFSelectionGranularity.character.rawValue as UInt)
    числа["PDFKit.PDFTextAnnotationIconType.init(rawValue:Int)"] = String(PDFTextAnnotationIconType.comment.rawValue as Int)
    числа["PDFKit.PDFWidgetCellState.init(rawValue:Int)"] = String(PDFWidgetCellState.mixedState.rawValue as Int)
    числа["PDFKit.PDFWidgetControlType.init(rawValue:Int)"] = String(PDFWidgetControlType.checkBoxControl.rawValue as Int)
}
