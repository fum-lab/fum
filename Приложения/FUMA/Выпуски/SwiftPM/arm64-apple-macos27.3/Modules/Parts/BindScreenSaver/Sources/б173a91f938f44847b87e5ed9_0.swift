// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import ScreenSaver

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б173a91f938f44847b87e5ed9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenSaver.ScreenSaverView.configureSheet(ScreenSaverView)", "AppKit.NSWindow?", "{ $0.configureSheet } as @MainActor @Sendable (ScreenSaverView) -> AppKit.NSWindow?", { $0.configureSheet } as @MainActor @Sendable (ScreenSaverView) -> AppKit.NSWindow?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
