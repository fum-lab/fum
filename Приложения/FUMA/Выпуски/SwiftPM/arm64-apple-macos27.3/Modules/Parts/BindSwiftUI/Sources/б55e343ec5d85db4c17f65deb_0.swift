// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б55e343ec5d85db4c17f65deb_0() {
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
#endif
