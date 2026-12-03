// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PencilKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3dd68466556e8d308ce23c15_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("PencilKit.PKDrawing.draw(PKDrawing,CoreGraphics.CGContext,CGRect,CGRect,Bool) async", "Void", "{ await $0.draw(in: $1, frame: $2, from: $3, darkUserInterfaceStyle: $4) } as @MainActor @Sendable (PKDrawing, CoreGraphics.CGContext, CGRect, CGRect, Bool) async -> Void", { await $0.draw(in: $1, frame: $2, from: $3, darkUserInterfaceStyle: $4) } as @MainActor @Sendable (PKDrawing, CoreGraphics.CGContext, CGRect, CGRect, Bool) async -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PencilKit.PKStrokePath.bezierRepresentation(PKStrokePath)", "CoreGraphics.CGPath", "{ $0.bezierRepresentation } as @MainActor @Sendable (PKStrokePath) -> CoreGraphics.CGPath", { $0.bezierRepresentation } as @MainActor @Sendable (PKStrokePath) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PencilKit.PKStrokePathReference.bezierRepresentation(PKStrokePathReference)", "CoreGraphics.CGPath", "{ $0.bezierRepresentation } as @MainActor @Sendable (PKStrokePathReference) -> CoreGraphics.CGPath", { $0.bezierRepresentation } as @MainActor @Sendable (PKStrokePathReference) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
