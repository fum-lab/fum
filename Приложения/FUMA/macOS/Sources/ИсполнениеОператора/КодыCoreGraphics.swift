// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreGraphics() {
        часть0()
        часть48()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreGraphics.CGBitmapInfo.rawValue(CGBitmapInfo)", "UInt32", "{ $0.rawValue } as @Sendable (CGBitmapInfo) -> UInt32", { $0.rawValue } as @Sendable (CGBitmapInfo) -> UInt32)
        добавить("CoreGraphics.CGBitmapLayout.rawValue(CGBitmapLayout)", "UInt32", "{ $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32", { $0.rawValue } as @Sendable (CGBitmapLayout) -> UInt32)
        добавить("CoreGraphics.CGBlendMode.rawValue(CGBlendMode)", "Int32", "{ $0.rawValue } as @Sendable (CGBlendMode) -> Int32", { $0.rawValue } as @Sendable (CGBlendMode) -> Int32)
        добавить("CoreGraphics.CGCaptureOptions.rawValue(CGCaptureOptions)", "UInt32", "{ $0.rawValue } as @Sendable (CGCaptureOptions) -> UInt32", { $0.rawValue } as @Sendable (CGCaptureOptions) -> UInt32)
        добавить("CoreGraphics.CGColorConversionInfoTransformType.rawValue(CGColorConversionInfoTransformType)", "UInt32", "{ $0.rawValue } as @Sendable (CGColorConversionInfoTransformType) -> UInt32", { $0.rawValue } as @Sendable (CGColorConversionInfoTransformType) -> UInt32)
        добавить("CoreGraphics.CGColorModel.rawValue(CGColorModel)", "UInt32", "{ $0.rawValue } as @Sendable (CGColorModel) -> UInt32", { $0.rawValue } as @Sendable (CGColorModel) -> UInt32)
        добавить("CoreGraphics.CGColorRenderingIntent.rawValue(CGColorRenderingIntent)", "Int32", "{ $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32", { $0.rawValue } as @Sendable (CGColorRenderingIntent) -> Int32)
        добавить("CoreGraphics.CGColorSpaceModel.rawValue(CGColorSpaceModel)", "Int32", "{ $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32", { $0.rawValue } as @Sendable (CGColorSpaceModel) -> Int32)
        добавить("CoreGraphics.CGComponent.rawValue(CGComponent)", "UInt32", "{ $0.rawValue } as @Sendable (CGComponent) -> UInt32", { $0.rawValue } as @Sendable (CGComponent) -> UInt32)
        добавить("CoreGraphics.CGConfigureOption.rawValue(CGConfigureOption)", "UInt32", "{ $0.rawValue } as @Sendable (CGConfigureOption) -> UInt32", { $0.rawValue } as @Sendable (CGConfigureOption) -> UInt32)
        добавить("CoreGraphics.CGDisplayChangeSummaryFlags.rawValue(CGDisplayChangeSummaryFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32", { $0.rawValue } as @Sendable (CGDisplayChangeSummaryFlags) -> UInt32)
        добавить("CoreGraphics.CGDisplayStreamFrameStatus.rawValue(CGDisplayStreamFrameStatus)", "Int32", "{ $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32", { $0.rawValue } as @Sendable (CGDisplayStreamFrameStatus) -> Int32)
        добавить("CoreGraphics.CGDisplayStreamUpdateRectType.rawValue(CGDisplayStreamUpdateRectType)", "Int32", "{ $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32", { $0.rawValue } as @Sendable (CGDisplayStreamUpdateRectType) -> Int32)
        добавить("CoreGraphics.CGError.rawValue(CGError)", "Int32", "{ $0.rawValue } as @Sendable (CGError) -> Int32", { $0.rawValue } as @Sendable (CGError) -> Int32)
        добавить("CoreGraphics.CGEventField.rawValue(CGEventField)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventField) -> UInt32", { $0.rawValue } as @Sendable (CGEventField) -> UInt32)
        добавить("CoreGraphics.CGEventFilterMask.rawValue(CGEventFilterMask)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventFilterMask) -> UInt32", { $0.rawValue } as @Sendable (CGEventFilterMask) -> UInt32)
        добавить("CoreGraphics.CGEventFlags.rawValue(CGEventFlags)", "UInt64", "{ $0.rawValue } as @Sendable (CGEventFlags) -> UInt64", { $0.rawValue } as @Sendable (CGEventFlags) -> UInt64)
        добавить("CoreGraphics.CGEventMouseSubtype.rawValue(CGEventMouseSubtype)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventMouseSubtype) -> UInt32", { $0.rawValue } as @Sendable (CGEventMouseSubtype) -> UInt32)
        добавить("CoreGraphics.CGEventSourceStateID.rawValue(CGEventSourceStateID)", "Int32", "{ $0.rawValue } as @Sendable (CGEventSourceStateID) -> Int32", { $0.rawValue } as @Sendable (CGEventSourceStateID) -> Int32)
        добавить("CoreGraphics.CGEventSuppressionState.rawValue(CGEventSuppressionState)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventSuppressionState) -> UInt32", { $0.rawValue } as @Sendable (CGEventSuppressionState) -> UInt32)
        добавить("CoreGraphics.CGEventTapLocation.rawValue(CGEventTapLocation)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventTapLocation) -> UInt32", { $0.rawValue } as @Sendable (CGEventTapLocation) -> UInt32)
        добавить("CoreGraphics.CGEventTapOptions.rawValue(CGEventTapOptions)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventTapOptions) -> UInt32", { $0.rawValue } as @Sendable (CGEventTapOptions) -> UInt32)
        добавить("CoreGraphics.CGEventTapPlacement.rawValue(CGEventTapPlacement)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventTapPlacement) -> UInt32", { $0.rawValue } as @Sendable (CGEventTapPlacement) -> UInt32)
        добавить("CoreGraphics.CGEventType.rawValue(CGEventType)", "UInt32", "{ $0.rawValue } as @Sendable (CGEventType) -> UInt32", { $0.rawValue } as @Sendable (CGEventType) -> UInt32)
        добавить("CoreGraphics.CGFontPostScriptFormat.rawValue(CGFontPostScriptFormat)", "Int32", "{ $0.rawValue } as @Sendable (CGFontPostScriptFormat) -> Int32", { $0.rawValue } as @Sendable (CGFontPostScriptFormat) -> Int32)
        добавить("CoreGraphics.CGGesturePhase.rawValue(CGGesturePhase)", "UInt32", "{ $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32", { $0.rawValue } as @Sendable (CGGesturePhase) -> UInt32)
        добавить("CoreGraphics.CGGlyphDeprecatedEnum.rawValue(CGGlyphDeprecatedEnum)", "Int32", "{ $0.rawValue } as @Sendable (CGGlyphDeprecatedEnum) -> Int32", { $0.rawValue } as @Sendable (CGGlyphDeprecatedEnum) -> Int32)
        добавить("CoreGraphics.CGGradientDrawingOptions.rawValue(CGGradientDrawingOptions)", "UInt32", "{ $0.rawValue } as @Sendable (CGGradientDrawingOptions) -> UInt32", { $0.rawValue } as @Sendable (CGGradientDrawingOptions) -> UInt32)
        добавить("CoreGraphics.CGImageAlphaInfo.rawValue(CGImageAlphaInfo)", "UInt32", "{ $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32", { $0.rawValue } as @Sendable (CGImageAlphaInfo) -> UInt32)
        добавить("CoreGraphics.CGImageByteOrderInfo.rawValue(CGImageByteOrderInfo)", "UInt32", "{ $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32", { $0.rawValue } as @Sendable (CGImageByteOrderInfo) -> UInt32)
        добавить("CoreGraphics.CGImageComponentInfo.rawValue(CGImageComponentInfo)", "UInt32", "{ $0.rawValue } as @Sendable (CGImageComponentInfo) -> UInt32", { $0.rawValue } as @Sendable (CGImageComponentInfo) -> UInt32)
        добавить("CoreGraphics.CGImagePixelFormatInfo.rawValue(CGImagePixelFormatInfo)", "UInt32", "{ $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32", { $0.rawValue } as @Sendable (CGImagePixelFormatInfo) -> UInt32)
        добавить("CoreGraphics.CGInterpolationQuality.rawValue(CGInterpolationQuality)", "Int32", "{ $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32", { $0.rawValue } as @Sendable (CGInterpolationQuality) -> Int32)
        добавить("CoreGraphics.CGLineCap.rawValue(CGLineCap)", "Int32", "{ $0.rawValue } as @Sendable (CGLineCap) -> Int32", { $0.rawValue } as @Sendable (CGLineCap) -> Int32)
        добавить("CoreGraphics.CGLineJoin.rawValue(CGLineJoin)", "Int32", "{ $0.rawValue } as @Sendable (CGLineJoin) -> Int32", { $0.rawValue } as @Sendable (CGLineJoin) -> Int32)
        добавить("CoreGraphics.CGMomentumScrollPhase.rawValue(CGMomentumScrollPhase)", "UInt32", "{ $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32", { $0.rawValue } as @Sendable (CGMomentumScrollPhase) -> UInt32)
        добавить("CoreGraphics.CGMouseButton.rawValue(CGMouseButton)", "UInt32", "{ $0.rawValue } as @Sendable (CGMouseButton) -> UInt32", { $0.rawValue } as @Sendable (CGMouseButton) -> UInt32)
        добавить("CoreGraphics.CGPDFAccessPermissions.rawValue(CGPDFAccessPermissions)", "UInt32", "{ $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32", { $0.rawValue } as @Sendable (CGPDFAccessPermissions) -> UInt32)
        добавить("CoreGraphics.CGPDFBox.rawValue(CGPDFBox)", "Int32", "{ $0.rawValue } as @Sendable (CGPDFBox) -> Int32", { $0.rawValue } as @Sendable (CGPDFBox) -> Int32)
        добавить("CoreGraphics.CGPDFDataFormat.rawValue(CGPDFDataFormat)", "Int32", "{ $0.rawValue } as @Sendable (CGPDFDataFormat) -> Int32", { $0.rawValue } as @Sendable (CGPDFDataFormat) -> Int32)
        добавить("CoreGraphics.CGPDFObjectType.rawValue(CGPDFObjectType)", "Int32", "{ $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32", { $0.rawValue } as @Sendable (CGPDFObjectType) -> Int32)
        добавить("CoreGraphics.CGPDFTagType.rawValue(CGPDFTagType)", "Int32", "{ $0.rawValue } as @Sendable (CGPDFTagType) -> Int32", { $0.rawValue } as @Sendable (CGPDFTagType) -> Int32)
        добавить("CoreGraphics.CGPathDrawingMode.rawValue(CGPathDrawingMode)", "Int32", "{ $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32", { $0.rawValue } as @Sendable (CGPathDrawingMode) -> Int32)
        добавить("CoreGraphics.CGPathElementType.rawValue(CGPathElementType)", "Int32", "{ $0.rawValue } as @Sendable (CGPathElementType) -> Int32", { $0.rawValue } as @Sendable (CGPathElementType) -> Int32)
        добавить("CoreGraphics.CGPatternTiling.rawValue(CGPatternTiling)", "Int32", "{ $0.rawValue } as @Sendable (CGPatternTiling) -> Int32", { $0.rawValue } as @Sendable (CGPatternTiling) -> Int32)
        добавить("CoreGraphics.CGScreenUpdateOperation.rawValue(CGScreenUpdateOperation)", "UInt32", "{ $0.rawValue } as @Sendable (CGScreenUpdateOperation) -> UInt32", { $0.rawValue } as @Sendable (CGScreenUpdateOperation) -> UInt32)
        добавить("CoreGraphics.CGScrollEventUnit.rawValue(CGScrollEventUnit)", "UInt32", "{ $0.rawValue } as @Sendable (CGScrollEventUnit) -> UInt32", { $0.rawValue } as @Sendable (CGScrollEventUnit) -> UInt32)
        добавить("CoreGraphics.CGScrollPhase.rawValue(CGScrollPhase)", "UInt32", "{ $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32", { $0.rawValue } as @Sendable (CGScrollPhase) -> UInt32)
    }

    @available(macOS 27.3, *)
    private mutating func часть48() {
        добавить("CoreGraphics.CGTextDrawingMode.rawValue(CGTextDrawingMode)", "Int32", "{ $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32", { $0.rawValue } as @Sendable (CGTextDrawingMode) -> Int32)
        добавить("CoreGraphics.CGToneMapping.rawValue(CGToneMapping)", "UInt32", "{ $0.rawValue } as @Sendable (CGToneMapping) -> UInt32", { $0.rawValue } as @Sendable (CGToneMapping) -> UInt32)
        добавить("CoreGraphics.CGWindowBackingType.rawValue(CGWindowBackingType)", "UInt32", "{ $0.rawValue } as @Sendable (CGWindowBackingType) -> UInt32", { $0.rawValue } as @Sendable (CGWindowBackingType) -> UInt32)
        добавить("CoreGraphics.CGWindowImageOption.rawValue(CGWindowImageOption)", "UInt32", "{ $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32", { $0.rawValue } as @Sendable (CGWindowImageOption) -> UInt32)
        добавить("CoreGraphics.CGWindowLevelKey.rawValue(CGWindowLevelKey)", "Int32", "{ $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32", { $0.rawValue } as @Sendable (CGWindowLevelKey) -> Int32)
        добавить("CoreGraphics.CGWindowListOption.rawValue(CGWindowListOption)", "UInt32", "{ $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32", { $0.rawValue } as @Sendable (CGWindowListOption) -> UInt32)
        добавить("CoreGraphics.CGWindowSharingType.rawValue(CGWindowSharingType)", "UInt32", "{ $0.rawValue } as @Sendable (CGWindowSharingType) -> UInt32", { $0.rawValue } as @Sendable (CGWindowSharingType) -> UInt32)
    }
}
#endif
