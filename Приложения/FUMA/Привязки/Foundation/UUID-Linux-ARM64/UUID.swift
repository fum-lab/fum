// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьUUIDLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.UUID.!=(UUID,UUID)", "Bool", "{ $0 != $1 } as @Sendable (UUID, UUID) -> Bool", { $0 != $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.<(UUID,UUID)", "Bool", "{ $0 < $1 } as @Sendable (UUID, UUID) -> Bool", { $0 < $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.<=(UUID,UUID)", "Bool", "{ $0 <= $1 } as @Sendable (UUID, UUID) -> Bool", { $0 <= $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.==(UUID,UUID)", "Bool", "{ $0 == $1 } as @Sendable (UUID, UUID) -> Bool", { $0 == $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.>(UUID,UUID)", "Bool", "{ $0 > $1 } as @Sendable (UUID, UUID) -> Bool", { $0 > $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.>=(UUID,UUID)", "Bool", "{ $0 >= $1 } as @Sendable (UUID, UUID) -> Bool", { $0 >= $1 } as @Sendable (UUID, UUID) -> Bool)
        добавить("FoundationEssentials.UUID.init(uuidString:String)", "UUID?", "{ UUID(uuidString: $0) } as @Sendable (String) -> UUID?", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
        добавить("FoundationEssentials.UUID.uuidString(UUID)", "String", "{ $0.uuidString } as @Sendable (UUID) -> String", { $0.uuidString } as @Sendable (UUID) -> String)
    }
}
