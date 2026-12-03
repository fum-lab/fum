// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbfddad9024cb0088870dbaea_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCCaptureResolutionType.rawAttachmentValueRepresentation(SCCaptureResolutionType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCCaptureResolutionType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCCaptureResolutionType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCContentSharingPickerMode.rawAttachmentValueRepresentation(SCContentSharingPickerMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCContentSharingPickerMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCContentSharingPickerMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawAttachmentValueRepresentation(SCPresenterOverlayAlertSetting)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCPresenterOverlayAlertSetting) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCPresenterOverlayAlertSetting) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawAttachmentValueRepresentation(SCScreenshotConfiguration.DisplayIntent)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCScreenshotConfiguration.DisplayIntent) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCScreenshotConfiguration.DisplayIntent) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawAttachmentValueRepresentation(SCScreenshotConfiguration.DynamicRange)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCScreenshotConfiguration.DynamicRange) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCScreenshotConfiguration.DynamicRange) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
