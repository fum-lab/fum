// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ScreenCaptureKit
@MainActor func часть15357(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureDynamicRange.SDR()", { SCCaptureDynamicRange.SDR } as @Sendable () -> SCCaptureDynamicRange)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureDynamicRange.SDR()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureDynamicRange.rawValue(SCCaptureDynamicRange)", { $0.rawValue } as @Sendable (SCCaptureDynamicRange) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureDynamicRange.rawValue(SCCaptureDynamicRange)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15360(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureDynamicRange.init(rawValue:Int)", { SCCaptureDynamicRange(rawValue: $0) } as @Sendable (Int) -> SCCaptureDynamicRange?)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureDynamicRange.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureDynamicRange.rawValue(SCCaptureDynamicRange)", { $0.rawValue } as @Sendable (SCCaptureDynamicRange) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureDynamicRange.rawValue(SCCaptureDynamicRange)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15363(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureResolutionType.automatic()", { SCCaptureResolutionType.automatic } as @Sendable () -> SCCaptureResolutionType)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureResolutionType.automatic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureResolutionType.rawValue(SCCaptureResolutionType)", { $0.rawValue } as @Sendable (SCCaptureResolutionType) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureResolutionType.rawValue(SCCaptureResolutionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15366(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureResolutionType.init(rawValue:Int)", { SCCaptureResolutionType(rawValue: $0) } as @Sendable (Int) -> SCCaptureResolutionType?)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureResolutionType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCCaptureResolutionType.rawValue(SCCaptureResolutionType)", { $0.rawValue } as @Sendable (SCCaptureResolutionType) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCCaptureResolutionType.rawValue(SCCaptureResolutionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15369(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCContentSharingPickerMode.multipleApplications()", { SCContentSharingPickerMode.multipleApplications } as @Sendable () -> SCContentSharingPickerMode)
    } else {
        try обработать("ScreenCaptureKit.SCContentSharingPickerMode.multipleApplications()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCContentSharingPickerMode.rawValue(SCContentSharingPickerMode)", { $0.rawValue } as @Sendable (SCContentSharingPickerMode) -> UInt)
    } else {
        try обработать("ScreenCaptureKit.SCContentSharingPickerMode.rawValue(SCContentSharingPickerMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15372(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCContentSharingPickerMode.init(rawValue:UInt)", { SCContentSharingPickerMode(rawValue: $0) } as @Sendable (UInt) -> SCContentSharingPickerMode)
    } else {
        try обработать("ScreenCaptureKit.SCContentSharingPickerMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCContentSharingPickerMode.rawValue(SCContentSharingPickerMode)", { $0.rawValue } as @Sendable (SCContentSharingPickerMode) -> UInt)
    } else {
        try обработать("ScreenCaptureKit.SCContentSharingPickerMode.rawValue(SCContentSharingPickerMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15375(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCFrameStatus.blank()", { SCFrameStatus.blank } as @Sendable () -> SCFrameStatus)
    } else {
        try обработать("ScreenCaptureKit.SCFrameStatus.blank()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCFrameStatus.rawValue(SCFrameStatus)", { $0.rawValue } as @Sendable (SCFrameStatus) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCFrameStatus.rawValue(SCFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15378(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCFrameStatus.init(rawValue:Int)", { SCFrameStatus(rawValue: $0) } as @Sendable (Int) -> SCFrameStatus?)
    } else {
        try обработать("ScreenCaptureKit.SCFrameStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCFrameStatus.rawValue(SCFrameStatus)", { $0.rawValue } as @Sendable (SCFrameStatus) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCFrameStatus.rawValue(SCFrameStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15381(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCPresenterOverlayAlertSetting.always()", { SCPresenterOverlayAlertSetting.always } as @Sendable () -> SCPresenterOverlayAlertSetting)
    } else {
        try обработать("ScreenCaptureKit.SCPresenterOverlayAlertSetting.always()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawValue(SCPresenterOverlayAlertSetting)", { $0.rawValue } as @Sendable (SCPresenterOverlayAlertSetting) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawValue(SCPresenterOverlayAlertSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15384(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCPresenterOverlayAlertSetting.init(rawValue:Int)", { SCPresenterOverlayAlertSetting(rawValue: $0) } as @Sendable (Int) -> SCPresenterOverlayAlertSetting?)
    } else {
        try обработать("ScreenCaptureKit.SCPresenterOverlayAlertSetting.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawValue(SCPresenterOverlayAlertSetting)", { $0.rawValue } as @Sendable (SCPresenterOverlayAlertSetting) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCPresenterOverlayAlertSetting.rawValue(SCPresenterOverlayAlertSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15387(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.canonical()", { SCScreenshotConfiguration.DisplayIntent.canonical } as @Sendable () -> SCScreenshotConfiguration.DisplayIntent)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.canonical()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawValue(SCScreenshotConfiguration.DisplayIntent)", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DisplayIntent) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawValue(SCScreenshotConfiguration.DisplayIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15390(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.init(rawValue:Int)", { SCScreenshotConfiguration.DisplayIntent(rawValue: $0) } as @Sendable (Int) -> SCScreenshotConfiguration.DisplayIntent?)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawValue(SCScreenshotConfiguration.DisplayIntent)", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DisplayIntent) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DisplayIntent.rawValue(SCScreenshotConfiguration.DisplayIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15393(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.bothSDRAndHDR()", { SCScreenshotConfiguration.DynamicRange.bothSDRAndHDR } as @Sendable () -> SCScreenshotConfiguration.DynamicRange)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.bothSDRAndHDR()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawValue(SCScreenshotConfiguration.DynamicRange)", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DynamicRange) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawValue(SCScreenshotConfiguration.DynamicRange)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15396(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.init(rawValue:Int)", { SCScreenshotConfiguration.DynamicRange(rawValue: $0) } as @Sendable (Int) -> SCScreenshotConfiguration.DynamicRange?)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawValue(SCScreenshotConfiguration.DynamicRange)", { $0.rawValue } as @Sendable (SCScreenshotConfiguration.DynamicRange) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCScreenshotConfiguration.DynamicRange.rawValue(SCScreenshotConfiguration.DynamicRange)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15399(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCShareableContentStyle.application()", { SCShareableContentStyle.application } as @Sendable () -> SCShareableContentStyle)
    } else {
        try обработать("ScreenCaptureKit.SCShareableContentStyle.application()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCShareableContentStyle.rawValue(SCShareableContentStyle)", { $0.rawValue } as @Sendable (SCShareableContentStyle) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCShareableContentStyle.rawValue(SCShareableContentStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15402(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCShareableContentStyle.init(rawValue:Int)", { SCShareableContentStyle(rawValue: $0) } as @Sendable (Int) -> SCShareableContentStyle?)
    } else {
        try обработать("ScreenCaptureKit.SCShareableContentStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCShareableContentStyle.rawValue(SCShareableContentStyle)", { $0.rawValue } as @Sendable (SCShareableContentStyle) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCShareableContentStyle.rawValue(SCShareableContentStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15405(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10()", { SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10 } as @Sendable () -> SCStreamConfiguration.Preset)
    } else {
        try обработать("ScreenCaptureKit.SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamConfiguration.Preset.rawValue(SCStreamConfiguration.Preset)", { $0.rawValue } as @Sendable (SCStreamConfiguration.Preset) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamConfiguration.Preset.rawValue(SCStreamConfiguration.Preset)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15408(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamConfiguration.Preset.init(rawValue:Int)", { SCStreamConfiguration.Preset(rawValue: $0) } as @Sendable (Int) -> SCStreamConfiguration.Preset?)
    } else {
        try обработать("ScreenCaptureKit.SCStreamConfiguration.Preset.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamConfiguration.Preset.rawValue(SCStreamConfiguration.Preset)", { $0.rawValue } as @Sendable (SCStreamConfiguration.Preset) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamConfiguration.Preset.rawValue(SCStreamConfiguration.Preset)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15411(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamError.Code.attemptToConfigState()", { SCStreamError.Code.attemptToConfigState } as @Sendable () -> SCStreamError.Code)
    } else {
        try обработать("ScreenCaptureKit.SCStreamError.Code.attemptToConfigState()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamError.Code.rawValue(SCStreamError.Code)", { $0.rawValue } as @Sendable (SCStreamError.Code) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamError.Code.rawValue(SCStreamError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15414(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamError.Code.init(rawValue:Int)", { SCStreamError.Code(rawValue: $0) } as @Sendable (Int) -> SCStreamError.Code?)
    } else {
        try обработать("ScreenCaptureKit.SCStreamError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamError.Code.rawValue(SCStreamError.Code)", { $0.rawValue } as @Sendable (SCStreamError.Code) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamError.Code.rawValue(SCStreamError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15417(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamOutputType.audio()", { SCStreamOutputType.audio } as @Sendable () -> SCStreamOutputType)
    } else {
        try обработать("ScreenCaptureKit.SCStreamOutputType.audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamOutputType.rawValue(SCStreamOutputType)", { $0.rawValue } as @Sendable (SCStreamOutputType) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamOutputType.rawValue(SCStreamOutputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15420(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamOutputType.init(rawValue:Int)", { SCStreamOutputType(rawValue: $0) } as @Sendable (Int) -> SCStreamOutputType?)
    } else {
        try обработать("ScreenCaptureKit.SCStreamOutputType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenCaptureKit.SCStreamOutputType.rawValue(SCStreamOutputType)", { $0.rawValue } as @Sendable (SCStreamOutputType) -> Int)
    } else {
        try обработать("ScreenCaptureKit.SCStreamOutputType.rawValue(SCStreamOutputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
