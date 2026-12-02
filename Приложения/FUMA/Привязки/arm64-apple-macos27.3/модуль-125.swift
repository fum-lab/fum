// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Collaboration
import Foundation

extension КаталогAPI {
    mutating func модуль125() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Collaboration.CBIdentity.image(CBIdentity)", "AppKit.NSImage?", "{ $0.image } as @MainActor @Sendable (CBIdentity) -> AppKit.NSImage?", { $0.image } as @MainActor @Sendable (CBIdentity) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
