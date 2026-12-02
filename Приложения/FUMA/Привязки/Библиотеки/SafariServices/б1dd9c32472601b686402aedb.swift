// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SafariServices

extension КаталогAPI {
    mutating func б1dd9c32472601b686402aedb() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SafariServices.SFSafariApplication.hostApplication() async", "AppKit.NSRunningApplication", "{ await SFSafariApplication.hostApplication() } as @Sendable () async -> AppKit.NSRunningApplication", { await SFSafariApplication.hostApplication() } as @Sendable () async -> AppKit.NSRunningApplication, зависимости: ["AppKit"])
        добавитьОжидание("SafariServices.SFSafariPage.screenshotOfVisibleArea(SFSafariPage) async", "AppKit.NSImage?", "{ await $0.screenshotOfVisibleArea() } as @MainActor @Sendable (SFSafariPage) async -> AppKit.NSImage?", { await $0.screenshotOfVisibleArea() } as @MainActor @Sendable (SFSafariPage) async -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SafariServices.SFSafariToolbarItem.setImage(SFSafariToolbarItem,AppKit.NSImage?)", "Void", "{ $0.setImage($1) } as @MainActor @Sendable (SFSafariToolbarItem, AppKit.NSImage?) -> Void", { $0.setImage($1) } as @MainActor @Sendable (SFSafariToolbarItem, AppKit.NSImage?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
