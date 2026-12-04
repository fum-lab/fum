// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ExceptionHandling
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe8c8a258100c3a7e4352d4da_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExceptionHandling.NSExceptionHandler.default()", "NSExceptionHandler?", "{ NSExceptionHandler.`default`() } as @MainActor @Sendable () -> NSExceptionHandler?", { NSExceptionHandler.`default`() } as @MainActor @Sendable () -> NSExceptionHandler?, главныйАктор: true)
        добавить("ExceptionHandling.NSExceptionHandler.exceptionHandlingMask(NSExceptionHandler)", "Int", "{ $0.exceptionHandlingMask() } as @MainActor @Sendable (NSExceptionHandler) -> Int", { $0.exceptionHandlingMask() } as @MainActor @Sendable (NSExceptionHandler) -> Int, главныйАктор: true)
        добавить("ExceptionHandling.NSExceptionHandler.exceptionHangingMask(NSExceptionHandler)", "Int", "{ $0.exceptionHangingMask() } as @MainActor @Sendable (NSExceptionHandler) -> Int", { $0.exceptionHangingMask() } as @MainActor @Sendable (NSExceptionHandler) -> Int, главныйАктор: true)
        добавить("ExceptionHandling.NSExceptionHandler.setExceptionHandlingMask(NSExceptionHandler,Int)", "Void", "{ $0.setExceptionHandlingMask($1) } as @MainActor @Sendable (NSExceptionHandler, Int) -> Void", { $0.setExceptionHandlingMask($1) } as @MainActor @Sendable (NSExceptionHandler, Int) -> Void, главныйАктор: true)
        добавить("ExceptionHandling.NSExceptionHandler.setExceptionHangingMask(NSExceptionHandler,Int)", "Void", "{ $0.setExceptionHangingMask($1) } as @MainActor @Sendable (NSExceptionHandler, Int) -> Void", { $0.setExceptionHangingMask($1) } as @MainActor @Sendable (NSExceptionHandler, Int) -> Void, главныйАктор: true)
        добавить("ExceptionHandling.NSExceptionHandlerResume()", "Void", "ExceptionHandling.NSExceptionHandlerResume as @Sendable () -> Void", ExceptionHandling.NSExceptionHandlerResume as @Sendable () -> Void)
        добавить("ExceptionHandling.NSHandleOtherExceptionMask() get", "Int", "{ ExceptionHandling.NSHandleOtherExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHandleOtherExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHandleTopLevelExceptionMask() get", "Int", "{ ExceptionHandling.NSHandleTopLevelExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHandleTopLevelExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHandleUncaughtExceptionMask() get", "Int", "{ ExceptionHandling.NSHandleUncaughtExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHandleUncaughtExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHandleUncaughtRuntimeErrorMask() get", "Int", "{ ExceptionHandling.NSHandleUncaughtRuntimeErrorMask } as @Sendable () -> Int", { ExceptionHandling.NSHandleUncaughtRuntimeErrorMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHandleUncaughtSystemExceptionMask() get", "Int", "{ ExceptionHandling.NSHandleUncaughtSystemExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHandleUncaughtSystemExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHangOnOtherExceptionMask() get", "Int", "{ ExceptionHandling.NSHangOnOtherExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHangOnOtherExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHangOnTopLevelExceptionMask() get", "Int", "{ ExceptionHandling.NSHangOnTopLevelExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHangOnTopLevelExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHangOnUncaughtExceptionMask() get", "Int", "{ ExceptionHandling.NSHangOnUncaughtExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHangOnUncaughtExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHangOnUncaughtRuntimeErrorMask() get", "Int", "{ ExceptionHandling.NSHangOnUncaughtRuntimeErrorMask } as @Sendable () -> Int", { ExceptionHandling.NSHangOnUncaughtRuntimeErrorMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSHangOnUncaughtSystemExceptionMask() get", "Int", "{ ExceptionHandling.NSHangOnUncaughtSystemExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSHangOnUncaughtSystemExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSLogOtherExceptionMask() get", "Int", "{ ExceptionHandling.NSLogOtherExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSLogOtherExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSLogTopLevelExceptionMask() get", "Int", "{ ExceptionHandling.NSLogTopLevelExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSLogTopLevelExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSLogUncaughtExceptionMask() get", "Int", "{ ExceptionHandling.NSLogUncaughtExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSLogUncaughtExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSLogUncaughtRuntimeErrorMask() get", "Int", "{ ExceptionHandling.NSLogUncaughtRuntimeErrorMask } as @Sendable () -> Int", { ExceptionHandling.NSLogUncaughtRuntimeErrorMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSLogUncaughtSystemExceptionMask() get", "Int", "{ ExceptionHandling.NSLogUncaughtSystemExceptionMask } as @Sendable () -> Int", { ExceptionHandling.NSLogUncaughtSystemExceptionMask } as @Sendable () -> Int)
        добавить("ExceptionHandling.NSStackTraceKey() get", "String", "{ ExceptionHandling.NSStackTraceKey } as @Sendable () -> String", { ExceptionHandling.NSStackTraceKey } as @Sendable () -> String)
        добавить("ExceptionHandling.NSUncaughtRuntimeErrorException() get", "String", "{ ExceptionHandling.NSUncaughtRuntimeErrorException } as @Sendable () -> String", { ExceptionHandling.NSUncaughtRuntimeErrorException } as @Sendable () -> String)
        добавить("ExceptionHandling.NSUncaughtSystemExceptionException() get", "String", "{ ExceptionHandling.NSUncaughtSystemExceptionException } as @Sendable () -> String", { ExceptionHandling.NSUncaughtSystemExceptionException } as @Sendable () -> String)
    }
}
#endif
