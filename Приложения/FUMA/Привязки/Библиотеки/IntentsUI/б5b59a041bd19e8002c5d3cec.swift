// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Intents
import IntentsUI

extension КаталогAPI {
    mutating func б5b59a041bd19e8002c5d3cec() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INImage.init(nsImage:AppKit.NSImage)", "Intents.INImage", "{ Intents.INImage(nsImage: $0) } as @MainActor @Sendable (AppKit.NSImage) -> Intents.INImage", { Intents.INImage(nsImage: $0) } as @MainActor @Sendable (AppKit.NSImage) -> Intents.INImage, зависимости: ["AppKit", "Intents"], главныйАктор: true)
    }
}
