// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import DiscRecording
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf96ff9dbdebc035abb43502e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DiscRecording.DRDeviceAcquireExclusiveAccess(DRDeviceRef)", "Darwin.OSStatus", "DiscRecording.DRDeviceAcquireExclusiveAccess as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus", DiscRecording.DRDeviceAcquireExclusiveAccess as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("DiscRecording.DRDeviceCloseTray(DRDeviceRef)", "Darwin.OSStatus", "DiscRecording.DRDeviceCloseTray as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus", DiscRecording.DRDeviceCloseTray as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("DiscRecording.DRDeviceEjectMedia(DRDeviceRef)", "Darwin.OSStatus", "DiscRecording.DRDeviceEjectMedia as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus", DiscRecording.DRDeviceEjectMedia as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("DiscRecording.DRDeviceOpenTray(DRDeviceRef)", "Darwin.OSStatus", "DiscRecording.DRDeviceOpenTray as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus", DiscRecording.DRDeviceOpenTray as @MainActor @Sendable (DRDeviceRef) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("DiscRecording.DREraseStart(DREraseRef)", "Darwin.OSStatus", "DiscRecording.DREraseStart as @MainActor @Sendable (DREraseRef) -> Darwin.OSStatus", DiscRecording.DREraseStart as @MainActor @Sendable (DREraseRef) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
