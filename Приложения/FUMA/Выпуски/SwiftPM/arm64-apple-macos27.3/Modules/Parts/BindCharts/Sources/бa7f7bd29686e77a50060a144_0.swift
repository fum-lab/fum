// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Charts
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa7f7bd29686e77a50060a144_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Charts.AnyChartSymbolShape.animatableData(AnyChartSymbolShape)", "SwiftUI.EmptyAnimatableData", "{ $0.animatableData } as @Sendable (AnyChartSymbolShape) -> SwiftUI.EmptyAnimatableData", { $0.animatableData } as @Sendable (AnyChartSymbolShape) -> SwiftUI.EmptyAnimatableData, зависимости: ["SwiftUI"])
        добавитьИзменение("Charts.AnyChartSymbolShape.animatableData(AnyChartSymbolShape,SwiftUI.EmptyAnimatableData) set", "Void", "{ $0.animatableData = $1 } as @Sendable (inout AnyChartSymbolShape, SwiftUI.EmptyAnimatableData) -> Void", { $0.animatableData = $1 } as @Sendable (inout AnyChartSymbolShape, SwiftUI.EmptyAnimatableData) -> Void, зависимости: ["SwiftUI"])
        добавить("Charts.AnyChartSymbolShape.layoutDirectionBehavior(AnyChartSymbolShape)", "SwiftUI.LayoutDirectionBehavior", "{ $0.layoutDirectionBehavior } as @Sendable (AnyChartSymbolShape) -> SwiftUI.LayoutDirectionBehavior", { $0.layoutDirectionBehavior } as @Sendable (AnyChartSymbolShape) -> SwiftUI.LayoutDirectionBehavior, зависимости: ["SwiftUI"])
        добавить("Charts.AnyChartSymbolShape.path(AnyChartSymbolShape,CGRect)", "SwiftUI.Path", "{ $0.path(in: $1) } as @Sendable (AnyChartSymbolShape, CGRect) -> SwiftUI.Path", { $0.path(in: $1) } as @Sendable (AnyChartSymbolShape, CGRect) -> SwiftUI.Path, зависимости: ["SwiftUI"])
        добавить("Charts.AnyChartSymbolShape.role()", "SwiftUI.ShapeRole", "{ AnyChartSymbolShape.role } as @Sendable () -> SwiftUI.ShapeRole", { AnyChartSymbolShape.role } as @Sendable () -> SwiftUI.ShapeRole, зависимости: ["SwiftUI"])
        добавить("Charts.AnyChartSymbolShape.sizeThatFits(AnyChartSymbolShape,SwiftUI.ProposedViewSize)", "CGSize", "{ $0.sizeThatFits($1) } as @Sendable (AnyChartSymbolShape, SwiftUI.ProposedViewSize) -> CGSize", { $0.sizeThatFits($1) } as @Sendable (AnyChartSymbolShape, SwiftUI.ProposedViewSize) -> CGSize, зависимости: ["SwiftUI"])
        добавить("Charts.AnyGradient.!=(SwiftUI.AnyGradient,SwiftUI.AnyGradient)", "Bool", "{ $0 != $1 } as @Sendable (SwiftUI.AnyGradient, SwiftUI.AnyGradient) -> Bool", { $0 != $1 } as @Sendable (SwiftUI.AnyGradient, SwiftUI.AnyGradient) -> Bool, зависимости: ["SwiftUI"])
        добавить("Charts.AxisGridLine.init(centered:Bool?,stroke:SwiftUI.StrokeStyle?)", "AxisGridLine", "{ AxisGridLine(centered: $0, stroke: $1) } as @MainActor @Sendable (Bool?, SwiftUI.StrokeStyle?) -> AxisGridLine", { AxisGridLine(centered: $0, stroke: $1) } as @MainActor @Sendable (Bool?, SwiftUI.StrokeStyle?) -> AxisGridLine, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("Charts.AxisTick.init(centered:Bool?,length:AxisTick.Length,stroke:SwiftUI.StrokeStyle?)", "AxisTick", "{ AxisTick(centered: $0, length: $1, stroke: $2) } as @MainActor @Sendable (Bool?, AxisTick.Length, SwiftUI.StrokeStyle?) -> AxisTick", { AxisTick(centered: $0, length: $1, stroke: $2) } as @MainActor @Sendable (Bool?, AxisTick.Length, SwiftUI.StrokeStyle?) -> AxisTick, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("Charts.AxisTick.init(centered:Bool?,length:CGFloat,stroke:SwiftUI.StrokeStyle?)", "AxisTick", "{ AxisTick(centered: $0, length: $1, stroke: $2) } as @MainActor @Sendable (Bool?, CGFloat, SwiftUI.StrokeStyle?) -> AxisTick", { AxisTick(centered: $0, length: $1, stroke: $2) } as @MainActor @Sendable (Bool?, CGFloat, SwiftUI.StrokeStyle?) -> AxisTick, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("Charts.BasicChartSymbolShape.animatableData(BasicChartSymbolShape)", "SwiftUI.EmptyAnimatableData", "{ $0.animatableData } as @Sendable (BasicChartSymbolShape) -> SwiftUI.EmptyAnimatableData", { $0.animatableData } as @Sendable (BasicChartSymbolShape) -> SwiftUI.EmptyAnimatableData, зависимости: ["SwiftUI"])
        добавитьИзменение("Charts.BasicChartSymbolShape.animatableData(BasicChartSymbolShape,SwiftUI.EmptyAnimatableData) set", "Void", "{ $0.animatableData = $1 } as @Sendable (inout BasicChartSymbolShape, SwiftUI.EmptyAnimatableData) -> Void", { $0.animatableData = $1 } as @Sendable (inout BasicChartSymbolShape, SwiftUI.EmptyAnimatableData) -> Void, зависимости: ["SwiftUI"])
        добавить("Charts.BasicChartSymbolShape.layoutDirectionBehavior(BasicChartSymbolShape)", "SwiftUI.LayoutDirectionBehavior", "{ $0.layoutDirectionBehavior } as @Sendable (BasicChartSymbolShape) -> SwiftUI.LayoutDirectionBehavior", { $0.layoutDirectionBehavior } as @Sendable (BasicChartSymbolShape) -> SwiftUI.LayoutDirectionBehavior, зависимости: ["SwiftUI"])
        добавить("Charts.BasicChartSymbolShape.path(BasicChartSymbolShape,CGRect)", "SwiftUI.Path", "{ $0.path(in: $1) } as @Sendable (BasicChartSymbolShape, CGRect) -> SwiftUI.Path", { $0.path(in: $1) } as @Sendable (BasicChartSymbolShape, CGRect) -> SwiftUI.Path, зависимости: ["SwiftUI"])
        добавить("Charts.BasicChartSymbolShape.role()", "SwiftUI.ShapeRole", "{ BasicChartSymbolShape.role } as @Sendable () -> SwiftUI.ShapeRole", { BasicChartSymbolShape.role } as @Sendable () -> SwiftUI.ShapeRole, зависимости: ["SwiftUI"])
        добавить("Charts.BasicChartSymbolShape.sizeThatFits(BasicChartSymbolShape,SwiftUI.ProposedViewSize)", "CGSize", "{ $0.sizeThatFits($1) } as @Sendable (BasicChartSymbolShape, SwiftUI.ProposedViewSize) -> CGSize", { $0.sizeThatFits($1) } as @Sendable (BasicChartSymbolShape, SwiftUI.ProposedViewSize) -> CGSize, зависимости: ["SwiftUI"])
        добавить("Charts.ChartProxy.angle(ChartProxy,CGPoint)", "SwiftUI.Angle", "{ $0.angle(at: $1) } as @MainActor @Sendable (ChartProxy, CGPoint) -> SwiftUI.Angle", { $0.angle(at: $1) } as @MainActor @Sendable (ChartProxy, CGPoint) -> SwiftUI.Angle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("Charts.ChartProxy.selectAngleValue(ChartProxy,SwiftUI.Angle)", "Void", "{ $0.selectAngleValue(at: $1) } as @MainActor @Sendable (ChartProxy, SwiftUI.Angle) -> Void", { $0.selectAngleValue(at: $1) } as @MainActor @Sendable (ChartProxy, SwiftUI.Angle) -> Void, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("Charts.Circle.animatableData(SwiftUI.Circle)", "SwiftUI.EmptyAnimatableData", "{ $0.animatableData } as @Sendable (SwiftUI.Circle) -> SwiftUI.EmptyAnimatableData", { $0.animatableData } as @Sendable (SwiftUI.Circle) -> SwiftUI.EmptyAnimatableData, зависимости: ["SwiftUI"])
        добавитьИзменение("Charts.Circle.animatableData(SwiftUI.Circle,SwiftUI.EmptyAnimatableData) set", "Void", "{ $0.animatableData = $1 } as @Sendable (inout SwiftUI.Circle, SwiftUI.EmptyAnimatableData) -> Void", { $0.animatableData = $1 } as @Sendable (inout SwiftUI.Circle, SwiftUI.EmptyAnimatableData) -> Void, зависимости: ["SwiftUI"])
        добавить("Charts.Circle.circle()", "SwiftUI.Circle", "{ SwiftUI.Circle.circle } as @Sendable () -> SwiftUI.Circle", { SwiftUI.Circle.circle } as @Sendable () -> SwiftUI.Circle, зависимости: ["SwiftUI"])
        добавить("Charts.Circle.layoutDirectionBehavior(SwiftUI.Circle)", "SwiftUI.LayoutDirectionBehavior", "{ $0.layoutDirectionBehavior } as @Sendable (SwiftUI.Circle) -> SwiftUI.LayoutDirectionBehavior", { $0.layoutDirectionBehavior } as @Sendable (SwiftUI.Circle) -> SwiftUI.LayoutDirectionBehavior, зависимости: ["SwiftUI"])
        добавить("Charts.Circle.perceptualUnitRect(SwiftUI.Circle)", "CGRect", "{ $0.perceptualUnitRect } as @Sendable (SwiftUI.Circle) -> CGRect", { $0.perceptualUnitRect } as @Sendable (SwiftUI.Circle) -> CGRect, зависимости: ["SwiftUI"])
        добавить("Charts.Circle.role()", "SwiftUI.ShapeRole", "{ SwiftUI.Circle.role } as @Sendable () -> SwiftUI.ShapeRole", { SwiftUI.Circle.role } as @Sendable () -> SwiftUI.ShapeRole, зависимости: ["SwiftUI"])
        добавить("Charts.Gradient.!=(SwiftUI.Gradient,SwiftUI.Gradient)", "Bool", "{ $0 != $1 } as @Sendable (SwiftUI.Gradient, SwiftUI.Gradient) -> Bool", { $0 != $1 } as @Sendable (SwiftUI.Gradient, SwiftUI.Gradient) -> Bool, зависимости: ["SwiftUI"])
        добавить("Charts.PagingScrollTargetBehavior.paging()", "SwiftUI.PagingScrollTargetBehavior", "{ SwiftUI.PagingScrollTargetBehavior.paging } as @MainActor @Sendable () -> SwiftUI.PagingScrollTargetBehavior", { SwiftUI.PagingScrollTargetBehavior.paging } as @MainActor @Sendable () -> SwiftUI.PagingScrollTargetBehavior, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
