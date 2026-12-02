// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import MediaPlayer

extension КаталогAPI {
    mutating func б46a145e98a69a7c6543b7196() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMediaItemArtwork.image(MPMediaItemArtwork,CGSize)", "AppKit.NSImage?", "{ $0.image(at: $1) } as @MainActor @Sendable (MPMediaItemArtwork, CGSize) -> AppKit.NSImage?", { $0.image(at: $1) } as @MainActor @Sendable (MPMediaItemArtwork, CGSize) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
