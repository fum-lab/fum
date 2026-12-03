// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Charts
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdb0ac5bce1ec864085f51a9b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Charts.Circle.sizeThatFits(SwiftUI.Circle,SwiftUI.ProposedViewSize)", "CGSize", "{ $0.sizeThatFits($1) } as @Sendable (SwiftUI.Circle, SwiftUI.ProposedViewSize) -> CGSize", { $0.sizeThatFits($1) } as @Sendable (SwiftUI.Circle, SwiftUI.ProposedViewSize) -> CGSize, зависимости: ["SwiftUI"])
    }
}
#endif
