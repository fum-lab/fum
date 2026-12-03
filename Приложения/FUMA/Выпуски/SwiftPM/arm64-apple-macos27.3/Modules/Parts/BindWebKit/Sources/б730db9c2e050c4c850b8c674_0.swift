// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б730db9c2e050c4c850b8c674_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebExtension.Action.icon(WKWebExtension.Action,CGSize)", "AppKit.NSImage?", "{ $0.icon(for: $1) } as @MainActor @Sendable (WKWebExtension.Action, CGSize) -> AppKit.NSImage?", { $0.icon(for: $1) } as @MainActor @Sendable (WKWebExtension.Action, CGSize) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtension.Action.menuItems(WKWebExtension.Action)", "[AppKit.NSMenuItem]", "{ $0.menuItems } as @MainActor @Sendable (WKWebExtension.Action) -> [AppKit.NSMenuItem]", { $0.menuItems } as @MainActor @Sendable (WKWebExtension.Action) -> [AppKit.NSMenuItem], зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtension.Action.popupPopover(WKWebExtension.Action)", "AppKit.NSPopover?", "{ $0.popupPopover } as @MainActor @Sendable (WKWebExtension.Action) -> AppKit.NSPopover?", { $0.popupPopover } as @MainActor @Sendable (WKWebExtension.Action) -> AppKit.NSPopover?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtension.Command.menuItem(WKWebExtension.Command)", "AppKit.NSMenuItem", "{ $0.menuItem } as @MainActor @Sendable (WKWebExtension.Command) -> AppKit.NSMenuItem", { $0.menuItem } as @MainActor @Sendable (WKWebExtension.Command) -> AppKit.NSMenuItem, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtension.actionIcon(WKWebExtension,CGSize)", "AppKit.NSImage?", "{ $0.actionIcon(for: $1) } as @MainActor @Sendable (WKWebExtension, CGSize) -> AppKit.NSImage?", { $0.actionIcon(for: $1) } as @MainActor @Sendable (WKWebExtension, CGSize) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtension.icon(WKWebExtension,CGSize)", "AppKit.NSImage?", "{ $0.icon(for: $1) } as @MainActor @Sendable (WKWebExtension, CGSize) -> AppKit.NSImage?", { $0.icon(for: $1) } as @MainActor @Sendable (WKWebExtension, CGSize) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtensionContext.command(WKWebExtensionContext,AppKit.NSEvent)", "WKWebExtension.Command?", "{ $0.command(for: $1) } as @MainActor @Sendable (WKWebExtensionContext, AppKit.NSEvent) -> WKWebExtension.Command?", { $0.command(for: $1) } as @MainActor @Sendable (WKWebExtensionContext, AppKit.NSEvent) -> WKWebExtension.Command?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebExtensionContext.performCommand(WKWebExtensionContext,AppKit.NSEvent)", "Bool", "{ $0.performCommand(for: $1) } as @MainActor @Sendable (WKWebExtensionContext, AppKit.NSEvent) -> Bool", { $0.performCommand(for: $1) } as @MainActor @Sendable (WKWebExtensionContext, AppKit.NSEvent) -> Bool, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebView.printOperation(WKWebView,AppKit.NSPrintInfo)", "AppKit.NSPrintOperation", "{ $0.printOperation(with: $1) } as @MainActor @Sendable (WKWebView, AppKit.NSPrintInfo) -> AppKit.NSPrintOperation", { $0.printOperation(with: $1) } as @MainActor @Sendable (WKWebView, AppKit.NSPrintInfo) -> AppKit.NSPrintOperation, зависимости: ["AppKit"], главныйАктор: true)
        добавить("WebKit.WKWebView.refreshController(WKWebView)", "AppKit.NSRefreshController?", "{ $0.refreshController } as @MainActor @Sendable (WKWebView) -> AppKit.NSRefreshController?", { $0.refreshController } as @MainActor @Sendable (WKWebView) -> AppKit.NSRefreshController?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("WebKit.WKWebView.refreshController(WKWebView,AppKit.NSRefreshController?) set", "Void", "{ $0.refreshController = $1 } as @MainActor @Sendable (inout WKWebView, AppKit.NSRefreshController?) -> Void", { $0.refreshController = $1 } as @MainActor @Sendable (inout WKWebView, AppKit.NSRefreshController?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("WebKit.WKWebView.takeSnapshot(WKWebView,WKSnapshotConfiguration?) async throws", "AppKit.NSImage", "{ try await $0.takeSnapshot(configuration: $1) } as @Sendable (WKWebView, WKSnapshotConfiguration?) async throws -> AppKit.NSImage", { try await $0.takeSnapshot(configuration: $1) } as @Sendable (WKWebView, WKSnapshotConfiguration?) async throws -> AppKit.NSImage, зависимости: ["AppKit"])
        добавить("WebKit.WKWebView.themeColor(WKWebView)", "AppKit.NSColor?", "{ $0.themeColor } as @MainActor @Sendable (WKWebView) -> AppKit.NSColor?", { $0.themeColor } as @MainActor @Sendable (WKWebView) -> AppKit.NSColor?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
