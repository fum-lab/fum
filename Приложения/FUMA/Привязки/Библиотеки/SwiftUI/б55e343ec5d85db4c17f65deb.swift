// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func б55e343ec5d85db4c17f65deb() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.MoveCommandDirection.!=(MoveCommandDirection,MoveCommandDirection)", "Bool", "{ $0 != $1 } as @Sendable (MoveCommandDirection, MoveCommandDirection) -> Bool", { $0 != $1 } as @Sendable (MoveCommandDirection, MoveCommandDirection) -> Bool)
        добавить("SwiftUI.MoveCommandDirection.==(MoveCommandDirection,MoveCommandDirection)", "Bool", "{ $0 == $1 } as @Sendable (MoveCommandDirection, MoveCommandDirection) -> Bool", { $0 == $1 } as @Sendable (MoveCommandDirection, MoveCommandDirection) -> Bool)
        добавить("SwiftUI.MoveCommandDirection.down()", "MoveCommandDirection", "{ MoveCommandDirection.down } as @Sendable () -> MoveCommandDirection", { MoveCommandDirection.down } as @Sendable () -> MoveCommandDirection)
        добавить("SwiftUI.MoveCommandDirection.hashValue(MoveCommandDirection)", "Int", "{ $0.hashValue } as @Sendable (MoveCommandDirection) -> Int", { $0.hashValue } as @Sendable (MoveCommandDirection) -> Int)
        добавить("SwiftUI.MoveCommandDirection.left()", "MoveCommandDirection", "{ MoveCommandDirection.left } as @Sendable () -> MoveCommandDirection", { MoveCommandDirection.left } as @Sendable () -> MoveCommandDirection)
        добавить("SwiftUI.MoveCommandDirection.right()", "MoveCommandDirection", "{ MoveCommandDirection.right } as @Sendable () -> MoveCommandDirection", { MoveCommandDirection.right } as @Sendable () -> MoveCommandDirection)
        добавить("SwiftUI.MoveCommandDirection.up()", "MoveCommandDirection", "{ MoveCommandDirection.up } as @Sendable () -> MoveCommandDirection", { MoveCommandDirection.up } as @Sendable () -> MoveCommandDirection)
    }
}
