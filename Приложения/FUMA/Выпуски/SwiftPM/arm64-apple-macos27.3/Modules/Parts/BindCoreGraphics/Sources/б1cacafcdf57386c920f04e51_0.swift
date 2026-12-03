// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1cacafcdf57386c920f04e51_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGContext.beginMarkedContentSequence(CGContext,CGPDFTagType)", "CGPDFMarkedContentItem?", "{ $0.beginMarkedContentSequence($1) } as @MainActor @Sendable (CGContext, CGPDFTagType) -> CGPDFMarkedContentItem?", { $0.beginMarkedContentSequence($1) } as @MainActor @Sendable (CGContext, CGPDFTagType) -> CGPDFMarkedContentItem?, главныйАктор: true)
        добавить("CoreGraphics.CGContext.beginNonStructuralMarkedContentSequence(CGContext,CGPDFTagType)", "Void", "{ $0.beginNonStructuralMarkedContentSequence($1) } as @MainActor @Sendable (CGContext, CGPDFTagType) -> Void", { $0.beginNonStructuralMarkedContentSequence($1) } as @MainActor @Sendable (CGContext, CGPDFTagType) -> Void, главныйАктор: true)
        добавить("CoreGraphics.CGContext.beginObjectReference(CGContext)", "CGPDFMarkedContentItem?", "{ $0.beginObjectReference() } as @MainActor @Sendable (CGContext) -> CGPDFMarkedContentItem?", { $0.beginObjectReference() } as @MainActor @Sendable (CGContext) -> CGPDFMarkedContentItem?, главныйАктор: true)
        добавить("CoreGraphics.CGContext.endMarkedContentSequence(CGContext)", "Void", "{ $0.endMarkedContentSequence() } as @MainActor @Sendable (CGContext) -> Void", { $0.endMarkedContentSequence() } as @MainActor @Sendable (CGContext) -> Void, главныйАктор: true)
        добавить("CoreGraphics.CGContext.endObjectReference(CGContext)", "Void", "{ $0.endObjectReference() } as @MainActor @Sendable (CGContext) -> Void", { $0.endObjectReference() } as @MainActor @Sendable (CGContext) -> Void, главныйАктор: true)
        добавить("CoreGraphics.CGPDFMarkedContentItem.!=(CGPDFMarkedContentItem,CGPDFMarkedContentItem)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CGPDFMarkedContentItem, CGPDFMarkedContentItem) -> Bool", { $0 != $1 } as @MainActor @Sendable (CGPDFMarkedContentItem, CGPDFMarkedContentItem) -> Bool, главныйАктор: true)
        добавить("CoreGraphics.CGPDFMarkedContentItem.==(CGPDFMarkedContentItem,CGPDFMarkedContentItem)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CGPDFMarkedContentItem, CGPDFMarkedContentItem) -> Bool", { $0 == $1 } as @MainActor @Sendable (CGPDFMarkedContentItem, CGPDFMarkedContentItem) -> Bool, главныйАктор: true)
        добавить("CoreGraphics.CGPDFMarkedContentItem.hashValue(CGPDFMarkedContentItem)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CGPDFMarkedContentItem) -> Int", { $0.hashValue } as @MainActor @Sendable (CGPDFMarkedContentItem) -> Int, главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.!=(CGPDFStructureElement,CGPDFStructureElement)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Bool", { $0 != $1 } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Bool, главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.==(CGPDFStructureElement,CGPDFStructureElement)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Bool", { $0 == $1 } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Bool, главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.!=(CGPDFStructureElement.Attributes,CGPDFStructureElement.Attributes)", "Bool", "{ $0 != $1 } as @Sendable (CGPDFStructureElement.Attributes, CGPDFStructureElement.Attributes) -> Bool", { $0 != $1 } as @Sendable (CGPDFStructureElement.Attributes, CGPDFStructureElement.Attributes) -> Bool)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.==(CGPDFStructureElement.Attributes,CGPDFStructureElement.Attributes)", "Bool", "{ $0 == $1 } as @Sendable (CGPDFStructureElement.Attributes, CGPDFStructureElement.Attributes) -> Bool", { $0 == $1 } as @Sendable (CGPDFStructureElement.Attributes, CGPDFStructureElement.Attributes) -> Bool)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.actualText(CGPDFStructureElement.Attributes)", "String?", "{ $0.actualText } as @Sendable (CGPDFStructureElement.Attributes) -> String?", { $0.actualText } as @Sendable (CGPDFStructureElement.Attributes) -> String?)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.alternativeText(CGPDFStructureElement.Attributes)", "String?", "{ $0.alternativeText } as @Sendable (CGPDFStructureElement.Attributes) -> String?", { $0.alternativeText } as @Sendable (CGPDFStructureElement.Attributes) -> String?)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.expansionText(CGPDFStructureElement.Attributes)", "String?", "{ $0.expansionText } as @Sendable (CGPDFStructureElement.Attributes) -> String?", { $0.expansionText } as @Sendable (CGPDFStructureElement.Attributes) -> String?)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.hashValue(CGPDFStructureElement.Attributes)", "Int", "{ $0.hashValue } as @Sendable (CGPDFStructureElement.Attributes) -> Int", { $0.hashValue } as @Sendable (CGPDFStructureElement.Attributes) -> Int)
        добавить("CoreGraphics.CGPDFStructureElement.Attributes.title(CGPDFStructureElement.Attributes)", "String?", "{ $0.title } as @Sendable (CGPDFStructureElement.Attributes) -> String?", { $0.title } as @Sendable (CGPDFStructureElement.Attributes) -> String?)
        добавить("CoreGraphics.CGPDFStructureElement.hashValue(CGPDFStructureElement)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CGPDFStructureElement) -> Int", { $0.hashValue } as @MainActor @Sendable (CGPDFStructureElement) -> Int, главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.init(tagType:CGPDFTagType)", "CGPDFStructureElement", "{ CGPDFStructureElement(tagType: $0) } as @MainActor @Sendable (CGPDFTagType) -> CGPDFStructureElement", { CGPDFStructureElement(tagType: $0) } as @MainActor @Sendable (CGPDFTagType) -> CGPDFStructureElement, главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.init(tagType:CGPDFTagType,attributes:CGPDFStructureElement.Attributes)", "CGPDFStructureElement", "{ CGPDFStructureElement(tagType: $0, attributes: $1) } as @MainActor @Sendable (CGPDFTagType, CGPDFStructureElement.Attributes) -> CGPDFStructureElement", { CGPDFStructureElement(tagType: $0, attributes: $1) } as @MainActor @Sendable (CGPDFTagType, CGPDFStructureElement.Attributes) -> CGPDFStructureElement, главныйАктор: true)
        добавить("CoreGraphics.CGPDFTagType.artifact()", "CGPDFTagType", "{ CGPDFTagType.artifact } as @Sendable () -> CGPDFTagType", { CGPDFTagType.artifact } as @Sendable () -> CGPDFTagType)
    }
}
#endif
