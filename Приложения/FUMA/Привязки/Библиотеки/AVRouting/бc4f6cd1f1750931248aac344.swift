// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVRouting
import Foundation

extension КаталогAPI {
    mutating func бc4f6cd1f1750931248aac344() {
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
