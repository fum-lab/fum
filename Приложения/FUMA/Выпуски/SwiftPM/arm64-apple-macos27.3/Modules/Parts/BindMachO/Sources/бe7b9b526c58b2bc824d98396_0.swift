// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MachO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe7b9b526c58b2bc824d98396_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MachO.X86_64_RELOC_BRANCH() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_BRANCH } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_BRANCH } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_GOT() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_GOT } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_GOT } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_GOT_LOAD() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_GOT_LOAD } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_GOT_LOAD } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_SIGNED() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_SIGNED } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_SIGNED } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_SIGNED_1() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_SIGNED_1 } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_SIGNED_1 } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_SIGNED_2() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_SIGNED_2 } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_SIGNED_2 } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_SIGNED_4() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_SIGNED_4 } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_SIGNED_4 } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_SUBTRACTOR() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_SUBTRACTOR } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_SUBTRACTOR } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_TLV() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_TLV } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_TLV } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.X86_64_RELOC_UNSIGNED() get", "reloc_type_x86_64", "{ MachO.X86_64_RELOC_UNSIGNED } as @Sendable () -> reloc_type_x86_64", { MachO.X86_64_RELOC_UNSIGNED } as @Sendable () -> reloc_type_x86_64)
        добавить("MachO.reloc_type_x86_64.!=(reloc_type_x86_64,reloc_type_x86_64)", "Bool", "{ $0 != $1 } as @Sendable (reloc_type_x86_64, reloc_type_x86_64) -> Bool", { $0 != $1 } as @Sendable (reloc_type_x86_64, reloc_type_x86_64) -> Bool)
        добавить("MachO.reloc_type_x86_64.hashValue(reloc_type_x86_64)", "Int", "{ $0.hashValue } as @Sendable (reloc_type_x86_64) -> Int", { $0.hashValue } as @Sendable (reloc_type_x86_64) -> Int)
        добавить("MachO.reloc_type_x86_64.init(UInt32)", "reloc_type_x86_64", "{ reloc_type_x86_64($0) } as @Sendable (UInt32) -> reloc_type_x86_64", { reloc_type_x86_64($0) } as @Sendable (UInt32) -> reloc_type_x86_64)
        добавить("MachO.reloc_type_x86_64.init(rawValue:UInt32)", "reloc_type_x86_64", "{ reloc_type_x86_64(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_x86_64", { reloc_type_x86_64(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_x86_64)
        добавить("MachO.reloc_type_x86_64.rawValue(reloc_type_x86_64)", "UInt32", "{ $0.rawValue } as @Sendable (reloc_type_x86_64) -> UInt32", { $0.rawValue } as @Sendable (reloc_type_x86_64) -> UInt32)
    }
}
#endif
