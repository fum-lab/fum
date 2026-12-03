// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedAppDistribution
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б843d659d07df6999cbaa415e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedAppDistribution.ManagedContentStyle.vertical()", "ManagedContentStyle", "{ ManagedContentStyle.vertical } as @MainActor @Sendable () -> ManagedContentStyle", { ManagedContentStyle.vertical } as @MainActor @Sendable () -> ManagedContentStyle, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
