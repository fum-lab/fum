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
        добавить("PDFKit.PDFAreaOfInterest.rawValue(PDFAreaOfInterest)", "Int", "{ $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int", { $0.rawValue } as @Sendable (PDFAreaOfInterest) -> Int)
        добавить("PDFKit.PDFBorderStyle.rawValue(PDFBorderStyle)", "Int", "{ $0.rawValue } as @Sendable (PDFBorderStyle) -> Int", { $0.rawValue } as @Sendable (PDFBorderStyle) -> Int)
        добавить("PDFKit.PDFDisplayBox.rawValue(PDFDisplayBox)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayBox) -> Int", { $0.rawValue } as @Sendable (PDFDisplayBox) -> Int)
        добавить("PDFKit.PDFDisplayDirection.rawValue(PDFDisplayDirection)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int", { $0.rawValue } as @Sendable (PDFDisplayDirection) -> Int)
        добавить("PDFKit.PDFDisplayMode.rawValue(PDFDisplayMode)", "Int", "{ $0.rawValue } as @Sendable (PDFDisplayMode) -> Int", { $0.rawValue } as @Sendable (PDFDisplayMode) -> Int)
        добавить("PDFKit.PDFDocumentPermissions.rawValue(PDFDocumentPermissions)", "Int", "{ $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int", { $0.rawValue } as @Sendable (PDFDocumentPermissions) -> Int)
        добавить("PDFKit.PDFInterpolationQuality.rawValue(PDFInterpolationQuality)", "Int", "{ $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int", { $0.rawValue } as @Sendable (PDFInterpolationQuality) -> Int)
        добавить("PDFKit.PDFLineStyle.rawValue(PDFLineStyle)", "Int", "{ $0.rawValue } as @Sendable (PDFLineStyle) -> Int", { $0.rawValue } as @Sendable (PDFLineStyle) -> Int)
        добавить("PDFKit.PDFMarkupType.rawValue(PDFMarkupType)", "Int", "{ $0.rawValue } as @Sendable (PDFMarkupType) -> Int", { $0.rawValue } as @Sendable (PDFMarkupType) -> Int)
        добавить("PDFKit.PDFPrintScalingMode.rawValue(PDFPrintScalingMode)", "Int", "{ $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int", { $0.rawValue } as @Sendable (PDFPrintScalingMode) -> Int)
        добавить("PDFKit.PDFSelectionGranularity.rawValue(PDFSelectionGranularity)", "UInt", "{ $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt", { $0.rawValue } as @Sendable (PDFSelectionGranularity) -> UInt)
        добавить("PDFKit.PDFTextAnnotationIconType.rawValue(PDFTextAnnotationIconType)", "Int", "{ $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int", { $0.rawValue } as @Sendable (PDFTextAnnotationIconType) -> Int)
        добавить("PDFKit.PDFWidgetCellState.rawValue(PDFWidgetCellState)", "Int", "{ $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int", { $0.rawValue } as @Sendable (PDFWidgetCellState) -> Int)
        добавить("PDFKit.PDFWidgetControlType.rawValue(PDFWidgetControlType)", "Int", "{ $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int", { $0.rawValue } as @Sendable (PDFWidgetControlType) -> Int)
    }
}
#endif
