// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SharedWithYou

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa76f59c4cb8bb1cd4d2d49f2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SharedWithYou.SWAttributionView.highlightMenu(SWAttributionView)", "AppKit.NSMenu", "{ $0.highlightMenu } as @MainActor @Sendable (SWAttributionView) -> AppKit.NSMenu", { $0.highlightMenu } as @MainActor @Sendable (SWAttributionView) -> AppKit.NSMenu, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SharedWithYou.SWAttributionView.supplementalMenu(SWAttributionView)", "AppKit.NSMenuItem?", "{ $0.supplementalMenu } as @MainActor @Sendable (SWAttributionView) -> AppKit.NSMenuItem?", { $0.supplementalMenu } as @MainActor @Sendable (SWAttributionView) -> AppKit.NSMenuItem?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWAttributionView.supplementalMenu(SWAttributionView,AppKit.NSMenuItem?) set", "Void", "{ $0.supplementalMenu = $1 } as @MainActor @Sendable (inout SWAttributionView, AppKit.NSMenuItem?) -> Void", { $0.supplementalMenu = $1 } as @MainActor @Sendable (inout SWAttributionView, AppKit.NSMenuItem?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationToolbarItem.detailViewListContent(SWCollaborationToolbarItem)", "AppKit.NSView?", "{ $0.detailViewListContent } as @MainActor @Sendable (SWCollaborationToolbarItem) -> AppKit.NSView?", { $0.detailViewListContent } as @MainActor @Sendable (SWCollaborationToolbarItem) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationToolbarItem.detailViewListContent(SWCollaborationToolbarItem,AppKit.NSView?) set", "Void", "{ $0.detailViewListContent = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, AppKit.NSView?) -> Void", { $0.detailViewListContent = $1 } as @MainActor @Sendable (inout SWCollaborationToolbarItem, AppKit.NSView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationView.headerImage(SWCollaborationView)", "AppKit.NSImage", "{ $0.headerImage } as @MainActor @Sendable (SWCollaborationView) -> AppKit.NSImage", { $0.headerImage } as @MainActor @Sendable (SWCollaborationView) -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SharedWithYou.SWCollaborationView.headerImage(SWCollaborationView,AppKit.NSImage) set", "Void", "{ $0.headerImage = $1 } as @MainActor @Sendable (inout SWCollaborationView, AppKit.NSImage) -> Void", { $0.headerImage = $1 } as @MainActor @Sendable (inout SWCollaborationView, AppKit.NSImage) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationView.menuFormRepresentation(SWCollaborationView)", "AppKit.NSMenuItem", "{ $0.menuFormRepresentation } as @MainActor @Sendable (SWCollaborationView) -> AppKit.NSMenuItem", { $0.menuFormRepresentation } as @MainActor @Sendable (SWCollaborationView) -> AppKit.NSMenuItem, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SharedWithYou.SWCollaborationView.setContent(SWCollaborationView,AppKit.NSView)", "Void", "{ $0.setContent($1) } as @MainActor @Sendable (SWCollaborationView, AppKit.NSView) -> Void", { $0.setContent($1) } as @MainActor @Sendable (SWCollaborationView, AppKit.NSView) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
