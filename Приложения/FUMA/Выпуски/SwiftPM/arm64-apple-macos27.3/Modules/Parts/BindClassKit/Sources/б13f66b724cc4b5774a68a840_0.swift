// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ClassKit
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б13f66b724cc4b5774a68a840_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ClassKit.CLSContext.thumbnail(CLSContext)", "CoreGraphics.CGImage?", "{ $0.thumbnail } as @MainActor @Sendable (CLSContext) -> CoreGraphics.CGImage?", { $0.thumbnail } as @MainActor @Sendable (CLSContext) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ClassKit.CLSContext.thumbnail(CLSContext,CoreGraphics.CGImage?) set", "Void", "{ $0.thumbnail = $1 } as @MainActor @Sendable (inout CLSContext, CoreGraphics.CGImage?) -> Void", { $0.thumbnail = $1 } as @MainActor @Sendable (inout CLSContext, CoreGraphics.CGImage?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
