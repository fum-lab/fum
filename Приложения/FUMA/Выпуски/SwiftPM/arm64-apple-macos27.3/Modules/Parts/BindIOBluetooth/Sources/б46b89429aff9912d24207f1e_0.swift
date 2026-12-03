// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import IOBluetooth

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б46b89429aff9912d24207f1e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.asyncIDRefCon(BluetoothHCIRequestCallbackInfo)", "Darwin.mach_vm_address_t", "{ $0.asyncIDRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t", { $0.asyncIDRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t, зависимости: ["Darwin"])
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.init(userCallback:Darwin.mach_vm_address_t,userRefCon:Darwin.mach_vm_address_t,internalRefCon:Darwin.mach_vm_address_t,asyncIDRefCon:Darwin.mach_vm_address_t,reserved:Darwin.mach_vm_address_t)", "BluetoothHCIRequestCallbackInfo", "{ BluetoothHCIRequestCallbackInfo(userCallback: $0, userRefCon: $1, internalRefCon: $2, asyncIDRefCon: $3, reserved: $4) } as @Sendable (Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t) -> BluetoothHCIRequestCallbackInfo", { BluetoothHCIRequestCallbackInfo(userCallback: $0, userRefCon: $1, internalRefCon: $2, asyncIDRefCon: $3, reserved: $4) } as @Sendable (Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t, Darwin.mach_vm_address_t) -> BluetoothHCIRequestCallbackInfo, зависимости: ["Darwin"])
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.internalRefCon(BluetoothHCIRequestCallbackInfo)", "Darwin.mach_vm_address_t", "{ $0.internalRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t", { $0.internalRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t, зависимости: ["Darwin"])
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.reserved(BluetoothHCIRequestCallbackInfo)", "Darwin.mach_vm_address_t", "{ $0.reserved } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t", { $0.reserved } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t, зависимости: ["Darwin"])
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.userCallback(BluetoothHCIRequestCallbackInfo)", "Darwin.mach_vm_address_t", "{ $0.userCallback } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t", { $0.userCallback } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t, зависимости: ["Darwin"])
        добавить("IOBluetooth.BluetoothHCIRequestCallbackInfo.userRefCon(BluetoothHCIRequestCallbackInfo)", "Darwin.mach_vm_address_t", "{ $0.userRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t", { $0.userRefCon } as @Sendable (BluetoothHCIRequestCallbackInfo) -> Darwin.mach_vm_address_t, зависимости: ["Darwin"])
    }
}
#endif
