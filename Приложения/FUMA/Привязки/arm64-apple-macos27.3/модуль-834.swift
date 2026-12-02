// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import iTunesLibrary

extension КаталогAPI {
    mutating func модуль834() {
        часть0()
    }

    private mutating func часть0() {
        добавить("iTunesLibrary.ITLibArtwork.image(ITLibArtwork)", "AppKit.NSImage?", "{ $0.image } as @MainActor @Sendable (ITLibArtwork) -> AppKit.NSImage?", { $0.image } as @MainActor @Sendable (ITLibArtwork) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
