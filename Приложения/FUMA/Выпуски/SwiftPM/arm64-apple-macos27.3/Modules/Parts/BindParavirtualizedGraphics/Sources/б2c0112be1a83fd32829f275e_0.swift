// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ParavirtualizedGraphics

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2c0112be1a83fd32829f275e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ParavirtualizedGraphics.HAS_NS_BITMAP_HEADER() get", "Int32", "{ ParavirtualizedGraphics.HAS_NS_BITMAP_HEADER } as @Sendable () -> Int32", { ParavirtualizedGraphics.HAS_NS_BITMAP_HEADER } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PGDeviceDescriptor.displayPortCount(PGDeviceDescriptor)", "UInt32", "{ $0.displayPortCount } as @MainActor @Sendable (PGDeviceDescriptor) -> UInt32", { $0.displayPortCount } as @MainActor @Sendable (PGDeviceDescriptor) -> UInt32, главныйАктор: true)
        добавитьИзменение("ParavirtualizedGraphics.PGDeviceDescriptor.displayPortCount(PGDeviceDescriptor,UInt32) set", "Void", "{ $0.displayPortCount = $1 } as @MainActor @Sendable (inout PGDeviceDescriptor, UInt32) -> Void", { $0.displayPortCount = $1 } as @MainActor @Sendable (inout PGDeviceDescriptor, UInt32) -> Void, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDeviceDescriptor.mmioLength(PGDeviceDescriptor)", "Int", "{ $0.mmioLength } as @MainActor @Sendable (PGDeviceDescriptor) -> Int", { $0.mmioLength } as @MainActor @Sendable (PGDeviceDescriptor) -> Int, главныйАктор: true)
        добавитьИзменение("ParavirtualizedGraphics.PGDeviceDescriptor.mmioLength(PGDeviceDescriptor,Int) set", "Void", "{ $0.mmioLength = $1 } as @MainActor @Sendable (inout PGDeviceDescriptor, Int) -> Void", { $0.mmioLength = $1 } as @MainActor @Sendable (inout PGDeviceDescriptor, Int) -> Void, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDisplayCoord_t.init()", "PGDisplayCoord_t", "{ PGDisplayCoord_t() } as @Sendable () -> PGDisplayCoord_t", { PGDisplayCoord_t() } as @Sendable () -> PGDisplayCoord_t)
        добавить("ParavirtualizedGraphics.PGDisplayCoord_t.init(x:UInt16,y:UInt16)", "PGDisplayCoord_t", "{ PGDisplayCoord_t(x: $0, y: $1) } as @Sendable (UInt16, UInt16) -> PGDisplayCoord_t", { PGDisplayCoord_t(x: $0, y: $1) } as @Sendable (UInt16, UInt16) -> PGDisplayCoord_t)
        добавить("ParavirtualizedGraphics.PGDisplayCoord_t.x(PGDisplayCoord_t)", "UInt16", "{ $0.x } as @Sendable (PGDisplayCoord_t) -> UInt16", { $0.x } as @Sendable (PGDisplayCoord_t) -> UInt16)
        добавить("ParavirtualizedGraphics.PGDisplayCoord_t.y(PGDisplayCoord_t)", "UInt16", "{ $0.y } as @Sendable (PGDisplayCoord_t) -> UInt16", { $0.y } as @Sendable (PGDisplayCoord_t) -> UInt16)
        добавить("ParavirtualizedGraphics.PGDisplayDescriptor.name(PGDisplayDescriptor)", "String?", "{ $0.name } as @MainActor @Sendable (PGDisplayDescriptor) -> String?", { $0.name } as @MainActor @Sendable (PGDisplayDescriptor) -> String?, главныйАктор: true)
        добавитьИзменение("ParavirtualizedGraphics.PGDisplayDescriptor.name(PGDisplayDescriptor,String?) set", "Void", "{ $0.name = $1 } as @MainActor @Sendable (inout PGDisplayDescriptor, String?) -> Void", { $0.name = $1 } as @MainActor @Sendable (inout PGDisplayDescriptor, String?) -> Void, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDisplayDescriptor.sizeInMillimeters(PGDisplayDescriptor)", "Foundation.NSSize", "{ $0.sizeInMillimeters } as @MainActor @Sendable (PGDisplayDescriptor) -> Foundation.NSSize", { $0.sizeInMillimeters } as @MainActor @Sendable (PGDisplayDescriptor) -> Foundation.NSSize, главныйАктор: true)
        добавитьИзменение("ParavirtualizedGraphics.PGDisplayDescriptor.sizeInMillimeters(PGDisplayDescriptor,Foundation.NSSize) set", "Void", "{ $0.sizeInMillimeters = $1 } as @MainActor @Sendable (inout PGDisplayDescriptor, Foundation.NSSize) -> Void", { $0.sizeInMillimeters = $1 } as @MainActor @Sendable (inout PGDisplayDescriptor, Foundation.NSSize) -> Void, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDisplayMode.init(sizeInPixels:PGDisplayCoord_t,refreshRateInHz:Double)", "PGDisplayMode?", "{ PGDisplayMode(sizeInPixels: $0, refreshRateInHz: $1) } as @MainActor @Sendable (PGDisplayCoord_t, Double) -> PGDisplayMode?", { PGDisplayMode(sizeInPixels: $0, refreshRateInHz: $1) } as @MainActor @Sendable (PGDisplayCoord_t, Double) -> PGDisplayMode?, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDisplayMode.refreshRate(PGDisplayMode)", "Double", "{ $0.refreshRate } as @MainActor @Sendable (PGDisplayMode) -> Double", { $0.refreshRate } as @MainActor @Sendable (PGDisplayMode) -> Double, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGDisplayMode.sizeInPixels(PGDisplayMode)", "PGDisplayCoord_t", "{ $0.sizeInPixels } as @MainActor @Sendable (PGDisplayMode) -> PGDisplayCoord_t", { $0.sizeInPixels } as @MainActor @Sendable (PGDisplayMode) -> PGDisplayCoord_t, главныйАктор: true)
        добавить("ParavirtualizedGraphics.PGMaxDisplayPortCount()", "UInt32", "ParavirtualizedGraphics.PGMaxDisplayPortCount as @Sendable () -> UInt32", ParavirtualizedGraphics.PGMaxDisplayPortCount as @Sendable () -> UInt32)
        добавить("ParavirtualizedGraphics.PGPhysicalMemoryRange_s.init()", "PGPhysicalMemoryRange_s", "{ PGPhysicalMemoryRange_s() } as @Sendable () -> PGPhysicalMemoryRange_s", { PGPhysicalMemoryRange_s() } as @Sendable () -> PGPhysicalMemoryRange_s)
        добавить("ParavirtualizedGraphics.PGPhysicalMemoryRange_s.init(physicalAddress:UInt64,physicalLength:UInt64)", "PGPhysicalMemoryRange_s", "{ PGPhysicalMemoryRange_s(physicalAddress: $0, physicalLength: $1) } as @Sendable (UInt64, UInt64) -> PGPhysicalMemoryRange_s", { PGPhysicalMemoryRange_s(physicalAddress: $0, physicalLength: $1) } as @Sendable (UInt64, UInt64) -> PGPhysicalMemoryRange_s)
        добавить("ParavirtualizedGraphics.PGPhysicalMemoryRange_s.physicalAddress(PGPhysicalMemoryRange_s)", "UInt64", "{ $0.physicalAddress } as @Sendable (PGPhysicalMemoryRange_s) -> UInt64", { $0.physicalAddress } as @Sendable (PGPhysicalMemoryRange_s) -> UInt64)
        добавить("ParavirtualizedGraphics.PGPhysicalMemoryRange_s.physicalLength(PGPhysicalMemoryRange_s)", "UInt64", "{ $0.physicalLength } as @Sendable (PGPhysicalMemoryRange_s) -> UInt64", { $0.physicalLength } as @Sendable (PGPhysicalMemoryRange_s) -> UInt64)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.!=(PGResumeErrorCode,PGResumeErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (PGResumeErrorCode, PGResumeErrorCode) -> Bool", { $0 != $1 } as @Sendable (PGResumeErrorCode, PGResumeErrorCode) -> Bool)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.hashValue(PGResumeErrorCode)", "Int", "{ $0.hashValue } as @Sendable (PGResumeErrorCode) -> Int", { $0.hashValue } as @Sendable (PGResumeErrorCode) -> Int)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.incompatibleDevice()", "PGResumeErrorCode", "{ PGResumeErrorCode.incompatibleDevice } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.incompatibleDevice } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.init(rawValue:UInt)", "PGResumeErrorCode?", "{ PGResumeErrorCode(rawValue: $0) } as @Sendable (UInt) -> PGResumeErrorCode?", { PGResumeErrorCode(rawValue: $0) } as @Sendable (UInt) -> PGResumeErrorCode?)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.internalFault()", "PGResumeErrorCode", "{ PGResumeErrorCode.internalFault } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.internalFault } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.invalidContent()", "PGResumeErrorCode", "{ PGResumeErrorCode.invalidContent } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.invalidContent } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.invalidDisplayPortCount()", "PGResumeErrorCode", "{ PGResumeErrorCode.invalidDisplayPortCount } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.invalidDisplayPortCount } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.invalidGuestVersion()", "PGResumeErrorCode", "{ PGResumeErrorCode.invalidGuestVersion } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.invalidGuestVersion } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.invalidSuspendStateVersion()", "PGResumeErrorCode", "{ PGResumeErrorCode.invalidSuspendStateVersion } as @Sendable () -> PGResumeErrorCode", { PGResumeErrorCode.invalidSuspendStateVersion } as @Sendable () -> PGResumeErrorCode)
        добавить("ParavirtualizedGraphics.PGResumeErrorDomain() get", "String", "{ ParavirtualizedGraphics.PGResumeErrorDomain } as @Sendable () -> String", { ParavirtualizedGraphics.PGResumeErrorDomain } as @Sendable () -> String)
        добавить("ParavirtualizedGraphics.PG_PCI_BAR_MMIO() get", "Int32", "{ ParavirtualizedGraphics.PG_PCI_BAR_MMIO } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_PCI_BAR_MMIO } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_PCI_DEVICE_ID() get", "Int32", "{ ParavirtualizedGraphics.PG_PCI_DEVICE_ID } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_PCI_DEVICE_ID } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_PCI_MAX_MSI_VECTORS() get", "Int32", "{ ParavirtualizedGraphics.PG_PCI_MAX_MSI_VECTORS } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_PCI_MAX_MSI_VECTORS } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_PCI_VENDOR_ID() get", "Int32", "{ ParavirtualizedGraphics.PG_PCI_VENDOR_ID } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_PCI_VENDOR_ID } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_CREATE_DEVICE() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_CREATE_DEVICE } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_CREATE_DEVICE } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_CURSOR_GLYPH_HANDLER2() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_CURSOR_GLYPH_HANDLER2 } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_CURSOR_GLYPH_HANDLER2 } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_PORT_COUNT() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_PORT_COUNT } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_PORT_COUNT } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP_HANDLER() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP_HANDLER } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_DISPLAY_SLEEP_HANDLER } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_EFI() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_EFI } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_EFI } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_MODELIST_RESPONSIVENESS_HANDLER() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_MODELIST_RESPONSIVENESS_HANDLER } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_MODELIST_RESPONSIVENESS_HANDLER } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_PAUSE_UNPAUSE() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_PAUSE_UNPAUSE } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_PAUSE_UNPAUSE } as @Sendable () -> Int32)
        добавить("ParavirtualizedGraphics.PG_SUPPORT_RESET() get", "Int32", "{ ParavirtualizedGraphics.PG_SUPPORT_RESET } as @Sendable () -> Int32", { ParavirtualizedGraphics.PG_SUPPORT_RESET } as @Sendable () -> Int32)
    }
}
#endif
