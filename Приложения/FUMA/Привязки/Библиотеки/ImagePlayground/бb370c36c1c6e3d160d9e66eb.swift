// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import ImagePlayground

extension КаталогAPI {
    mutating func бb370c36c1c6e3d160d9e66eb() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundViewController.sourceImage(ImagePlaygroundViewController)", "AppKit.NSImage?", "{ $0.sourceImage } as @MainActor @Sendable (ImagePlaygroundViewController) -> AppKit.NSImage?", { $0.sourceImage } as @MainActor @Sendable (ImagePlaygroundViewController) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("ImagePlayground.ImagePlaygroundViewController.sourceImage(ImagePlaygroundViewController,AppKit.NSImage?) set", "Void", "{ $0.sourceImage = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, AppKit.NSImage?) -> Void", { $0.sourceImage = $1 } as @MainActor @Sendable (inout ImagePlaygroundViewController, AppKit.NSImage?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
