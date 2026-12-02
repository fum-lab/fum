// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func модуль62() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.CardSnippetContext.!=(CardSnippetContext,CardSnippetContext)", "Bool", "{ $0 != $1 } as @Sendable (CardSnippetContext, CardSnippetContext) -> Bool", { $0 != $1 } as @Sendable (CardSnippetContext, CardSnippetContext) -> Bool, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetContext.==(CardSnippetContext,CardSnippetContext)", "Bool", "{ $0 == $1 } as @Sendable (CardSnippetContext, CardSnippetContext) -> Bool", { $0 == $1 } as @Sendable (CardSnippetContext, CardSnippetContext) -> Bool, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetContext.family(CardSnippetContext)", "CardSnippetFamily", "{ $0.family } as @Sendable (CardSnippetContext) -> CardSnippetFamily", { $0.family } as @Sendable (CardSnippetContext) -> CardSnippetFamily, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetFamily.!=(CardSnippetFamily,CardSnippetFamily)", "Bool", "{ $0 != $1 } as @Sendable (CardSnippetFamily, CardSnippetFamily) -> Bool", { $0 != $1 } as @Sendable (CardSnippetFamily, CardSnippetFamily) -> Bool, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetFamily.==(CardSnippetFamily,CardSnippetFamily)", "Bool", "{ $0 == $1 } as @Sendable (CardSnippetFamily, CardSnippetFamily) -> Bool", { $0 == $1 } as @Sendable (CardSnippetFamily, CardSnippetFamily) -> Bool, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetFamily.compact()", "CardSnippetFamily", "{ CardSnippetFamily.compact } as @Sendable () -> CardSnippetFamily", { CardSnippetFamily.compact } as @Sendable () -> CardSnippetFamily, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetFamily.hashValue(CardSnippetFamily)", "Int", "{ $0.hashValue } as @Sendable (CardSnippetFamily) -> Int", { $0.hashValue } as @Sendable (CardSnippetFamily) -> Int, зависимости: ["SwiftUI"])
        добавить("AppIntents.CardSnippetFamily.standard()", "CardSnippetFamily", "{ CardSnippetFamily.standard } as @Sendable () -> CardSnippetFamily", { CardSnippetFamily.standard } as @Sendable () -> CardSnippetFamily, зависимости: ["SwiftUI"])
        добавить("AppIntents.ContainerBackgroundPlacement.cardSnippet()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.cardSnippet } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.cardSnippet } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
        добавить("AppIntents.EnvironmentValues.snippetContentMargins(SwiftUI.EnvironmentValues)", "SwiftUI.EdgeInsets", "{ $0.snippetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets", { $0.snippetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.automatic()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.automatic } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.automatic } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.automaticOutline()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.automaticOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.automaticOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.dark()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.dark } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.dark } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.darkOutline()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.darkOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.darkOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.light()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.light } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.light } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.ShortcutsLinkStyle.lightOutline()", "ShortcutsLinkStyle", "{ ShortcutsLinkStyle.lightOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle", { ShortcutsLinkStyle.lightOutline } as @MainActor @Sendable () -> ShortcutsLinkStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.SiriTipViewStyle.automatic()", "SiriTipViewStyle", "{ SiriTipViewStyle.automatic } as @MainActor @Sendable () -> SiriTipViewStyle", { SiriTipViewStyle.automatic } as @MainActor @Sendable () -> SiriTipViewStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.SiriTipViewStyle.dark()", "SiriTipViewStyle", "{ SiriTipViewStyle.dark } as @MainActor @Sendable () -> SiriTipViewStyle", { SiriTipViewStyle.dark } as @MainActor @Sendable () -> SiriTipViewStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AppIntents.SiriTipViewStyle.light()", "SiriTipViewStyle", "{ SiriTipViewStyle.light } as @MainActor @Sendable () -> SiriTipViewStyle", { SiriTipViewStyle.light } as @MainActor @Sendable () -> SiriTipViewStyle, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
