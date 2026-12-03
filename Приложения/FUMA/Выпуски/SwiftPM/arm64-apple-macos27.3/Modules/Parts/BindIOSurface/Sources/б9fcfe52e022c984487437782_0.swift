// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOSurface
import var IOSurface.kIOSurfaceWriteCombineCache

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9fcfe52e022c984487437782_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceWriteCombineCache() get", "Int", "{ kIOSurfaceWriteCombineCache } as @Sendable () -> Int", { kIOSurfaceWriteCombineCache } as @Sendable () -> Int, зависимости: ["var IOSurface.kIOSurfaceWriteCombineCache"])
    }
}
#endif
