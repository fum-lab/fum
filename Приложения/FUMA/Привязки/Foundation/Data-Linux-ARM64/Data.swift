// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьDataLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавитьИзменение("FoundationEssentials.Data.Iterator.next(Data.Iterator) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout Data.Iterator) -> UInt8?", { $0.next() } as @Sendable (inout Data.Iterator) -> UInt8?)
        добавить("FoundationEssentials.Data.advanced(Data,Int)", "Data", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.advanced(by: $1) } as @Sendable (Data, Int) throws -> Data", { guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.advanced(by: $1) } as @Sendable (Data, Int) throws -> Data)
        добавитьИзменение("FoundationEssentials.Data.append(Data,Data) mutating", "Void", "{ $0.append($1) } as @Sendable (inout Data, Data) -> Void", { $0.append($1) } as @Sendable (inout Data, Data) -> Void)
        добавитьИзменение("FoundationEssentials.Data.append(Data,[UInt8]) mutating", "Void", "{ $0.append(contentsOf: $1) } as @Sendable (inout Data, [UInt8]) -> Void", { $0.append(contentsOf: $1) } as @Sendable (inout Data, [UInt8]) -> Void)
        добавить("FoundationEssentials.Data.index(Data,after:Data.Index)", "Data.Index", "{ guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(after: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index", { guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(after: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index)
        добавить("FoundationEssentials.Data.index(Data,before:Data.Index)", "Data.Index", "{ guard $0.startIndex < $1 && $1 <= $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(before: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index", { guard $0.startIndex < $1 && $1 <= $0.endIndex else { throw POSIXError(.ERANGE) }; return $0.index(before: $1) } as @Sendable (Data, Data.Index) throws -> Data.Index)
        добавитьИзменение("FoundationEssentials.Data.removeAll(Data,Bool) mutating", "Void", "{ $0.removeAll(keepingCapacity: $1) } as @Sendable (inout Data, Bool) -> Void", { $0.removeAll(keepingCapacity: $1) } as @Sendable (inout Data, Bool) -> Void)
        добавитьИзменение("FoundationEssentials.Data.removeFirst(Data,Int) mutating", "Void", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeFirst($1) } as @Sendable (inout Data, Int) throws -> Void", { guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeFirst($1) } as @Sendable (inout Data, Int) throws -> Void)
        добавитьИзменение("FoundationEssentials.Data.removeLast(Data,Int) mutating", "Void", "{ guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeLast($1) } as @Sendable (inout Data, Int) throws -> Void", { guard 0 <= $1 && $1 <= $0.count else { throw POSIXError(.ERANGE) }; return $0.removeLast($1) } as @Sendable (inout Data, Int) throws -> Void)
        добавитьИзменение("FoundationEssentials.Data.reverse(Data) mutating", "Void", "{ $0.reverse() } as @Sendable (inout Data) -> Void", { $0.reverse() } as @Sendable (inout Data) -> Void)
        добавитьИзменение("FoundationEssentials.Data.sort(Data) mutating", "Void", "{ $0.sort() } as @Sendable (inout Data) -> Void", { $0.sort() } as @Sendable (inout Data) -> Void)
        добавить("FoundationEssentials.Data.subscript(Data,Data.Index)", "UInt8", "{ guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0[$1] } as @Sendable (Data, Data.Index) throws -> UInt8", { guard $0.startIndex <= $1 && $1 < $0.endIndex else { throw POSIXError(.ERANGE) }; return $0[$1] } as @Sendable (Data, Data.Index) throws -> UInt8)
    }
}
