// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameController
import SwiftUI

extension КаталогAPI {
    mutating func модуль258() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GameControllerEventHandlingOptions.init()", "GameControllerEventHandlingOptions", "{ GameControllerEventHandlingOptions() } as @MainActor @Sendable () -> GameControllerEventHandlingOptions", { GameControllerEventHandlingOptions() } as @MainActor @Sendable () -> GameControllerEventHandlingOptions, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("GameController.GameControllerEventHandlingOptions.receivesEventsInView(Bool)", "GameControllerEventHandlingOptions", "{ GameControllerEventHandlingOptions.receivesEventsInView($0) } as @MainActor @Sendable (Bool) -> GameControllerEventHandlingOptions", { GameControllerEventHandlingOptions.receivesEventsInView($0) } as @MainActor @Sendable (Bool) -> GameControllerEventHandlingOptions, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
