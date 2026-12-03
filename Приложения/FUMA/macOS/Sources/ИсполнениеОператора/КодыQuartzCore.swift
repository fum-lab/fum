// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыQuartzCore() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("QuartzCore.CAAnimationCalculationMode.rawValue(CAAnimationCalculationMode)", "String", "{ $0.rawValue } as @Sendable (CAAnimationCalculationMode) -> String", { $0.rawValue } as @Sendable (CAAnimationCalculationMode) -> String)
        добавить("QuartzCore.CAAnimationRotationMode.rawValue(CAAnimationRotationMode)", "String", "{ $0.rawValue } as @Sendable (CAAnimationRotationMode) -> String", { $0.rawValue } as @Sendable (CAAnimationRotationMode) -> String)
        добавить("QuartzCore.CAAutoresizingMask.rawValue(CAAutoresizingMask)", "UInt32", "{ $0.rawValue } as @Sendable (CAAutoresizingMask) -> UInt32", { $0.rawValue } as @Sendable (CAAutoresizingMask) -> UInt32)
        добавить("QuartzCore.CAConstraintAttribute.rawValue(CAConstraintAttribute)", "Int32", "{ $0.rawValue } as @Sendable (CAConstraintAttribute) -> Int32", { $0.rawValue } as @Sendable (CAConstraintAttribute) -> Int32)
        добавить("QuartzCore.CACornerMask.rawValue(CACornerMask)", "UInt", "{ $0.rawValue } as @Sendable (CACornerMask) -> UInt", { $0.rawValue } as @Sendable (CACornerMask) -> UInt)
        добавить("QuartzCore.CAEdgeAntialiasingMask.rawValue(CAEdgeAntialiasingMask)", "UInt32", "{ $0.rawValue } as @Sendable (CAEdgeAntialiasingMask) -> UInt32", { $0.rawValue } as @Sendable (CAEdgeAntialiasingMask) -> UInt32)
        добавить("QuartzCore.CAEmitterLayerEmitterMode.rawValue(CAEmitterLayerEmitterMode)", "String", "{ $0.rawValue } as @Sendable (CAEmitterLayerEmitterMode) -> String", { $0.rawValue } as @Sendable (CAEmitterLayerEmitterMode) -> String)
        добавить("QuartzCore.CAEmitterLayerEmitterShape.rawValue(CAEmitterLayerEmitterShape)", "String", "{ $0.rawValue } as @Sendable (CAEmitterLayerEmitterShape) -> String", { $0.rawValue } as @Sendable (CAEmitterLayerEmitterShape) -> String)
        добавить("QuartzCore.CAEmitterLayerRenderMode.rawValue(CAEmitterLayerRenderMode)", "String", "{ $0.rawValue } as @Sendable (CAEmitterLayerRenderMode) -> String", { $0.rawValue } as @Sendable (CAEmitterLayerRenderMode) -> String)
        добавить("QuartzCore.CAGradientLayerType.rawValue(CAGradientLayerType)", "String", "{ $0.rawValue } as @Sendable (CAGradientLayerType) -> String", { $0.rawValue } as @Sendable (CAGradientLayerType) -> String)
        добавить("QuartzCore.CALayer.DynamicRange.rawValue(CALayer.DynamicRange)", "String", "{ $0.rawValue } as @Sendable (CALayer.DynamicRange) -> String", { $0.rawValue } as @Sendable (CALayer.DynamicRange) -> String)
        добавить("QuartzCore.CALayer.ToneMapMode.rawValue(CALayer.ToneMapMode)", "String", "{ $0.rawValue } as @Sendable (CALayer.ToneMapMode) -> String", { $0.rawValue } as @Sendable (CALayer.ToneMapMode) -> String)
        добавить("QuartzCore.CALayerContentsFilter.rawValue(CALayerContentsFilter)", "String", "{ $0.rawValue } as @Sendable (CALayerContentsFilter) -> String", { $0.rawValue } as @Sendable (CALayerContentsFilter) -> String)
        добавить("QuartzCore.CALayerContentsFormat.rawValue(CALayerContentsFormat)", "String", "{ $0.rawValue } as @Sendable (CALayerContentsFormat) -> String", { $0.rawValue } as @Sendable (CALayerContentsFormat) -> String)
        добавить("QuartzCore.CALayerContentsGravity.rawValue(CALayerContentsGravity)", "String", "{ $0.rawValue } as @Sendable (CALayerContentsGravity) -> String", { $0.rawValue } as @Sendable (CALayerContentsGravity) -> String)
        добавить("QuartzCore.CALayerCornerCurve.rawValue(CALayerCornerCurve)", "String", "{ $0.rawValue } as @Sendable (CALayerCornerCurve) -> String", { $0.rawValue } as @Sendable (CALayerCornerCurve) -> String)
        добавить("QuartzCore.CAMediaTimingFillMode.rawValue(CAMediaTimingFillMode)", "String", "{ $0.rawValue } as @Sendable (CAMediaTimingFillMode) -> String", { $0.rawValue } as @Sendable (CAMediaTimingFillMode) -> String)
        добавить("QuartzCore.CAMediaTimingFunctionName.rawValue(CAMediaTimingFunctionName)", "String", "{ $0.rawValue } as @Sendable (CAMediaTimingFunctionName) -> String", { $0.rawValue } as @Sendable (CAMediaTimingFunctionName) -> String)
        добавить("QuartzCore.CAScrollLayerScrollMode.rawValue(CAScrollLayerScrollMode)", "String", "{ $0.rawValue } as @Sendable (CAScrollLayerScrollMode) -> String", { $0.rawValue } as @Sendable (CAScrollLayerScrollMode) -> String)
        добавить("QuartzCore.CAShapeLayerFillRule.rawValue(CAShapeLayerFillRule)", "String", "{ $0.rawValue } as @Sendable (CAShapeLayerFillRule) -> String", { $0.rawValue } as @Sendable (CAShapeLayerFillRule) -> String)
        добавить("QuartzCore.CAShapeLayerLineCap.rawValue(CAShapeLayerLineCap)", "String", "{ $0.rawValue } as @Sendable (CAShapeLayerLineCap) -> String", { $0.rawValue } as @Sendable (CAShapeLayerLineCap) -> String)
        добавить("QuartzCore.CAShapeLayerLineJoin.rawValue(CAShapeLayerLineJoin)", "String", "{ $0.rawValue } as @Sendable (CAShapeLayerLineJoin) -> String", { $0.rawValue } as @Sendable (CAShapeLayerLineJoin) -> String)
        добавить("QuartzCore.CATextLayerAlignmentMode.rawValue(CATextLayerAlignmentMode)", "String", "{ $0.rawValue } as @Sendable (CATextLayerAlignmentMode) -> String", { $0.rawValue } as @Sendable (CATextLayerAlignmentMode) -> String)
        добавить("QuartzCore.CATextLayerTruncationMode.rawValue(CATextLayerTruncationMode)", "String", "{ $0.rawValue } as @Sendable (CATextLayerTruncationMode) -> String", { $0.rawValue } as @Sendable (CATextLayerTruncationMode) -> String)
        добавить("QuartzCore.CATransitionSubtype.rawValue(CATransitionSubtype)", "String", "{ $0.rawValue } as @Sendable (CATransitionSubtype) -> String", { $0.rawValue } as @Sendable (CATransitionSubtype) -> String)
        добавить("QuartzCore.CATransitionType.rawValue(CATransitionType)", "String", "{ $0.rawValue } as @Sendable (CATransitionType) -> String", { $0.rawValue } as @Sendable (CATransitionType) -> String)
        добавить("QuartzCore.CAValueFunctionName.rawValue(CAValueFunctionName)", "String", "{ $0.rawValue } as @Sendable (CAValueFunctionName) -> String", { $0.rawValue } as @Sendable (CAValueFunctionName) -> String)
    }
}
#endif
