// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import ExtensionKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9cd57be4ce0750fb67b60cbd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionKit.EXHostViewController.placeholderView(EXHostViewController)", "AppKit.NSView", "{ $0.placeholderView } as @MainActor @Sendable (EXHostViewController) -> AppKit.NSView", { $0.placeholderView } as @MainActor @Sendable (EXHostViewController) -> AppKit.NSView, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("ExtensionKit.EXHostViewController.placeholderView(EXHostViewController,AppKit.NSView) set", "Void", "{ $0.placeholderView = $1 } as @MainActor @Sendable (inout EXHostViewController, AppKit.NSView) -> Void", { $0.placeholderView = $1 } as @MainActor @Sendable (inout EXHostViewController, AppKit.NSView) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
