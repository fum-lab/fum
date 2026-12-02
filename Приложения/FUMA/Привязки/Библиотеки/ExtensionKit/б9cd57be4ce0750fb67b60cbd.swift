// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import ExtensionKit
import Foundation

extension КаталогAPI {
    mutating func б9cd57be4ce0750fb67b60cbd() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionKit.EXHostViewController.placeholderView(EXHostViewController)", "AppKit.NSView", "{ $0.placeholderView } as @MainActor @Sendable (EXHostViewController) -> AppKit.NSView", { $0.placeholderView } as @MainActor @Sendable (EXHostViewController) -> AppKit.NSView, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("ExtensionKit.EXHostViewController.placeholderView(EXHostViewController,AppKit.NSView) set", "Void", "{ $0.placeholderView = $1 } as @MainActor @Sendable (inout EXHostViewController, AppKit.NSView) -> Void", { $0.placeholderView = $1 } as @MainActor @Sendable (inout EXHostViewController, AppKit.NSView) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
