// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import PaperKit
import PencilKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcca9bf8ca8eeab639822e494_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьИзменение("PaperKit.MarkupOrderedSet.removeStroke(MarkupOrderedSet,Foundation.UUID) mutating", "PencilKit.PKStroke?", "{ $0.removeStroke(for: $1) } as @Sendable (inout MarkupOrderedSet, Foundation.UUID) -> PencilKit.PKStroke?", { $0.removeStroke(for: $1) } as @Sendable (inout MarkupOrderedSet, Foundation.UUID) -> PencilKit.PKStroke?, зависимости: ["PencilKit"])
        добавить("PaperKit.MarkupOrderedSet.strokes(MarkupOrderedSet)", "[PencilKit.PKStroke]", "{ $0.strokes } as @Sendable (MarkupOrderedSet) -> [PencilKit.PKStroke]", { $0.strokes } as @Sendable (MarkupOrderedSet) -> [PencilKit.PKStroke], зависимости: ["PencilKit"])
        добавить("PaperKit.MarkupOrderedSet.subscript(MarkupOrderedSet,Foundation.UUID)", "PencilKit.PKStroke?", "{ $0[$1] } as @Sendable (MarkupOrderedSet, Foundation.UUID) -> PencilKit.PKStroke?", { $0[$1] } as @Sendable (MarkupOrderedSet, Foundation.UUID) -> PencilKit.PKStroke?, зависимости: ["PencilKit"])
        добавитьИзменение("PaperKit.PKStroke.applyTransform(PencilKit.PKStroke,CGAffineTransform) mutating", "Void", "{ $0.applyTransform($1) } as @Sendable (inout PencilKit.PKStroke, CGAffineTransform) -> Void", { $0.applyTransform($1) } as @Sendable (inout PencilKit.PKStroke, CGAffineTransform) -> Void, зависимости: ["PencilKit"])
        добавить("PaperKit.PKStroke.frame(PencilKit.PKStroke)", "CGRect", "{ $0.frame } as @Sendable (PencilKit.PKStroke) -> CGRect", { $0.frame } as @Sendable (PencilKit.PKStroke) -> CGRect, зависимости: ["PencilKit"])
        добавитьИзменение("PaperKit.PKStroke.frame(PencilKit.PKStroke,CGRect) set", "Void", "{ $0.frame = $1 } as @Sendable (inout PencilKit.PKStroke, CGRect) -> Void", { $0.frame = $1 } as @Sendable (inout PencilKit.PKStroke, CGRect) -> Void, зависимости: ["PencilKit"])
        добавить("PaperKit.PKStroke.renderFrame(PencilKit.PKStroke)", "CGRect", "{ $0.renderFrame } as @Sendable (PencilKit.PKStroke) -> CGRect", { $0.renderFrame } as @Sendable (PencilKit.PKStroke) -> CGRect, зависимости: ["PencilKit"])
        добавить("PaperKit.PKStroke.rotation(PencilKit.PKStroke)", "CGFloat", "{ $0.rotation } as @Sendable (PencilKit.PKStroke) -> CGFloat", { $0.rotation } as @Sendable (PencilKit.PKStroke) -> CGFloat, зависимости: ["PencilKit"])
        добавитьИзменение("PaperKit.PKStroke.rotation(PencilKit.PKStroke,CGFloat) set", "Void", "{ $0.rotation = $1 } as @Sendable (inout PencilKit.PKStroke, CGFloat) -> Void", { $0.rotation = $1 } as @Sendable (inout PencilKit.PKStroke, CGFloat) -> Void, зависимости: ["PencilKit"])
        добавитьИзменение("PaperKit.PaperMarkup.append(PaperMarkup,PencilKit.PKDrawing) mutating", "Void", "{ $0.append(contentsOf: $1) } as @Sendable (inout PaperMarkup, PencilKit.PKDrawing) -> Void", { $0.append(contentsOf: $1) } as @Sendable (inout PaperMarkup, PencilKit.PKDrawing) -> Void, зависимости: ["PencilKit"])
    }
}
#endif
