// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc942ac07f98aebcb7f79e883_0() {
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
    }
}
#endif
