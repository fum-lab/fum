// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import TipKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б280e2f304145a3967df05bba_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TipKit.TipViewStyleConfiguration.image(TipViewStyleConfiguration)", "SwiftUI.Image?", "{ $0.image } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Image?", { $0.image } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Image?, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("TipKit.TipViewStyleConfiguration.message(TipViewStyleConfiguration)", "SwiftUI.Text?", "{ $0.message } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Text?", { $0.message } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Text?, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("TipKit.TipViewStyleConfiguration.title(TipViewStyleConfiguration)", "SwiftUI.Text?", "{ $0.title } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Text?", { $0.title } as @MainActor @Sendable (TipViewStyleConfiguration) -> SwiftUI.Text?, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
