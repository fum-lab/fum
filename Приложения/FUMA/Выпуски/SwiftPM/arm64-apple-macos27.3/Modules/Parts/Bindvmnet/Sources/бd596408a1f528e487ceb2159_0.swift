// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import vmnet

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd596408a1f528e487ceb2159_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("vmnet.interface_event_t.!=(interface_event_t,interface_event_t)", "Bool", "{ $0 != $1 } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0 != $1 } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE()", "interface_event_t", "{ interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE } as @Sendable () -> interface_event_t", { interface_event_t.VMNET_INTERFACE_PACKETS_AVAILABLE } as @Sendable () -> interface_event_t)
        добавить("vmnet.interface_event_t.contains(interface_event_t,interface_event_t)", "Bool", "{ $0.contains($1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.contains($1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавитьИзменение("vmnet.interface_event_t.formIntersection(interface_event_t,interface_event_t) mutating", "Void", "{ $0.formIntersection($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void", { $0.formIntersection($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void)
        добавитьИзменение("vmnet.interface_event_t.formSymmetricDifference(interface_event_t,interface_event_t) mutating", "Void", "{ $0.formSymmetricDifference($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void", { $0.formSymmetricDifference($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void)
        добавитьИзменение("vmnet.interface_event_t.formUnion(interface_event_t,interface_event_t) mutating", "Void", "{ $0.formUnion($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void", { $0.formUnion($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void)
        добавить("vmnet.interface_event_t.init()", "interface_event_t", "{ interface_event_t() } as @Sendable () -> interface_event_t", { interface_event_t() } as @Sendable () -> interface_event_t)
        добавить("vmnet.interface_event_t.init(rawValue:UInt32)", "interface_event_t", "{ interface_event_t(rawValue: $0) } as @Sendable (UInt32) -> interface_event_t", { interface_event_t(rawValue: $0) } as @Sendable (UInt32) -> interface_event_t)
        добавить("vmnet.interface_event_t.intersection(interface_event_t,interface_event_t)", "interface_event_t", "{ $0.intersection($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t", { $0.intersection($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t)
        добавить("vmnet.interface_event_t.isDisjoint(interface_event_t,interface_event_t)", "Bool", "{ $0.isDisjoint(with: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.isDisjoint(with: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.isEmpty(interface_event_t)", "Bool", "{ $0.isEmpty } as @Sendable (interface_event_t) -> Bool", { $0.isEmpty } as @Sendable (interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.isStrictSubset(interface_event_t,interface_event_t)", "Bool", "{ $0.isStrictSubset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.isStrictSubset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.isStrictSuperset(interface_event_t,interface_event_t)", "Bool", "{ $0.isStrictSuperset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.isStrictSuperset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.isSubset(interface_event_t,interface_event_t)", "Bool", "{ $0.isSubset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.isSubset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавить("vmnet.interface_event_t.isSuperset(interface_event_t,interface_event_t)", "Bool", "{ $0.isSuperset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool", { $0.isSuperset(of: $1) } as @Sendable (interface_event_t, interface_event_t) -> Bool)
        добавитьИзменение("vmnet.interface_event_t.subtract(interface_event_t,interface_event_t) mutating", "Void", "{ $0.subtract($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void", { $0.subtract($1) } as @Sendable (inout interface_event_t, interface_event_t) -> Void)
        добавить("vmnet.interface_event_t.subtracting(interface_event_t,interface_event_t)", "interface_event_t", "{ $0.subtracting($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t", { $0.subtracting($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t)
        добавить("vmnet.interface_event_t.symmetricDifference(interface_event_t,interface_event_t)", "interface_event_t", "{ $0.symmetricDifference($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t", { $0.symmetricDifference($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t)
        добавить("vmnet.interface_event_t.union(interface_event_t,interface_event_t)", "interface_event_t", "{ $0.union($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t", { $0.union($1) } as @Sendable (interface_event_t, interface_event_t) -> interface_event_t)
        добавить("vmnet.operating_modes_t.!=(operating_modes_t,operating_modes_t)", "Bool", "{ $0 != $1 } as @Sendable (operating_modes_t, operating_modes_t) -> Bool", { $0 != $1 } as @Sendable (operating_modes_t, operating_modes_t) -> Bool)
        добавить("vmnet.operating_modes_t.VMNET_BRIDGED_MODE()", "operating_modes_t", "{ operating_modes_t.VMNET_BRIDGED_MODE } as @Sendable () -> operating_modes_t", { operating_modes_t.VMNET_BRIDGED_MODE } as @Sendable () -> operating_modes_t)
        добавить("vmnet.operating_modes_t.VMNET_HOST_MODE()", "operating_modes_t", "{ operating_modes_t.VMNET_HOST_MODE } as @Sendable () -> operating_modes_t", { operating_modes_t.VMNET_HOST_MODE } as @Sendable () -> operating_modes_t)
        добавить("vmnet.operating_modes_t.VMNET_SHARED_MODE()", "operating_modes_t", "{ operating_modes_t.VMNET_SHARED_MODE } as @Sendable () -> operating_modes_t", { operating_modes_t.VMNET_SHARED_MODE } as @Sendable () -> operating_modes_t)
        добавить("vmnet.operating_modes_t.hashValue(operating_modes_t)", "Int", "{ $0.hashValue } as @Sendable (operating_modes_t) -> Int", { $0.hashValue } as @Sendable (operating_modes_t) -> Int)
        добавить("vmnet.operating_modes_t.init(rawValue:UInt32)", "operating_modes_t?", "{ operating_modes_t(rawValue: $0) } as @Sendable (UInt32) -> operating_modes_t?", { operating_modes_t(rawValue: $0) } as @Sendable (UInt32) -> operating_modes_t?)
        добавить("vmnet.vmnet_return_t.!=(vmnet_return_t,vmnet_return_t)", "Bool", "{ $0 != $1 } as @Sendable (vmnet_return_t, vmnet_return_t) -> Bool", { $0 != $1 } as @Sendable (vmnet_return_t, vmnet_return_t) -> Bool)
        добавить("vmnet.vmnet_return_t.VMNET_BUFFER_EXHAUSTED()", "vmnet_return_t", "{ vmnet_return_t.VMNET_BUFFER_EXHAUSTED } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_BUFFER_EXHAUSTED } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_FAILURE()", "vmnet_return_t", "{ vmnet_return_t.VMNET_FAILURE } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_FAILURE } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_INVALID_ACCESS()", "vmnet_return_t", "{ vmnet_return_t.VMNET_INVALID_ACCESS } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_INVALID_ACCESS } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_INVALID_ARGUMENT()", "vmnet_return_t", "{ vmnet_return_t.VMNET_INVALID_ARGUMENT } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_INVALID_ARGUMENT } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_MEM_FAILURE()", "vmnet_return_t", "{ vmnet_return_t.VMNET_MEM_FAILURE } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_MEM_FAILURE } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_NOT_AUTHORIZED()", "vmnet_return_t", "{ vmnet_return_t.VMNET_NOT_AUTHORIZED } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_NOT_AUTHORIZED } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_PACKET_TOO_BIG()", "vmnet_return_t", "{ vmnet_return_t.VMNET_PACKET_TOO_BIG } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_PACKET_TOO_BIG } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_SETUP_INCOMPLETE()", "vmnet_return_t", "{ vmnet_return_t.VMNET_SETUP_INCOMPLETE } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_SETUP_INCOMPLETE } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_SHARING_SERVICE_BUSY()", "vmnet_return_t", "{ vmnet_return_t.VMNET_SHARING_SERVICE_BUSY } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_SHARING_SERVICE_BUSY } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_SUCCESS()", "vmnet_return_t", "{ vmnet_return_t.VMNET_SUCCESS } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_SUCCESS } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.VMNET_TOO_MANY_PACKETS()", "vmnet_return_t", "{ vmnet_return_t.VMNET_TOO_MANY_PACKETS } as @Sendable () -> vmnet_return_t", { vmnet_return_t.VMNET_TOO_MANY_PACKETS } as @Sendable () -> vmnet_return_t)
        добавить("vmnet.vmnet_return_t.hashValue(vmnet_return_t)", "Int", "{ $0.hashValue } as @Sendable (vmnet_return_t) -> Int", { $0.hashValue } as @Sendable (vmnet_return_t) -> Int)
        добавить("vmnet.vmnet_return_t.init(rawValue:UInt32)", "vmnet_return_t?", "{ vmnet_return_t(rawValue: $0) } as @Sendable (UInt32) -> vmnet_return_t?", { vmnet_return_t(rawValue: $0) } as @Sendable (UInt32) -> vmnet_return_t?)
        добавить("vmnet.vmpktdesc.vm_flags(vmpktdesc)", "UInt32", "{ $0.vm_flags } as @MainActor @Sendable (vmpktdesc) -> UInt32", { $0.vm_flags } as @MainActor @Sendable (vmpktdesc) -> UInt32, главныйАктор: true)
        добавить("vmnet.vmpktdesc.vm_pkt_iovcnt(vmpktdesc)", "UInt32", "{ $0.vm_pkt_iovcnt } as @MainActor @Sendable (vmpktdesc) -> UInt32", { $0.vm_pkt_iovcnt } as @MainActor @Sendable (vmpktdesc) -> UInt32, главныйАктор: true)
        добавить("vmnet.vmpktdesc.vm_pkt_size(vmpktdesc)", "Int", "{ $0.vm_pkt_size } as @MainActor @Sendable (vmpktdesc) -> Int", { $0.vm_pkt_size } as @MainActor @Sendable (vmpktdesc) -> Int, главныйАктор: true)
    }
}
#endif
