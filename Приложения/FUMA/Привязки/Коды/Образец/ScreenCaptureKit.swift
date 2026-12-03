// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ScreenCaptureKit

@MainActor func примерScreenCaptureKit(_ числа: inout [String: String]) {
    числа["ScreenCaptureKit.SCCaptureDynamicRange.init(rawValue:Int)"] = String(SCCaptureDynamicRange.SDR.rawValue as Int)
    числа["ScreenCaptureKit.SCCaptureResolutionType.init(rawValue:Int)"] = String(SCCaptureResolutionType.automatic.rawValue as Int)
    числа["ScreenCaptureKit.SCContentSharingPickerMode.init(rawValue:UInt)"] = String(SCContentSharingPickerMode.multipleApplications.rawValue as UInt)
    числа["ScreenCaptureKit.SCFrameStatus.init(rawValue:Int)"] = String(SCFrameStatus.blank.rawValue as Int)
    числа["ScreenCaptureKit.SCPresenterOverlayAlertSetting.init(rawValue:Int)"] = String(SCPresenterOverlayAlertSetting.always.rawValue as Int)
    числа["ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.init(rawValue:Int)"] = String(SCScreenshotConfiguration.DisplayIntent.canonical.rawValue as Int)
    числа["ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.init(rawValue:Int)"] = String(SCScreenshotConfiguration.DynamicRange.bothSDRAndHDR.rawValue as Int)
    числа["ScreenCaptureKit.SCShareableContentStyle.init(rawValue:Int)"] = String(SCShareableContentStyle.application.rawValue as Int)
    числа["ScreenCaptureKit.SCStreamConfiguration.Preset.init(rawValue:Int)"] = String(SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10.rawValue as Int)
    числа["ScreenCaptureKit.SCStreamError.Code.init(rawValue:Int)"] = String(SCStreamError.Code.attemptToConfigState.rawValue as Int)
    числа["ScreenCaptureKit.SCStreamOutputType.init(rawValue:Int)"] = String(SCStreamOutputType.audio.rawValue as Int)
}
