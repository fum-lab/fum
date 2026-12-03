// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd66619a90641a97d01de2118_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.MultiSeatInvitationBehavior.!=(MultiSeatInvitationBehavior,MultiSeatInvitationBehavior)", "Bool", "{ $0 != $1 } as @Sendable (MultiSeatInvitationBehavior, MultiSeatInvitationBehavior) -> Bool", { $0 != $1 } as @Sendable (MultiSeatInvitationBehavior, MultiSeatInvitationBehavior) -> Bool, зависимости: ["SwiftUI"])
        добавить("StoreKit.MultiSeatInvitationBehavior.==(MultiSeatInvitationBehavior,MultiSeatInvitationBehavior)", "Bool", "{ $0 == $1 } as @Sendable (MultiSeatInvitationBehavior, MultiSeatInvitationBehavior) -> Bool", { $0 == $1 } as @Sendable (MultiSeatInvitationBehavior, MultiSeatInvitationBehavior) -> Bool, зависимости: ["SwiftUI"])
        добавить("StoreKit.MultiSeatInvitationBehavior.automatic()", "MultiSeatInvitationBehavior", "{ MultiSeatInvitationBehavior.automatic } as @Sendable () -> MultiSeatInvitationBehavior", { MultiSeatInvitationBehavior.automatic } as @Sendable () -> MultiSeatInvitationBehavior, зависимости: ["SwiftUI"])
        добавить("StoreKit.MultiSeatInvitationBehavior.hashValue(MultiSeatInvitationBehavior)", "Int", "{ $0.hashValue } as @Sendable (MultiSeatInvitationBehavior) -> Int", { $0.hashValue } as @Sendable (MultiSeatInvitationBehavior) -> Int, зависимости: ["SwiftUI"])
        добавить("StoreKit.MultiSeatInvitationBehavior.manual()", "MultiSeatInvitationBehavior", "{ MultiSeatInvitationBehavior.manual } as @Sendable () -> MultiSeatInvitationBehavior", { MultiSeatInvitationBehavior.manual } as @Sendable () -> MultiSeatInvitationBehavior, зависимости: ["SwiftUI"])
        добавить("StoreKit.ProminentPickerSubscriptionStoreControlStyle.init()", "ProminentPickerSubscriptionStoreControlStyle", "{ ProminentPickerSubscriptionStoreControlStyle() } as @MainActor @Sendable () -> ProminentPickerSubscriptionStoreControlStyle", { ProminentPickerSubscriptionStoreControlStyle() } as @MainActor @Sendable () -> ProminentPickerSubscriptionStoreControlStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("StoreKit.ProminentPickerSubscriptionStoreControlStyle.prominentPicker()", "ProminentPickerSubscriptionStoreControlStyle", "{ ProminentPickerSubscriptionStoreControlStyle.prominentPicker } as @MainActor @Sendable () -> ProminentPickerSubscriptionStoreControlStyle", { ProminentPickerSubscriptionStoreControlStyle.prominentPicker } as @MainActor @Sendable () -> ProminentPickerSubscriptionStoreControlStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("StoreKit.SubscriptionStoreControlBackground.automatic()", "SubscriptionStoreControlBackground", "{ SubscriptionStoreControlBackground.automatic } as @MainActor @Sendable () -> SubscriptionStoreControlBackground", { SubscriptionStoreControlBackground.automatic } as @MainActor @Sendable () -> SubscriptionStoreControlBackground, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("StoreKit.SubscriptionStoreControlBackground.gradientMaterial()", "SubscriptionStoreControlBackground", "{ SubscriptionStoreControlBackground.gradientMaterial } as @MainActor @Sendable () -> SubscriptionStoreControlBackground", { SubscriptionStoreControlBackground.gradientMaterial } as @MainActor @Sendable () -> SubscriptionStoreControlBackground, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
