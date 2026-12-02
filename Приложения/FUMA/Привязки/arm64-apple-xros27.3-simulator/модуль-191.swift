// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import GameController

extension КаталогAPI {
    mutating func модуль191() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)", "GCKeyCode", "{ GCKeyCode(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> GCKeyCode", { GCKeyCode(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> GCKeyCode, зависимости: ["CoreFoundation"])
    }
}
