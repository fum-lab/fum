// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedAppDistribution
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б91bbf713dfa401e50b6d344f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedAppDistribution.ManagedContentOfferState.!=(ManagedContentOfferState,ManagedContentOfferState)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (ManagedContentOfferState, ManagedContentOfferState) -> Bool", { $0 != $1 } as @MainActor @Sendable (ManagedContentOfferState, ManagedContentOfferState) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.==(ManagedContentOfferState,ManagedContentOfferState)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (ManagedContentOfferState, ManagedContentOfferState) -> Bool", { $0 == $1 } as @MainActor @Sendable (ManagedContentOfferState, ManagedContentOfferState) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.custom(title:String)", "ManagedContentOfferState", "{ ManagedContentOfferState.custom(title: $0) } as @MainActor @Sendable (String) -> ManagedContentOfferState", { ManagedContentOfferState.custom(title: $0) } as @MainActor @Sendable (String) -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.hashValue(ManagedContentOfferState)", "Int", "{ $0.hashValue } as @MainActor @Sendable (ManagedContentOfferState) -> Int", { $0.hashValue } as @MainActor @Sendable (ManagedContentOfferState) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.installed()", "ManagedContentOfferState", "{ ManagedContentOfferState.installed } as @MainActor @Sendable () -> ManagedContentOfferState", { ManagedContentOfferState.installed } as @MainActor @Sendable () -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.installing(progress:Double?)", "ManagedContentOfferState", "{ ManagedContentOfferState.installing(progress: $0) } as @MainActor @Sendable (Double?) -> ManagedContentOfferState", { ManagedContentOfferState.installing(progress: $0) } as @MainActor @Sendable (Double?) -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.neverInstalled()", "ManagedContentOfferState", "{ ManagedContentOfferState.neverInstalled } as @MainActor @Sendable () -> ManagedContentOfferState", { ManagedContentOfferState.neverInstalled } as @MainActor @Sendable () -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.noninteractive()", "ManagedContentOfferState", "{ ManagedContentOfferState.noninteractive } as @MainActor @Sendable () -> ManagedContentOfferState", { ManagedContentOfferState.noninteractive } as @MainActor @Sendable () -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentOfferState.notInstalled()", "ManagedContentOfferState", "{ ManagedContentOfferState.notInstalled } as @MainActor @Sendable () -> ManagedContentOfferState", { ManagedContentOfferState.notInstalled } as @MainActor @Sendable () -> ManagedContentOfferState, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentStyle.automatic()", "ManagedContentStyle", "{ ManagedContentStyle.automatic } as @MainActor @Sendable () -> ManagedContentStyle", { ManagedContentStyle.automatic } as @MainActor @Sendable () -> ManagedContentStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentStyle.compact()", "ManagedContentStyle", "{ ManagedContentStyle.compact } as @MainActor @Sendable () -> ManagedContentStyle", { ManagedContentStyle.compact } as @MainActor @Sendable () -> ManagedContentStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("ManagedAppDistribution.ManagedContentStyle.header()", "ManagedContentStyle", "{ ManagedContentStyle.header } as @MainActor @Sendable () -> ManagedContentStyle", { ManagedContentStyle.header } as @MainActor @Sendable () -> ManagedContentStyle, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
