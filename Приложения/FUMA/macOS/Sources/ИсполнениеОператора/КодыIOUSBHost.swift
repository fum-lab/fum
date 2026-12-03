// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOUSBHost

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыIOUSBHost() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)", "UInt", "{ $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt", { $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt)
        добавить("IOUSBHost.IOUSBHostDevicePropertyKey.rawValue(IOUSBHostDevicePropertyKey)", "String", "{ $0.rawValue } as @Sendable (IOUSBHostDevicePropertyKey) -> String", { $0.rawValue } as @Sendable (IOUSBHostDevicePropertyKey) -> String)
        добавить("IOUSBHost.IOUSBHostInterfacePropertyKey.rawValue(IOUSBHostInterfacePropertyKey)", "String", "{ $0.rawValue } as @Sendable (IOUSBHostInterfacePropertyKey) -> String", { $0.rawValue } as @Sendable (IOUSBHostInterfacePropertyKey) -> String)
        добавить("IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)", "UInt32", "{ $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32)
        добавить("IOUSBHost.IOUSBHostIsochronousTransferOptions.rawValue(IOUSBHostIsochronousTransferOptions)", "UInt32", "{ $0.rawValue } as @Sendable (IOUSBHostIsochronousTransferOptions) -> UInt32", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransferOptions) -> UInt32)
        добавить("IOUSBHost.IOUSBHostMatchingPropertyKey.rawValue(IOUSBHostMatchingPropertyKey)", "String", "{ $0.rawValue } as @Sendable (IOUSBHostMatchingPropertyKey) -> String", { $0.rawValue } as @Sendable (IOUSBHostMatchingPropertyKey) -> String)
        добавить("IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)", "UInt", "{ $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt", { $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt)
        добавить("IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)", "UInt", "{ $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt", { $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt)
        добавить("IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)", "UInt", "{ $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt", { $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt)
    }
}
#endif
