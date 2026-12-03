// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import QuickLookThumbnailing

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0e74dc15b0eae0e9378ed610_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLookThumbnailing.QLThumbnailRepresentation.nsImage(QLThumbnailRepresentation)", "AppKit.NSImage", "{ $0.nsImage } as @MainActor @Sendable (QLThumbnailRepresentation) -> AppKit.NSImage", { $0.nsImage } as @MainActor @Sendable (QLThumbnailRepresentation) -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
