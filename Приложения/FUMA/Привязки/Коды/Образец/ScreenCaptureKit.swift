// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ScreenCaptureKit

@MainActor func примерScreenCaptureKit(_ значения: inout [String: String]) {
    значения["ScreenCaptureKit.SCCaptureDynamicRange.init(rawValue:Int)"] = String(SCCaptureDynamicRange.SDR.rawValue as Int)
    значения["ScreenCaptureKit.SCCaptureResolutionType.init(rawValue:Int)"] = String(SCCaptureResolutionType.automatic.rawValue as Int)
    значения["ScreenCaptureKit.SCContentSharingPickerMode.init(rawValue:UInt)"] = String(SCContentSharingPickerMode.multipleApplications.rawValue as UInt)
    значения["ScreenCaptureKit.SCFrameStatus.init(rawValue:Int)"] = String(SCFrameStatus.blank.rawValue as Int)
    значения["ScreenCaptureKit.SCPresenterOverlayAlertSetting.init(rawValue:Int)"] = String(SCPresenterOverlayAlertSetting.always.rawValue as Int)
    значения["ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.init(rawValue:Int)"] = String(SCScreenshotConfiguration.DisplayIntent.canonical.rawValue as Int)
    значения["ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.init(rawValue:Int)"] = String(SCScreenshotConfiguration.DynamicRange.bothSDRAndHDR.rawValue as Int)
    значения["ScreenCaptureKit.SCShareableContentStyle.init(rawValue:Int)"] = String(SCShareableContentStyle.application.rawValue as Int)
    значения["ScreenCaptureKit.SCStreamConfiguration.Preset.init(rawValue:Int)"] = String(SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10.rawValue as Int)
    значения["ScreenCaptureKit.SCStreamError.Code.init(rawValue:Int)"] = String(SCStreamError.Code.attemptToConfigState.rawValue as Int)
    значения["ScreenCaptureKit.SCStreamFrameInfo.init(rawValue:String)"] = String(SCStreamFrameInfo.boundingRect.rawValue as String)
    значения["ScreenCaptureKit.SCStreamOutputType.init(rawValue:Int)"] = String(SCStreamOutputType.audio.rawValue as Int)
}
