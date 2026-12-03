// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CompositorServices
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42e5710a5a71dcd807062b59_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CompositorServices.DefaultCompositorLayerConfiguration.default()", "DefaultCompositorLayerConfiguration", "{ DefaultCompositorLayerConfiguration.default } as @Sendable () -> DefaultCompositorLayerConfiguration", { DefaultCompositorLayerConfiguration.default } as @Sendable () -> DefaultCompositorLayerConfiguration, зависимости: ["SwiftUI"])
    }
}
#endif
