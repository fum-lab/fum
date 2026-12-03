// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVRouting
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc4f6cd1f1750931248aac344_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVRouting.AVCustomRoutingEventReason.!=(AVCustomRoutingEventReason,AVCustomRoutingEventReason)", "Bool", "{ $0 != $1 } as @Sendable (AVCustomRoutingEventReason, AVCustomRoutingEventReason) -> Bool", { $0 != $1 } as @Sendable (AVCustomRoutingEventReason, AVCustomRoutingEventReason) -> Bool)
        добавить("AVRouting.AVCustomRoutingEventReason.activate()", "AVCustomRoutingEventReason", "{ AVCustomRoutingEventReason.activate } as @Sendable () -> AVCustomRoutingEventReason", { AVCustomRoutingEventReason.activate } as @Sendable () -> AVCustomRoutingEventReason)
        добавить("AVRouting.AVCustomRoutingEventReason.deactivate()", "AVCustomRoutingEventReason", "{ AVCustomRoutingEventReason.deactivate } as @Sendable () -> AVCustomRoutingEventReason", { AVCustomRoutingEventReason.deactivate } as @Sendable () -> AVCustomRoutingEventReason)
        добавить("AVRouting.AVCustomRoutingEventReason.hashValue(AVCustomRoutingEventReason)", "Int", "{ $0.hashValue } as @Sendable (AVCustomRoutingEventReason) -> Int", { $0.hashValue } as @Sendable (AVCustomRoutingEventReason) -> Int)
        добавить("AVRouting.AVCustomRoutingEventReason.init(rawValue:Int)", "AVCustomRoutingEventReason?", "{ AVCustomRoutingEventReason(rawValue: $0) } as @Sendable (Int) -> AVCustomRoutingEventReason?", { AVCustomRoutingEventReason(rawValue: $0) } as @Sendable (Int) -> AVCustomRoutingEventReason?)
        добавить("AVRouting.AVCustomRoutingEventReason.reactivate()", "AVCustomRoutingEventReason", "{ AVCustomRoutingEventReason.reactivate } as @Sendable () -> AVCustomRoutingEventReason", { AVCustomRoutingEventReason.reactivate } as @Sendable () -> AVCustomRoutingEventReason)
    }
}
#endif
