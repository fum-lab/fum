// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыScreenCaptureKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.rawValue(SCCaptureDynamicRange)", "Int", "{ $0.rawValue } as @Sendable (SCCaptureDynamicRange) -> Int", { $0.rawValue } as @Sendable (SCCaptureDynamicRange) -> Int)
        добавить("ScreenCaptureKit.SCCaptureResolutionType.rawValue(SCCaptureResolutionType)", "Int", "{ $0.rawValue } as @Sendable (SCCaptureResolutionType) -> Int", { $0.rawValue } as @Sendable (SCCaptureResolutionType) -> Int)
        добавить("ScreenCaptureKit.SCContentSharingPickerMode.rawValue(SCContentSharingPickerMode)", "UInt", "{ $0.rawValue } as @Sendable (SCContentSharingPickerMode) -> UInt", { $0.rawValue } as @Sendable (SCContentSharingPickerMode) -> UInt)
        добавить("ScreenCaptureKit.SCFrameStatus.rawValue(SCFrameStatus)", "Int", "{ $0.rawValue } as @Sendable (SCFrameStatus) -> Int", { $0.rawValue } as @Sendable (SCFrameStatus) -> Int)
        добавить("ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawValue(SCPresenterOverlayAlertSetting)", "Int", "{ $0.rawValue } as @Sendable (SCPresenterOverlayAlertSetting) -> Int", { $0.rawValue } as @Sendable (SCPresenterOverlayAlertSetting) -> Int)
        добавить("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawValue(SCScreenshotConfiguration.DisplayIntent)", "Int", "{ $0.rawValue } as @Sendable (SCScreenshotConfiguration.DisplayIntent) -> Int", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DisplayIntent) -> Int)
        добавить("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawValue(SCScreenshotConfiguration.DynamicRange)", "Int", "{ $0.rawValue } as @Sendable (SCScreenshotConfiguration.DynamicRange) -> Int", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DynamicRange) -> Int)
        добавить("ScreenCaptureKit.SCShareableContentStyle.rawValue(SCShareableContentStyle)", "Int", "{ $0.rawValue } as @Sendable (SCShareableContentStyle) -> Int", { $0.rawValue } as @Sendable (SCShareableContentStyle) -> Int)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.rawValue(SCStreamConfiguration.Preset)", "Int", "{ $0.rawValue } as @Sendable (SCStreamConfiguration.Preset) -> Int", { $0.rawValue } as @Sendable (SCStreamConfiguration.Preset) -> Int)
        добавить("ScreenCaptureKit.SCStreamError.Code.rawValue(SCStreamError.Code)", "Int", "{ $0.rawValue } as @Sendable (SCStreamError.Code) -> Int", { $0.rawValue } as @Sendable (SCStreamError.Code) -> Int)
        добавить("ScreenCaptureKit.SCStreamFrameInfo.rawValue(SCStreamFrameInfo)", "String", "{ $0.rawValue } as @Sendable (SCStreamFrameInfo) -> String", { $0.rawValue } as @Sendable (SCStreamFrameInfo) -> String)
        добавить("ScreenCaptureKit.SCStreamOutputType.rawValue(SCStreamOutputType)", "Int", "{ $0.rawValue } as @Sendable (SCStreamOutputType) -> Int", { $0.rawValue } as @Sendable (SCStreamOutputType) -> Int)
    }
}
#endif
