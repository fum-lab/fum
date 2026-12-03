// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import unwind

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б284e50aee3c759aff00e1359_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("unwind.dwarf_eh_bases.dbase(dwarf_eh_bases)", "UInt", "{ $0.dbase } as @Sendable (dwarf_eh_bases) -> UInt", { $0.dbase } as @Sendable (dwarf_eh_bases) -> UInt)
        добавить("unwind.dwarf_eh_bases.func(dwarf_eh_bases)", "UInt", "{ $0.func } as @Sendable (dwarf_eh_bases) -> UInt", { $0.func } as @Sendable (dwarf_eh_bases) -> UInt)
        добавить("unwind.dwarf_eh_bases.init()", "dwarf_eh_bases", "{ dwarf_eh_bases() } as @Sendable () -> dwarf_eh_bases", { dwarf_eh_bases() } as @Sendable () -> dwarf_eh_bases)
        добавить("unwind.dwarf_eh_bases.init(tbase:UInt,dbase:UInt,func:UInt)", "dwarf_eh_bases", "{ dwarf_eh_bases(tbase: $0, dbase: $1, func: $2) } as @Sendable (UInt, UInt, UInt) -> dwarf_eh_bases", { dwarf_eh_bases(tbase: $0, dbase: $1, func: $2) } as @Sendable (UInt, UInt, UInt) -> dwarf_eh_bases)
        добавить("unwind.dwarf_eh_bases.tbase(dwarf_eh_bases)", "UInt", "{ $0.tbase } as @Sendable (dwarf_eh_bases) -> UInt", { $0.tbase } as @Sendable (dwarf_eh_bases) -> UInt)
    }
}
#endif
