// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import TipKit

extension КаталогAPI {
    mutating func б0607f6f9dc0cf03cfa4ebb56() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TipKit.TipNSPopover.backgroundColor(TipNSPopover)", "AppKit.NSColor?", "{ $0.backgroundColor } as @MainActor @Sendable (TipNSPopover) -> AppKit.NSColor?", { $0.backgroundColor } as @MainActor @Sendable (TipNSPopover) -> AppKit.NSColor?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("TipKit.TipNSPopover.backgroundColor(TipNSPopover,AppKit.NSColor?) set", "Void", "{ $0.backgroundColor = $1 } as @MainActor @Sendable (inout TipNSPopover, AppKit.NSColor?) -> Void", { $0.backgroundColor = $1 } as @MainActor @Sendable (inout TipNSPopover, AppKit.NSColor?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("TipKit.TipNSView.backgroundColor(TipNSView)", "AppKit.NSColor?", "{ $0.backgroundColor } as @MainActor @Sendable (TipNSView) -> AppKit.NSColor?", { $0.backgroundColor } as @MainActor @Sendable (TipNSView) -> AppKit.NSColor?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("TipKit.TipNSView.backgroundColor(TipNSView,AppKit.NSColor?) set", "Void", "{ $0.backgroundColor = $1 } as @MainActor @Sendable (inout TipNSView, AppKit.NSColor?) -> Void", { $0.backgroundColor = $1 } as @MainActor @Sendable (inout TipNSView, AppKit.NSColor?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
