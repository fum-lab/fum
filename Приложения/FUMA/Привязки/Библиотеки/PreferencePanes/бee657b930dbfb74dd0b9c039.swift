// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import PreferencePanes

extension КаталогAPI {
    mutating func бee657b930dbfb74dd0b9c039() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PreferencePanes.NSPreferencePane.firstKeyView(NSPreferencePane)", "AppKit.NSView?", "{ $0.firstKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?", { $0.firstKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("PreferencePanes.NSPreferencePane.firstKeyView(NSPreferencePane,AppKit.NSView?) set", "Void", "{ $0.firstKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void", { $0.firstKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.initialKeyView(NSPreferencePane)", "AppKit.NSView?", "{ $0.initialKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?", { $0.initialKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("PreferencePanes.NSPreferencePane.initialKeyView(NSPreferencePane,AppKit.NSView?) set", "Void", "{ $0.initialKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void", { $0.initialKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.lastKeyView(NSPreferencePane)", "AppKit.NSView?", "{ $0.lastKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?", { $0.lastKeyView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("PreferencePanes.NSPreferencePane.lastKeyView(NSPreferencePane,AppKit.NSView?) set", "Void", "{ $0.lastKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void", { $0.lastKeyView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.loadMainView(NSPreferencePane)", "AppKit.NSView", "{ $0.loadMainView() } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView", { $0.loadMainView() } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.mainView(NSPreferencePane)", "AppKit.NSView", "{ $0.mainView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView", { $0.mainView } as @MainActor @Sendable (NSPreferencePane) -> AppKit.NSView, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("PreferencePanes.NSPreferencePane.mainView(NSPreferencePane,AppKit.NSView) set", "Void", "{ $0.mainView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView) -> Void", { $0.mainView = $1 } as @MainActor @Sendable (inout NSPreferencePane, AppKit.NSView) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
