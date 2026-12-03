// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SecurityInterface

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcd9842114f180cda9ae49c43_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityInterface.SFAuthorizationPluginView.firstKeyView(SFAuthorizationPluginView)", "AppKit.NSView?", "{ $0.firstKeyView() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSView?", { $0.firstKeyView() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SecurityInterface.SFAuthorizationPluginView.firstResponder(SFAuthorizationPluginView)", "AppKit.NSResponder?", "{ $0.firstResponder() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSResponder?", { $0.firstResponder() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSResponder?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SecurityInterface.SFAuthorizationPluginView.lastKeyView(SFAuthorizationPluginView)", "AppKit.NSView?", "{ $0.lastKeyView() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSView?", { $0.lastKeyView() } as @MainActor @Sendable (SFAuthorizationPluginView) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SecurityInterface.SFAuthorizationPluginView.view(SFAuthorizationPluginView,SFViewType)", "AppKit.NSView?", "{ $0.view(for: $1) } as @MainActor @Sendable (SFAuthorizationPluginView, SFViewType) -> AppKit.NSView?", { $0.view(for: $1) } as @MainActor @Sendable (SFAuthorizationPluginView, SFViewType) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
