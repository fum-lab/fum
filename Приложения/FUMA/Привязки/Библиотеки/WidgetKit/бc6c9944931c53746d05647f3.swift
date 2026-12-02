// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import WidgetKit

extension КаталогAPI {
    mutating func бc6c9944931c53746d05647f3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.WidgetTexture.!=(WidgetTexture,WidgetTexture)", "Bool", "{ $0 != $1 } as @Sendable (WidgetTexture, WidgetTexture) -> Bool", { $0 != $1 } as @Sendable (WidgetTexture, WidgetTexture) -> Bool)
        добавить("WidgetKit.WidgetTexture.==(WidgetTexture,WidgetTexture)", "Bool", "{ $0 == $1 } as @Sendable (WidgetTexture, WidgetTexture) -> Bool", { $0 == $1 } as @Sendable (WidgetTexture, WidgetTexture) -> Bool)
        добавить("WidgetKit.WidgetTexture.glass()", "WidgetTexture", "{ WidgetTexture.glass } as @Sendable () -> WidgetTexture", { WidgetTexture.glass } as @Sendable () -> WidgetTexture)
        добавить("WidgetKit.WidgetTexture.hashValue(WidgetTexture)", "Int", "{ $0.hashValue } as @Sendable (WidgetTexture) -> Int", { $0.hashValue } as @Sendable (WidgetTexture) -> Int)
        добавить("WidgetKit.WidgetTexture.paper()", "WidgetTexture", "{ WidgetTexture.paper } as @Sendable () -> WidgetTexture", { WidgetTexture.paper } as @Sendable () -> WidgetTexture)
    }
}
