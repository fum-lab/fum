// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Collaboration
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3d2f9cb161e133340dac6b9b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Collaboration.CBIdentity.image(CBIdentity)", "AppKit.NSImage?", "{ $0.image } as @MainActor @Sendable (CBIdentity) -> AppKit.NSImage?", { $0.image } as @MainActor @Sendable (CBIdentity) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
