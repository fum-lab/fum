// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SafariServices

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1dd9c32472601b686402aedb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SafariServices.SFSafariApplication.hostApplication() async", "AppKit.NSRunningApplication", "{ await SFSafariApplication.hostApplication() } as @Sendable () async -> AppKit.NSRunningApplication", { await SFSafariApplication.hostApplication() } as @Sendable () async -> AppKit.NSRunningApplication, зависимости: ["AppKit"])
        добавитьОжидание("SafariServices.SFSafariPage.screenshotOfVisibleArea(SFSafariPage) async", "AppKit.NSImage?", "{ await $0.screenshotOfVisibleArea() } as @MainActor @Sendable (SFSafariPage) async -> AppKit.NSImage?", { await $0.screenshotOfVisibleArea() } as @MainActor @Sendable (SFSafariPage) async -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SafariServices.SFSafariToolbarItem.setImage(SFSafariToolbarItem,AppKit.NSImage?)", "Void", "{ $0.setImage($1) } as @MainActor @Sendable (SFSafariToolbarItem, AppKit.NSImage?) -> Void", { $0.setImage($1) } as @MainActor @Sendable (SFSafariToolbarItem, AppKit.NSImage?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
