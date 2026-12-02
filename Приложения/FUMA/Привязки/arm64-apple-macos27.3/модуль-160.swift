// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Darwin
import Foundation

extension КаталогAPI {
    mutating func модуль160() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGAssociateMouseAndMouseCursorPosition(Darwin.boolean_t)", "CGError", "CoreGraphics.CGAssociateMouseAndMouseCursorPosition as @Sendable (Darwin.boolean_t) -> CGError", CoreGraphics.CGAssociateMouseAndMouseCursorPosition as @Sendable (Darwin.boolean_t) -> CGError, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGContext.addStructureTreeRootChild(CGContext,CGPDFStructureElement)", "Darwin.OSStatus", "{ $0.addStructureTreeRootChild($1) } as @MainActor @Sendable (CGContext, CGPDFStructureElement) -> Darwin.OSStatus", { $0.addStructureTreeRootChild($1) } as @MainActor @Sendable (CGContext, CGPDFStructureElement) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreGraphics.CGDisplayFade(CGDisplayFadeReservationToken,CGDisplayFadeInterval,CGDisplayBlendFraction,CGDisplayBlendFraction,Float,Float,Float,Darwin.boolean_t)", "CGError", "CoreGraphics.CGDisplayFade as @Sendable (CGDisplayFadeReservationToken, CGDisplayFadeInterval, CGDisplayBlendFraction, CGDisplayBlendFraction, Float, Float, Float, Darwin.boolean_t) -> CGError", CoreGraphics.CGDisplayFade as @Sendable (CGDisplayFadeReservationToken, CGDisplayFadeInterval, CGDisplayBlendFraction, CGDisplayBlendFraction, Float, Float, Float, Darwin.boolean_t) -> CGError, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsActive(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsActive as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsActive as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsAlwaysInMirrorSet(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsAlwaysInMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsAlwaysInMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsAsleep(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsAsleep as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsAsleep as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsBuiltin(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsBuiltin as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsBuiltin as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsInHWMirrorSet(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsInHWMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsInHWMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsInMirrorSet(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsInMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsInMirrorSet as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsMain(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsMain as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsMain as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsOnline(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsOnline as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsOnline as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayIsStereo(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayIsStereo as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayIsStereo as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplaySetStereoOperation(CGDirectDisplayID,Darwin.boolean_t,Darwin.boolean_t,CGConfigureOption)", "CGError", "CoreGraphics.CGDisplaySetStereoOperation as @Sendable (CGDirectDisplayID, Darwin.boolean_t, Darwin.boolean_t, CGConfigureOption) -> CGError", CoreGraphics.CGDisplaySetStereoOperation as @Sendable (CGDirectDisplayID, Darwin.boolean_t, Darwin.boolean_t, CGConfigureOption) -> CGError, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGDisplayUsesOpenGLAcceleration(CGDirectDisplayID)", "Darwin.boolean_t", "CoreGraphics.CGDisplayUsesOpenGLAcceleration as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t", CoreGraphics.CGDisplayUsesOpenGLAcceleration as @Sendable (CGDirectDisplayID) -> Darwin.boolean_t, зависимости: ["Darwin"])
        добавить("CoreGraphics.CGPDFStructureElement.addChild(CGPDFStructureElement,CGPDFStructureElement)", "Darwin.OSStatus", "{ $0.addChild($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Darwin.OSStatus", { $0.addChild($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFStructureElement) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreGraphics.CGPDFStructureElement.addMarkedContentItem(CGPDFStructureElement,CGPDFMarkedContentItem)", "Darwin.OSStatus", "{ $0.addMarkedContentItem($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFMarkedContentItem) -> Darwin.OSStatus", { $0.addMarkedContentItem($1) } as @MainActor @Sendable (CGPDFStructureElement, CGPDFMarkedContentItem) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
