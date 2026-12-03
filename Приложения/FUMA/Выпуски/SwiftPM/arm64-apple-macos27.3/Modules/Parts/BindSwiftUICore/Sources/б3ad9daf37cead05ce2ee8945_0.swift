// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3ad9daf37cead05ce2ee8945_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.Chirality.!=(Chirality,Chirality)", "Bool", "{ $0 != $1 } as @Sendable (Chirality, Chirality) -> Bool", { $0 != $1 } as @Sendable (Chirality, Chirality) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.Chirality.==(Chirality,Chirality)", "Bool", "{ $0 == $1 } as @Sendable (Chirality, Chirality) -> Bool", { $0 == $1 } as @Sendable (Chirality, Chirality) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.Chirality.hashValue(Chirality)", "Int", "{ $0.hashValue } as @Sendable (Chirality) -> Int", { $0.hashValue } as @Sendable (Chirality) -> Int, импорт: "SwiftUI")
        добавить("SwiftUICore.Chirality.left()", "Chirality", "{ Chirality.left } as @Sendable () -> Chirality", { Chirality.left } as @Sendable () -> Chirality, импорт: "SwiftUI")
        добавить("SwiftUICore.Chirality.right()", "Chirality", "{ Chirality.right } as @Sendable () -> Chirality", { Chirality.right } as @Sendable () -> Chirality, импорт: "SwiftUI")
        добавить("SwiftUICore.WorldRecenterPhase.!=(WorldRecenterPhase,WorldRecenterPhase)", "Bool", "{ $0 != $1 } as @Sendable (WorldRecenterPhase, WorldRecenterPhase) -> Bool", { $0 != $1 } as @Sendable (WorldRecenterPhase, WorldRecenterPhase) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.WorldRecenterPhase.==(WorldRecenterPhase,WorldRecenterPhase)", "Bool", "{ $0 == $1 } as @Sendable (WorldRecenterPhase, WorldRecenterPhase) -> Bool", { $0 == $1 } as @Sendable (WorldRecenterPhase, WorldRecenterPhase) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.WorldRecenterPhase.began()", "WorldRecenterPhase", "{ WorldRecenterPhase.began } as @Sendable () -> WorldRecenterPhase", { WorldRecenterPhase.began } as @Sendable () -> WorldRecenterPhase, импорт: "SwiftUI")
        добавить("SwiftUICore.WorldRecenterPhase.ended()", "WorldRecenterPhase", "{ WorldRecenterPhase.ended } as @Sendable () -> WorldRecenterPhase", { WorldRecenterPhase.ended } as @Sendable () -> WorldRecenterPhase, импорт: "SwiftUI")
        добавить("SwiftUICore.WorldRecenterPhase.hashValue(WorldRecenterPhase)", "Int", "{ $0.hashValue } as @Sendable (WorldRecenterPhase) -> Int", { $0.hashValue } as @Sendable (WorldRecenterPhase) -> Int, импорт: "SwiftUI")
    }
}
#endif
