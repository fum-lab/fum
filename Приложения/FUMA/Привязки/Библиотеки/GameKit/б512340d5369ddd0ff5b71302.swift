// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameKit

extension КаталогAPI {
    mutating func б512340d5369ddd0ff5b71302() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameKit.GKAccessPoint.isFocused(GKAccessPoint)", "Bool", "{ $0.isFocused } as @Sendable (GKAccessPoint) -> Bool", { $0.isFocused } as @Sendable (GKAccessPoint) -> Bool)
        добавитьИзменение("GameKit.GKAccessPoint.isFocused(GKAccessPoint,Bool) set", "Void", "{ $0.isFocused = $1 } as @Sendable (inout GKAccessPoint, Bool) -> Void", { $0.isFocused = $1 } as @Sendable (inout GKAccessPoint, Bool) -> Void)
    }
}
