// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import JavaRuntimeSupport

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б43b9d33ecdb0e70d16bcc62f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("JavaRuntimeSupport.NSCursor.javaBusyButClickable()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaBusyButClickable() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaBusyButClickable() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaMove()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaMove() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaMove() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaResizeNE()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaResizeNE() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaResizeNE() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaResizeNW()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaResizeNW() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaResizeNW() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaResizeSE()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaResizeSE() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaResizeSE() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaResizeSW()", "AppKit.NSCursor?", "{ AppKit.NSCursor.javaResizeSW() } as @MainActor @Sendable () -> AppKit.NSCursor?", { AppKit.NSCursor.javaResizeSW() } as @MainActor @Sendable () -> AppKit.NSCursor?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSCursor.javaSetAllowsCursorSet(inBackground:Bool)", "Void", "{ AppKit.NSCursor.javaSetAllowsCursorSet(inBackground: $0) } as @Sendable (Bool) -> Void", { AppKit.NSCursor.javaSetAllowsCursorSet(inBackground: $0) } as @Sendable (Bool) -> Void, зависимости: ["AppKit"])
        добавить("JavaRuntimeSupport.NSEvent.deadKeyCharacter(AppKit.NSEvent)", "Foundation.unichar", "{ $0.deadKeyCharacter() } as @MainActor @Sendable (AppKit.NSEvent) -> Foundation.unichar", { $0.deadKeyCharacter() } as @MainActor @Sendable (AppKit.NSEvent) -> Foundation.unichar, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSEvent.willBeHandledByComplexInputMethod(AppKit.NSEvent)", "Bool", "{ $0.willBeHandledByComplexInputMethod() } as @MainActor @Sendable (AppKit.NSEvent) -> Bool", { $0.willBeHandledByComplexInputMethod() } as @MainActor @Sendable (AppKit.NSEvent) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
        добавить("JavaRuntimeSupport.NSMenu.isJavaMenu(AppKit.NSMenu)", "Bool", "{ $0.isJavaMenu() } as @MainActor @Sendable (AppKit.NSMenu) -> Bool", { $0.isJavaMenu() } as @MainActor @Sendable (AppKit.NSMenu) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
