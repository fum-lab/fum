// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б68ea0e2e3daedce5f933c1b2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCDisplay.displayID(SCDisplay)", "CoreGraphics.CGDirectDisplayID", "{ $0.displayID } as @MainActor @Sendable (SCDisplay) -> CoreGraphics.CGDirectDisplayID", { $0.displayID } as @MainActor @Sendable (SCDisplay) -> CoreGraphics.CGDirectDisplayID, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьОжидание("ScreenCaptureKit.SCScreenshotManager.captureImage(contentFilter:SCContentFilter,configuration:SCStreamConfiguration) async throws", "CoreGraphics.CGImage", "{ try await SCScreenshotManager.captureImage(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreGraphics.CGImage", { try await SCScreenshotManager.captureImage(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьОжидание("ScreenCaptureKit.SCScreenshotManager.captureImage(in:CGRect) async throws", "CoreGraphics.CGImage", "{ try await SCScreenshotManager.captureImage(in: $0) } as @Sendable (CGRect) async throws -> CoreGraphics.CGImage", { try await SCScreenshotManager.captureImage(in: $0) } as @Sendable (CGRect) async throws -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"])
        добавить("ScreenCaptureKit.SCScreenshotOutput.hdrImage(SCScreenshotOutput)", "CoreGraphics.CGImage?", "{ $0.hdrImage } as @MainActor @Sendable (SCScreenshotOutput) -> CoreGraphics.CGImage?", { $0.hdrImage } as @MainActor @Sendable (SCScreenshotOutput) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCScreenshotOutput.hdrImage(SCScreenshotOutput,CoreGraphics.CGImage?) set", "Void", "{ $0.hdrImage = $1 } as @MainActor @Sendable (inout SCScreenshotOutput, CoreGraphics.CGImage?) -> Void", { $0.hdrImage = $1 } as @MainActor @Sendable (inout SCScreenshotOutput, CoreGraphics.CGImage?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCScreenshotOutput.sdrImage(SCScreenshotOutput)", "CoreGraphics.CGImage?", "{ $0.sdrImage } as @MainActor @Sendable (SCScreenshotOutput) -> CoreGraphics.CGImage?", { $0.sdrImage } as @MainActor @Sendable (SCScreenshotOutput) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCScreenshotOutput.sdrImage(SCScreenshotOutput,CoreGraphics.CGImage?) set", "Void", "{ $0.sdrImage = $1 } as @MainActor @Sendable (inout SCScreenshotOutput, CoreGraphics.CGImage?) -> Void", { $0.sdrImage = $1 } as @MainActor @Sendable (inout SCScreenshotOutput, CoreGraphics.CGImage?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.backgroundColor(SCStreamConfiguration)", "CoreGraphics.CGColor", "{ $0.backgroundColor } as @MainActor @Sendable (SCStreamConfiguration) -> CoreGraphics.CGColor", { $0.backgroundColor } as @MainActor @Sendable (SCStreamConfiguration) -> CoreGraphics.CGColor, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.backgroundColor(SCStreamConfiguration,CoreGraphics.CGColor) set", "Void", "{ $0.backgroundColor = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreGraphics.CGColor) -> Void", { $0.backgroundColor = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreGraphics.CGColor) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCWindow.windowID(SCWindow)", "CoreGraphics.CGWindowID", "{ $0.windowID } as @MainActor @Sendable (SCWindow) -> CoreGraphics.CGWindowID", { $0.windowID } as @MainActor @Sendable (SCWindow) -> CoreGraphics.CGWindowID, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
