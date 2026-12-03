// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PDFKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPDFKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PDFKit.PDFAccessPermissions.rawValue(PDFAccessPermissions)", "UInt", "{ $0.rawValue } as @Sendable (PDFAccessPermissions) -> UInt", { $0.rawValue } as @Sendable (PDFAccessPermissions) -> UInt)
        добавить("PDFKit.PDFActionNamedName.rawValue(PDFActionNamedName)", "Int", "{ $0.rawValue } as @Sendable (PDFActionNamedName) -> Int", { $0.rawValue } as @Sendable (PDFActionNamedName) -> Int)
        добавить("PDFKit.PDFAnnotationHighlightingMode.rawValue(PDFAnnotationHighlightingMode)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationHighlightingMode) -> String", { $0.rawValue } as @Sendable (PDFAnnotationHighlightingMode) -> String)
        добавить("PDFKit.PDFAnnotationKey.rawValue(PDFAnnotationKey)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationKey) -> String", { $0.rawValue } as @Sendable (PDFAnnotationKey) -> String)
        добавить("PDFKit.PDFAnnotationLineEndingStyle.rawValue(PDFAnnotationLineEndingStyle)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationLineEndingStyle) -> String", { $0.rawValue } as @Sendable (PDFAnnotationLineEndingStyle) -> String)
        добавить("PDFKit.PDFAnnotationSubtype.rawValue(PDFAnnotationSubtype)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationSubtype) -> String", { $0.rawValue } as @Sendable (PDFAnnotationSubtype) -> String)
        добавить("PDFKit.PDFAnnotationTextIconType.rawValue(PDFAnnotationTextIconType)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationTextIconType) -> String", { $0.rawValue } as @Sendable (PDFAnnotationTextIconType) -> String)
        добавить("PDFKit.PDFAnnotationWidgetSubtype.rawValue(PDFAnnotationWidgetSubtype)", "String", "{ $0.rawValue } as @Sendable (PDFAnnotationWidgetSubtype) -> String", { $0.rawValue } as @Sendable (PDFAnnotationWidgetSubtype) -> String)
        добавить("PDFKit.PDFAppearanceCharacteristicsKey.rawValue(PDFAppearanceCharacteristicsKey)", "String", "{ $0.rawValue } as @Sendable (PDFAppearanceCharacteristicsKey) -> String", { $0.rawValue } as @Sendable (PDFAppearanceCharacteristicsKey) -> String)
        добавить("PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)", "Int", "{ $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int", { $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int)
        добавить("PDFKit.PDFBorderKey.rawValue(PDFBorderKey)", "String", "{ $0.rawValue } as @Sendable (PDFBorderKey) -> String", { $0.rawValue } as @Sendable (PDFBorderKey) -> String)
        добавить("PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)", "Int", "{ $0.rawValue } as @Sendable (PDFBorderStyle) -> Int", { $0.rawValue } as @Sendable (PDFBorderStyle) -> Int)
        добавить("PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayBox) -> Int", { $0.rawValue } as @Sendable (PDFDisplayBox) -> Int)
        добавить("PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int", { $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int)
        добавить("PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayMode) -> Int", { $0.rawValue } as @Sendable (PDFDisplayMode) -> Int)
        добавить("PDFKit.PDFDocumentAttribute.rawValue(PDFDocumentAttribute)", "String", "{ $0.rawValue } as @Sendable (PDFDocumentAttribute) -> String", { $0.rawValue } as @Sendable (PDFDocumentAttribute) -> String)
        добавить("PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)", "Int", "{ $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int", { $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int)
        добавить("PDFKit.PDFDocumentWriteOption.rawValue(PDFDocumentWriteOption)", "String", "{ $0.rawValue } as @Sendable (PDFDocumentWriteOption) -> String", { $0.rawValue } as @Sendable (PDFDocumentWriteOption) -> String)
        добавить("PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)", "Int", "{ $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int", { $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int)
        добавить("PDFKit.PDFLineStyle.rawValue(PDFLineStyle)", "Int", "{ $0.rawValue } as @Sendable (PDFLineStyle) -> Int", { $0.rawValue } as @Sendable (PDFLineStyle) -> Int)
        добавить("PDFKit.PDFMarkupType.rawValue(PDFMarkupType)", "Int", "{ $0.rawValue } as @Sendable (PDFMarkupType) -> Int", { $0.rawValue } as @Sendable (PDFMarkupType) -> Int)
        добавить("PDFKit.PDFPage.ImageInitializationOption.rawValue(PDFPage.ImageInitializationOption)", "String", "{ $0.rawValue } as @Sendable (PDFPage.ImageInitializationOption) -> String", { $0.rawValue } as @Sendable (PDFPage.ImageInitializationOption) -> String)
        добавить("PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)", "Int", "{ $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int", { $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int)
        добавить("PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)", "UInt", "{ $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt", { $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt)
        добавить("PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)", "Int", "{ $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int", { $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int)
        добавить("PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)", "Int", "{ $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int", { $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int)
        добавить("PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)", "Int", "{ $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int", { $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int)
    }
}
#endif
