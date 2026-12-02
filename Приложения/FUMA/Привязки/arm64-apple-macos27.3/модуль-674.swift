// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func модуль674() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ScreenCaptureKit.SCScreenshotManager.captureSampleBuffer(contentFilter:SCContentFilter,configuration:SCStreamConfiguration) async throws", "CoreMedia.CMSampleBuffer", "{ try await SCScreenshotManager.captureSampleBuffer(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreMedia.CMSampleBuffer", { try await SCScreenshotManager.captureSampleBuffer(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreMedia.CMSampleBuffer, зависимости: ["CoreMedia"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCStream.synchronizationClock(SCStream)", "CoreMedia.CMClock?", "{ $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?", { $0.synchronizationClock } as @MainActor @Sendable (SCStream) -> CoreMedia.CMClock?, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
