// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import iTunesLibrary

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd2231f868e40bdcd04ed8ef8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("iTunesLibrary.ITLibArtwork.image(ITLibArtwork)", "AppKit.NSImage?", "{ $0.image } as @MainActor @Sendable (ITLibArtwork) -> AppKit.NSImage?", { $0.image } as @MainActor @Sendable (ITLibArtwork) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
