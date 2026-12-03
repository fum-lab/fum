// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7699976e175faa692b7e6745_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.!=(SCCaptureDynamicRange,SCCaptureDynamicRange)", "Bool", "{ $0 != $1 } as @Sendable (SCCaptureDynamicRange, SCCaptureDynamicRange) -> Bool", { $0 != $1 } as @Sendable (SCCaptureDynamicRange, SCCaptureDynamicRange) -> Bool)
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.SDR()", "SCCaptureDynamicRange", "{ SCCaptureDynamicRange.SDR } as @Sendable () -> SCCaptureDynamicRange", { SCCaptureDynamicRange.SDR } as @Sendable () -> SCCaptureDynamicRange)
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.hashValue(SCCaptureDynamicRange)", "Int", "{ $0.hashValue } as @Sendable (SCCaptureDynamicRange) -> Int", { $0.hashValue } as @Sendable (SCCaptureDynamicRange) -> Int)
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.hdrCanonicalDisplay()", "SCCaptureDynamicRange", "{ SCCaptureDynamicRange.hdrCanonicalDisplay } as @Sendable () -> SCCaptureDynamicRange", { SCCaptureDynamicRange.hdrCanonicalDisplay } as @Sendable () -> SCCaptureDynamicRange)
        добавить("ScreenCaptureKit.SCCaptureDynamicRange.init(rawValue:Int)", "SCCaptureDynamicRange?", "{ SCCaptureDynamicRange(rawValue: $0) } as @Sendable (Int) -> SCCaptureDynamicRange?", { SCCaptureDynamicRange(rawValue: $0) } as @Sendable (Int) -> SCCaptureDynamicRange?)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.!=(SCStreamConfiguration.Preset,SCStreamConfiguration.Preset)", "Bool", "{ $0 != $1 } as @Sendable (SCStreamConfiguration.Preset, SCStreamConfiguration.Preset) -> Bool", { $0 != $1 } as @Sendable (SCStreamConfiguration.Preset, SCStreamConfiguration.Preset) -> Bool)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10()", "SCStreamConfiguration.Preset", "{ SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10 } as @Sendable () -> SCStreamConfiguration.Preset", { SCStreamConfiguration.Preset.captureHDRRecordingPreservedSDRHDR10 } as @Sendable () -> SCStreamConfiguration.Preset)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.hashValue(SCStreamConfiguration.Preset)", "Int", "{ $0.hashValue } as @Sendable (SCStreamConfiguration.Preset) -> Int", { $0.hashValue } as @Sendable (SCStreamConfiguration.Preset) -> Int)
        добавить("ScreenCaptureKit.SCStreamConfiguration.Preset.init(rawValue:Int)", "SCStreamConfiguration.Preset?", "{ SCStreamConfiguration.Preset(rawValue: $0) } as @Sendable (Int) -> SCStreamConfiguration.Preset?", { SCStreamConfiguration.Preset(rawValue: $0) } as @Sendable (Int) -> SCStreamConfiguration.Preset?)
        добавить("ScreenCaptureKit.SCStreamConfiguration.captureDynamicRange(SCStreamConfiguration)", "SCCaptureDynamicRange", "{ $0.captureDynamicRange } as @MainActor @Sendable (SCStreamConfiguration) -> SCCaptureDynamicRange", { $0.captureDynamicRange } as @MainActor @Sendable (SCStreamConfiguration) -> SCCaptureDynamicRange, главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.captureDynamicRange(SCStreamConfiguration,SCCaptureDynamicRange) set", "Void", "{ $0.captureDynamicRange = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, SCCaptureDynamicRange) -> Void", { $0.captureDynamicRange = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, SCCaptureDynamicRange) -> Void, главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.init(preset:SCStreamConfiguration.Preset)", "SCStreamConfiguration", "{ SCStreamConfiguration(preset: $0) } as @MainActor @Sendable (SCStreamConfiguration.Preset) -> SCStreamConfiguration", { SCStreamConfiguration(preset: $0) } as @MainActor @Sendable (SCStreamConfiguration.Preset) -> SCStreamConfiguration, главныйАктор: true)
    }
}
#endif
