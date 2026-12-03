// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9a96050d6a9a2e03c589d536_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.CompactProductViewStyle.compact()", "CompactProductViewStyle", "{ CompactProductViewStyle.compact } as @MainActor @Sendable () -> CompactProductViewStyle", { CompactProductViewStyle.compact } as @MainActor @Sendable () -> CompactProductViewStyle, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("StoreKit.CompactProductViewStyle.init()", "CompactProductViewStyle", "{ CompactProductViewStyle() } as @Sendable () -> CompactProductViewStyle", { CompactProductViewStyle() } as @Sendable () -> CompactProductViewStyle, зависимости: ["SwiftUI"])
        добавить("StoreKit.ContainerBackgroundPlacement.subscriptionStore()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.subscriptionStore } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.subscriptionStore } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
        добавить("StoreKit.ContainerBackgroundPlacement.subscriptionStoreFullHeight()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.subscriptionStoreFullHeight } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.subscriptionStoreFullHeight } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
        добавить("StoreKit.ContainerBackgroundPlacement.subscriptionStoreHeader()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.subscriptionStoreHeader } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.subscriptionStoreHeader } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
    }
}
#endif
