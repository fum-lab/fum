// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Quartz

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыQuartz() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Quartz.IKCameraDeviceViewDisplayMode.rawValue(IKCameraDeviceViewDisplayMode)", "Int", "{ $0.rawValue } as @Sendable (IKCameraDeviceViewDisplayMode) -> Int", { $0.rawValue } as @Sendable (IKCameraDeviceViewDisplayMode) -> Int)
        добавить("Quartz.IKCameraDeviceViewTransferMode.rawValue(IKCameraDeviceViewTransferMode)", "Int", "{ $0.rawValue } as @Sendable (IKCameraDeviceViewTransferMode) -> Int", { $0.rawValue } as @Sendable (IKCameraDeviceViewTransferMode) -> Int)
        добавить("Quartz.IKDeviceBrowserViewDisplayMode.rawValue(IKDeviceBrowserViewDisplayMode)", "Int", "{ $0.rawValue } as @Sendable (IKDeviceBrowserViewDisplayMode) -> Int", { $0.rawValue } as @Sendable (IKDeviceBrowserViewDisplayMode) -> Int)
        добавить("Quartz.IKScannerDeviceViewDisplayMode.rawValue(IKScannerDeviceViewDisplayMode)", "Int", "{ $0.rawValue } as @Sendable (IKScannerDeviceViewDisplayMode) -> Int", { $0.rawValue } as @Sendable (IKScannerDeviceViewDisplayMode) -> Int)
        добавить("Quartz.IKScannerDeviceViewTransferMode.rawValue(IKScannerDeviceViewTransferMode)", "Int", "{ $0.rawValue } as @Sendable (IKScannerDeviceViewTransferMode) -> Int", { $0.rawValue } as @Sendable (IKScannerDeviceViewTransferMode) -> Int)
    }
}
#endif
