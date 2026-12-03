// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import MediaPlayer

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б46a145e98a69a7c6543b7196_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMediaItemArtwork.image(MPMediaItemArtwork,CGSize)", "AppKit.NSImage?", "{ $0.image(at: $1) } as @MainActor @Sendable (MPMediaItemArtwork, CGSize) -> AppKit.NSImage?", { $0.image(at: $1) } as @MainActor @Sendable (MPMediaItemArtwork, CGSize) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
