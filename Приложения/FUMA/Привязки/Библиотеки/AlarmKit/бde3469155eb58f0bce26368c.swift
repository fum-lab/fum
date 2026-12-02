// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AlarmKit
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func бde3469155eb58f0bce26368c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AlarmKit.AlarmButton.init(text:Foundation.LocalizedStringResource,textColor:SwiftUI.Color,systemImageName:String)", "AlarmButton", "{ AlarmButton(text: $0, textColor: $1, systemImageName: $2) } as @Sendable (Foundation.LocalizedStringResource, SwiftUI.Color, String) -> AlarmButton", { AlarmButton(text: $0, textColor: $1, systemImageName: $2) } as @Sendable (Foundation.LocalizedStringResource, SwiftUI.Color, String) -> AlarmButton, зависимости: ["SwiftUI"])
        добавить("AlarmKit.AlarmButton.textColor(AlarmButton)", "SwiftUI.Color", "{ $0.textColor } as @Sendable (AlarmButton) -> SwiftUI.Color", { $0.textColor } as @Sendable (AlarmButton) -> SwiftUI.Color, зависимости: ["SwiftUI"])
    }
}
