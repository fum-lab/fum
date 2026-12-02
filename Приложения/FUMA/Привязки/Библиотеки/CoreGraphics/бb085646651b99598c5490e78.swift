// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Darwin
import Foundation

extension КаталогAPI {
    mutating func бb085646651b99598c5490e78() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGContext.addStructureTreeRootChild(CGContext,CGPDFStructureElement)", "Darwin.OSStatus", "{ $0.addStructureTreeRootChild($1) } as @MainActor @Sendable (CGContext, CGPDFStructureElement) -> Darwin.OSStatus", { $0.addStructureTreeRootChild($1) } as @MainActor @Sendable (CGContext, CGPDFStructureElement) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.addChild(CGPDFStructureElement,CGPDFStructureElement)", "Darwin.OSStatus", "{ $0.addChild($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Darwin.OSStatus", { $0.addChild($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.addMarkedContentItem(CGPDFStructureElement,CGPDFMarkedContentItem)", "Darwin.OSStatus", "{ $0.addMarkedContentItem($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFMarkedContentItem) -> Darwin.OSStatus", { $0.addMarkedContentItem($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFMarkedContentItem) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
