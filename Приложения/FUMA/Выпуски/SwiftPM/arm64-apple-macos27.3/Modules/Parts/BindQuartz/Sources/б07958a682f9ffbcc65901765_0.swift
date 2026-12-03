// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Quartz

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б07958a682f9ffbcc65901765_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Quartz.IKCameraDeviceViewDisplayMode.rawAttachmentValueRepresentation(IKCameraDeviceViewDisplayMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKCameraDeviceViewDisplayMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKCameraDeviceViewDisplayMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKCameraDeviceViewTransferMode.rawAttachmentValueRepresentation(IKCameraDeviceViewTransferMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKCameraDeviceViewTransferMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKCameraDeviceViewTransferMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKDeviceBrowserViewDisplayMode.rawAttachmentValueRepresentation(IKDeviceBrowserViewDisplayMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKDeviceBrowserViewDisplayMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKDeviceBrowserViewDisplayMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKImageBrowserCellState.rawAttachmentValueRepresentation(IKImageBrowserCellState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKImageBrowserCellState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKImageBrowserCellState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKImageBrowserDropOperation.rawAttachmentValueRepresentation(IKImageBrowserDropOperation)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKImageBrowserDropOperation) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKImageBrowserDropOperation) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKScannerDeviceViewDisplayMode.rawAttachmentValueRepresentation(IKScannerDeviceViewDisplayMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKScannerDeviceViewDisplayMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKScannerDeviceViewDisplayMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Quartz.IKScannerDeviceViewTransferMode.rawAttachmentValueRepresentation(IKScannerDeviceViewTransferMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKScannerDeviceViewTransferMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (IKScannerDeviceViewTransferMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
