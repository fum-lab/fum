// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreFoundation() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)", "Int32", "{ $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32", { $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32)
        добавить("CoreFoundation.CGRectEdge.rawValue(CGRectEdge)", "UInt32", "{ $0.rawValue } as @Sendable (CGRectEdge) -> UInt32", { $0.rawValue } as @Sendable (CGRectEdge) -> UInt32)
    }
}
#endif
