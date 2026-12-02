// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import TVMLKit

extension КаталогAPI {
    mutating func бcd01fcb9272f367fc11be076() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TVMLKit.TVBrowserViewController.cornerRadius(TVBrowserViewController)", "CGFloat", "{ $0.cornerRadius } as @MainActor @Sendable (TVBrowserViewController) -> CGFloat", { $0.cornerRadius } as @MainActor @Sendable (TVBrowserViewController) -> CGFloat, главныйАктор: true)
        добавитьИзменение("TVMLKit.TVBrowserViewController.cornerRadius(TVBrowserViewController,CGFloat) set", "Void", "{ $0.cornerRadius = $1 } as @MainActor @Sendable (inout TVBrowserViewController, CGFloat) -> Void", { $0.cornerRadius = $1 } as @MainActor @Sendable (inout TVBrowserViewController, CGFloat) -> Void, главныйАктор: true)
        добавить("TVMLKit.TVBrowserViewController.interitemSpacing(TVBrowserViewController)", "CGFloat", "{ $0.interitemSpacing } as @MainActor @Sendable (TVBrowserViewController) -> CGFloat", { $0.interitemSpacing } as @MainActor @Sendable (TVBrowserViewController) -> CGFloat, главныйАктор: true)
        добавитьИзменение("TVMLKit.TVBrowserViewController.interitemSpacing(TVBrowserViewController,CGFloat) set", "Void", "{ $0.interitemSpacing = $1 } as @MainActor @Sendable (inout TVBrowserViewController, CGFloat) -> Void", { $0.interitemSpacing = $1 } as @MainActor @Sendable (inout TVBrowserViewController, CGFloat) -> Void, главныйАктор: true)
    }
}
