// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MachO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcbb23f1e6eccc24d2984d6be_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MachO.ARM_RELOC_BR24() get", "reloc_type_arm", "{ MachO.ARM_RELOC_BR24 } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_BR24 } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_HALF() get", "reloc_type_arm", "{ MachO.ARM_RELOC_HALF } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_HALF } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_HALF_SECTDIFF() get", "reloc_type_arm", "{ MachO.ARM_RELOC_HALF_SECTDIFF } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_HALF_SECTDIFF } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_LOCAL_SECTDIFF() get", "reloc_type_arm", "{ MachO.ARM_RELOC_LOCAL_SECTDIFF } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_LOCAL_SECTDIFF } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_PAIR() get", "reloc_type_arm", "{ MachO.ARM_RELOC_PAIR } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_PAIR } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_PB_LA_PTR() get", "reloc_type_arm", "{ MachO.ARM_RELOC_PB_LA_PTR } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_PB_LA_PTR } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_SECTDIFF() get", "reloc_type_arm", "{ MachO.ARM_RELOC_SECTDIFF } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_SECTDIFF } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_RELOC_VANILLA() get", "reloc_type_arm", "{ MachO.ARM_RELOC_VANILLA } as @Sendable () -> reloc_type_arm", { MachO.ARM_RELOC_VANILLA } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_THUMB_32BIT_BRANCH() get", "reloc_type_arm", "{ MachO.ARM_THUMB_32BIT_BRANCH } as @Sendable () -> reloc_type_arm", { MachO.ARM_THUMB_32BIT_BRANCH } as @Sendable () -> reloc_type_arm)
        добавить("MachO.ARM_THUMB_RELOC_BR22() get", "reloc_type_arm", "{ MachO.ARM_THUMB_RELOC_BR22 } as @Sendable () -> reloc_type_arm", { MachO.ARM_THUMB_RELOC_BR22 } as @Sendable () -> reloc_type_arm)
        добавить("MachO.reloc_type_arm.!=(reloc_type_arm,reloc_type_arm)", "Bool", "{ $0 != $1 } as @Sendable (reloc_type_arm, reloc_type_arm) -> Bool", { $0 != $1 } as @Sendable (reloc_type_arm, reloc_type_arm) -> Bool)
        добавить("MachO.reloc_type_arm.hashValue(reloc_type_arm)", "Int", "{ $0.hashValue } as @Sendable (reloc_type_arm) -> Int", { $0.hashValue } as @Sendable (reloc_type_arm) -> Int)
        добавить("MachO.reloc_type_arm.init(UInt32)", "reloc_type_arm", "{ reloc_type_arm($0) } as @Sendable (UInt32) -> reloc_type_arm", { reloc_type_arm($0) } as @Sendable (UInt32) -> reloc_type_arm)
        добавить("MachO.reloc_type_arm.init(rawValue:UInt32)", "reloc_type_arm", "{ reloc_type_arm(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_arm", { reloc_type_arm(rawValue: $0) } as @Sendable (UInt32) -> reloc_type_arm)
        добавить("MachO.reloc_type_arm.rawValue(reloc_type_arm)", "UInt32", "{ $0.rawValue } as @Sendable (reloc_type_arm) -> UInt32", { $0.rawValue } as @Sendable (reloc_type_arm) -> UInt32)
    }
}
#endif
