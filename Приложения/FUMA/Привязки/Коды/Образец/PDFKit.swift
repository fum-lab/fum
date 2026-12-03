// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PDFKit

@MainActor func примерPDFKit(_ значения: inout [String: String]) {
    значения["PDFKit.PDFAccessPermissions.init(rawValue:UInt)"] = String(PDFAccessPermissions.allowsCommenting.rawValue as UInt)
    значения["PDFKit.PDFActionNamedName.init(rawValue:Int)"] = String(PDFActionNamedName.find.rawValue as Int)
    значения["PDFKit.PDFAnnotationHighlightingMode.init(rawValue:String)"] = String(PDFAnnotationHighlightingMode.invert.rawValue as String)
    значения["PDFKit.PDFAnnotationKey.init(rawValue:String)"] = String(PDFAnnotationKey.action.rawValue as String)
    значения["PDFKit.PDFAnnotationLineEndingStyle.init(rawValue:String)"] = String(PDFAnnotationLineEndingStyle.circle.rawValue as String)
    значения["PDFKit.PDFAnnotationSubtype.init(rawValue:String)"] = String(PDFAnnotationSubtype.circle.rawValue as String)
    значения["PDFKit.PDFAnnotationTextIconType.init(rawValue:String)"] = String(PDFAnnotationTextIconType.comment.rawValue as String)
    значения["PDFKit.PDFAnnotationWidgetSubtype.init(rawValue:String)"] = String(PDFAnnotationWidgetSubtype.button.rawValue as String)
    значения["PDFKit.PDFAppearanceCharacteristicsKey.init(rawValue:String)"] = String(PDFAppearanceCharacteristicsKey.backgroundColor.rawValue as String)
    значения["PDFKit.PDFAreaOfInterest.init(rawValue:Int)"] = String(PDFAreaOfInterest.annotationArea.rawValue as Int)
    значения["PDFKit.PDFBorderKey.init(rawValue:String)"] = String(PDFBorderKey.dashPattern.rawValue as String)
    значения["PDFKit.PDFBorderStyle.init(rawValue:Int)"] = String(PDFBorderStyle.beveled.rawValue as Int)
    значения["PDFKit.PDFDisplayBox.init(rawValue:Int)"] = String(PDFDisplayBox.artBox.rawValue as Int)
    значения["PDFKit.PDFDisplayDirection.init(rawValue:Int)"] = String(PDFDisplayDirection.horizontal.rawValue as Int)
    значения["PDFKit.PDFDisplayMode.init(rawValue:Int)"] = String(PDFDisplayMode.singlePage.rawValue as Int)
    значения["PDFKit.PDFDocumentAttribute.init(rawValue:String)"] = String(PDFDocumentAttribute.authorAttribute.rawValue as String)
    значения["PDFKit.PDFDocumentPermissions.init(rawValue:Int)"] = String(PDFDocumentPermissions.none.rawValue as Int)
    значения["PDFKit.PDFDocumentWriteOption.init(rawValue:String)"] = String(PDFDocumentWriteOption.accessPermissionsOption.rawValue as String)
    значения["PDFKit.PDFInterpolationQuality.init(rawValue:Int)"] = String(PDFInterpolationQuality.high.rawValue as Int)
    значения["PDFKit.PDFLineStyle.init(rawValue:Int)"] = String(PDFLineStyle.circle.rawValue as Int)
    значения["PDFKit.PDFMarkupType.init(rawValue:Int)"] = String(PDFMarkupType.highlight.rawValue as Int)
    значения["PDFKit.PDFPage.ImageInitializationOption.init(rawValue:String)"] = String(PDFPage.ImageInitializationOption.compressionQuality.rawValue as String)
    значения["PDFKit.PDFPrintScalingMode.init(rawValue:Int)"] = String(PDFPrintScalingMode.pageScaleDownToFit.rawValue as Int)
    значения["PDFKit.PDFSelectionGranularity.init(rawValue:UInt)"] = String(PDFSelectionGranularity.character.rawValue as UInt)
    значения["PDFKit.PDFTextAnnotationIconType.init(rawValue:Int)"] = String(PDFTextAnnotationIconType.comment.rawValue as Int)
    значения["PDFKit.PDFWidgetCellState.init(rawValue:Int)"] = String(PDFWidgetCellState.mixedState.rawValue as Int)
    значения["PDFKit.PDFWidgetControlType.init(rawValue:Int)"] = String(PDFWidgetControlType.checkBoxControl.rawValue as Int)
}
