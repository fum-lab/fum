// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import PDFKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7b1f685f14767ef3c8ad831f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PDFKit.PDFAnnotation.draw(PDFAnnotation,PDFDisplayBox,CoreGraphics.CGContext)", "Void", "{ $0.draw(with: $1, in: $2) } as @MainActor @Sendable (PDFAnnotation, PDFDisplayBox, CoreGraphics.CGContext) -> Void", { $0.draw(with: $1, in: $2) } as @MainActor @Sendable (PDFAnnotation, PDFDisplayBox, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFDocument.documentRef(PDFDocument)", "CoreGraphics.CGPDFDocument?", "{ $0.documentRef } as @MainActor @Sendable (PDFDocument) -> CoreGraphics.CGPDFDocument?", { $0.documentRef } as @MainActor @Sendable (PDFDocument) -> CoreGraphics.CGPDFDocument?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFPage.draw(PDFPage,PDFDisplayBox,CoreGraphics.CGContext)", "Void", "{ $0.draw(with: $1, to: $2) } as @MainActor @Sendable (PDFPage, PDFDisplayBox, CoreGraphics.CGContext) -> Void", { $0.draw(with: $1, to: $2) } as @MainActor @Sendable (PDFPage, PDFDisplayBox, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFPage.pageRef(PDFPage)", "CoreGraphics.CGPDFPage?", "{ $0.pageRef } as @MainActor @Sendable (PDFPage) -> CoreGraphics.CGPDFPage?", { $0.pageRef } as @MainActor @Sendable (PDFPage) -> CoreGraphics.CGPDFPage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFPage.transform(PDFPage,CoreGraphics.CGContext,PDFDisplayBox)", "Void", "{ $0.transform($1, for: $2) } as @MainActor @Sendable (PDFPage, CoreGraphics.CGContext, PDFDisplayBox) -> Void", { $0.transform($1, for: $2) } as @MainActor @Sendable (PDFPage, CoreGraphics.CGContext, PDFDisplayBox) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFView.draw(PDFView,PDFPage,CoreGraphics.CGContext)", "Void", "{ $0.draw($1, to: $2) } as @MainActor @Sendable (PDFView, PDFPage, CoreGraphics.CGContext) -> Void", { $0.draw($1, to: $2) } as @MainActor @Sendable (PDFView, PDFPage, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("PDFKit.PDFView.drawPagePost(PDFView,PDFPage,CoreGraphics.CGContext)", "Void", "{ $0.drawPagePost($1, to: $2) } as @MainActor @Sendable (PDFView, PDFPage, CoreGraphics.CGContext) -> Void", { $0.drawPagePost($1, to: $2) } as @MainActor @Sendable (PDFView, PDFPage, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
