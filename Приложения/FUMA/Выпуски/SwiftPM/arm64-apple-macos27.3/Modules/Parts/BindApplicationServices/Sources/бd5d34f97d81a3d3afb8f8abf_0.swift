// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd5d34f97d81a3d3afb8f8abf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ApplicationServices.HIShapeDifference(HIShape,HIShape,HIMutableShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeDifference as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus", ApplicationServices.HIShapeDifference as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeInset(HIMutableShape,CGFloat,CGFloat)", "Darwin.OSStatus", "ApplicationServices.HIShapeInset as @MainActor @Sendable (HIMutableShape, CGFloat, CGFloat) -> Darwin.OSStatus", ApplicationServices.HIShapeInset as @MainActor @Sendable (HIMutableShape, CGFloat, CGFloat) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeIntersect(HIShape,HIShape,HIMutableShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeIntersect as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus", ApplicationServices.HIShapeIntersect as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeOffset(HIMutableShape,CGFloat,CGFloat)", "Darwin.OSStatus", "ApplicationServices.HIShapeOffset as @MainActor @Sendable (HIMutableShape, CGFloat, CGFloat) -> Darwin.OSStatus", ApplicationServices.HIShapeOffset as @MainActor @Sendable (HIMutableShape, CGFloat, CGFloat) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeSetEmpty(HIMutableShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeSetEmpty as @MainActor @Sendable (HIMutableShape) -> Darwin.OSStatus", ApplicationServices.HIShapeSetEmpty as @MainActor @Sendable (HIMutableShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeSetWithShape(HIMutableShape,HIShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeSetWithShape as @MainActor @Sendable (HIMutableShape, HIShape) -> Darwin.OSStatus", ApplicationServices.HIShapeSetWithShape as @MainActor @Sendable (HIMutableShape, HIShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeUnion(HIShape,HIShape,HIMutableShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeUnion as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus", ApplicationServices.HIShapeUnion as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.HIShapeXor(HIShape,HIShape,HIMutableShape)", "Darwin.OSStatus", "ApplicationServices.HIShapeXor as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus", ApplicationServices.HIShapeXor as @MainActor @Sendable (HIShape, HIShape, HIMutableShape) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.PasteboardClear(Pasteboard)", "Darwin.OSStatus", "ApplicationServices.PasteboardClear as @MainActor @Sendable (Pasteboard) -> Darwin.OSStatus", ApplicationServices.PasteboardClear as @MainActor @Sendable (Pasteboard) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.PasteboardResolvePromises(Pasteboard)", "Darwin.OSStatus", "ApplicationServices.PasteboardResolvePromises as @MainActor @Sendable (Pasteboard) -> Darwin.OSStatus", ApplicationServices.PasteboardResolvePromises as @MainActor @Sendable (Pasteboard) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("ApplicationServices.SpeechErrorInfo.init(count:Int16,oldest:Darwin.OSErr,oldPos:Int,newest:Darwin.OSErr,newPos:Int)", "SpeechErrorInfo", "{ SpeechErrorInfo(count: $0, oldest: $1, oldPos: $2, newest: $3, newPos: $4) } as @Sendable (Int16, Darwin.OSErr, Int, Darwin.OSErr, Int) -> SpeechErrorInfo", { SpeechErrorInfo(count: $0, oldest: $1, oldPos: $2, newest: $3, newPos: $4) } as @Sendable (Int16, Darwin.OSErr, Int, Darwin.OSErr, Int) -> SpeechErrorInfo, зависимости: ["Darwin"])
        добавить("ApplicationServices.SpeechErrorInfo.newest(SpeechErrorInfo)", "Darwin.OSErr", "{ $0.newest } as @Sendable (SpeechErrorInfo) -> Darwin.OSErr", { $0.newest } as @Sendable (SpeechErrorInfo) -> Darwin.OSErr, зависимости: ["Darwin"])
        добавить("ApplicationServices.SpeechErrorInfo.oldest(SpeechErrorInfo)", "Darwin.OSErr", "{ $0.oldest } as @Sendable (SpeechErrorInfo) -> Darwin.OSErr", { $0.oldest } as @Sendable (SpeechErrorInfo) -> Darwin.OSErr, зависимости: ["Darwin"])
    }
}
#endif
