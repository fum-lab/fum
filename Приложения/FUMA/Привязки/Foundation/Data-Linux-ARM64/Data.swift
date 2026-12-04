// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьDataLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.Data.count(Data)", "Int", "{ $0.count } as @Sendable (Data) -> Int", { $0.count } as @Sendable (Data) -> Int)
        добавить("FoundationEssentials.Data.endIndex(Data)", "Data.Index", "{ $0.endIndex } as @Sendable (Data) -> Data.Index", { $0.endIndex } as @Sendable (Data) -> Data.Index)
        добавить("FoundationEssentials.Data.init()", "Data", "{ Data() } as @Sendable () -> Data", { Data() } as @Sendable () -> Data)
        добавить("FoundationEssentials.Data.isEmpty(Data)", "Bool", "{ $0.isEmpty } as @Sendable (Data) -> Bool", { $0.isEmpty } as @Sendable (Data) -> Bool)
        добавить("FoundationEssentials.Data.startIndex(Data)", "Data.Index", "{ $0.startIndex } as @Sendable (Data) -> Data.Index", { $0.startIndex } as @Sendable (Data) -> Data.Index)
    }
}
