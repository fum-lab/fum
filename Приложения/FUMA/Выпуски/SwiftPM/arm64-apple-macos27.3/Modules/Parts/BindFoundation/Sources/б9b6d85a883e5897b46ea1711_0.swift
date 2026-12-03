// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9b6d85a883e5897b46ea1711_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.RunLoop.getCFRunLoop(RunLoop)", "CoreFoundation.CFRunLoop", "{ $0.getCFRunLoop() } as @MainActor @Sendable (RunLoop) -> CoreFoundation.CFRunLoop", { $0.getCFRunLoop() } as @MainActor @Sendable (RunLoop) -> CoreFoundation.CFRunLoop, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Foundation.kCFStringEncodingASCII() get", "CoreFoundation.CFStringEncoding", "{ Foundation.kCFStringEncodingASCII } as @Sendable () -> CoreFoundation.CFStringEncoding", { Foundation.kCFStringEncodingASCII } as @Sendable () -> CoreFoundation.CFStringEncoding, зависимости: ["CoreFoundation"])
    }
}
#endif
