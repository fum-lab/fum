// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameController
import TouchController

extension КаталогAPI {
    mutating func бac13372ab38310fca48bb727() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TouchController.TCTouchController.controller(TCTouchController)", "GameController.GCController", "{ $0.controller } as @MainActor @Sendable (TCTouchController) -> GameController.GCController", { $0.controller } as @MainActor @Sendable (TCTouchController) -> GameController.GCController, зависимости: ["GameController"], главныйАктор: true)
    }
}
