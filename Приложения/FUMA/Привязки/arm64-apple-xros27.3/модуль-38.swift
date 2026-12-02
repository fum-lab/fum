// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль38() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.ShortcutsUIButton.sizeThatFits(ShortcutsUIButton,CGSize)", "CGSize", "{ $0.sizeThatFits($1) } as @MainActor @Sendable (ShortcutsUIButton, CGSize) -> CGSize", { $0.sizeThatFits($1) } as @MainActor @Sendable (ShortcutsUIButton, CGSize) -> CGSize, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.SiriTipUIView.allowsDismissal(SiriTipUIView)", "Bool", "{ $0.allowsDismissal } as @MainActor @Sendable (SiriTipUIView) -> Bool", { $0.allowsDismissal } as @MainActor @Sendable (SiriTipUIView) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавитьИзменение("AppIntents.SiriTipUIView.allowsDismissal(SiriTipUIView,Bool) set", "Void", "{ $0.allowsDismissal = $1 } as @MainActor @Sendable (inout SiriTipUIView, Bool) -> Void", { $0.allowsDismissal = $1 } as @MainActor @Sendable (inout SiriTipUIView, Bool) -> Void, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.SiriTipUIView.didMoveToWindow(SiriTipUIView)", "Void", "{ $0.didMoveToWindow() } as @MainActor @Sendable (SiriTipUIView) -> Void", { $0.didMoveToWindow() } as @MainActor @Sendable (SiriTipUIView) -> Void, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.SiriTipUIView.intrinsicContentSize(SiriTipUIView)", "CGSize", "{ $0.intrinsicContentSize } as @MainActor @Sendable (SiriTipUIView) -> CGSize", { $0.intrinsicContentSize } as @MainActor @Sendable (SiriTipUIView) -> CGSize, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.SiriTipUIView.isPresented(SiriTipUIView)", "Bool", "{ $0.isPresented } as @MainActor @Sendable (SiriTipUIView) -> Bool", { $0.isPresented } as @MainActor @Sendable (SiriTipUIView) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавитьИзменение("AppIntents.SiriTipUIView.isPresented(SiriTipUIView,Bool) set", "Void", "{ $0.isPresented = $1 } as @MainActor @Sendable (inout SiriTipUIView, Bool) -> Void", { $0.isPresented = $1 } as @MainActor @Sendable (inout SiriTipUIView, Bool) -> Void, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.SiriTipUIView.sizeThatFits(SiriTipUIView,CGSize)", "CGSize", "{ $0.sizeThatFits($1) } as @MainActor @Sendable (SiriTipUIView, CGSize) -> CGSize", { $0.sizeThatFits($1) } as @MainActor @Sendable (SiriTipUIView, CGSize) -> CGSize, зависимости: ["UIKit"], главныйАктор: true)
        добавить("AppIntents.UIView.isFocused(UIKit.UIView)", "Bool", "{ $0.isFocused } as @MainActor @Sendable (UIKit.UIView) -> Bool", { $0.isFocused } as @MainActor @Sendable (UIKit.UIView) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
    }
}
