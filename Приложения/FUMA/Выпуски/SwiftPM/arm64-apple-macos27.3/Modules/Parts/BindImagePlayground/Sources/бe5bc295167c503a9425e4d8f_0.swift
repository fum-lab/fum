// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImagePlayground
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe5bc295167c503a9425e4d8f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.EnvironmentValues.supportsImagePlayground(SwiftUI.EnvironmentValues)", "Bool", "{ $0.supportsImagePlayground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.supportsImagePlayground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
