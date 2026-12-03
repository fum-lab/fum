// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Intents
import IntentsUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5b59a041bd19e8002c5d3cec_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INImage.init(nsImage:AppKit.NSImage)", "Intents.INImage", "{ Intents.INImage(nsImage: $0) } as @MainActor @Sendable (AppKit.NSImage) -> Intents.INImage", { Intents.INImage(nsImage: $0) } as @MainActor @Sendable (AppKit.NSImage) -> Intents.INImage, зависимости: ["AppKit", "Intents"], главныйАктор: true)
    }
}
#endif
