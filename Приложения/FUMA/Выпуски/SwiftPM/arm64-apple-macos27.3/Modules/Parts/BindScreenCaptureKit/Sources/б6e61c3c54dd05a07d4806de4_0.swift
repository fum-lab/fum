// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6e61c3c54dd05a07d4806de4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ScreenCaptureKit.SCScreenshotManager.captureSampleBuffer(contentFilter:SCContentFilter,configuration:SCStreamConfiguration) async throws", "CoreMedia.CMSampleBuffer", "{ try await SCScreenshotManager.captureSampleBuffer(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreMedia.CMSampleBuffer", { try await SCScreenshotManager.captureSampleBuffer(contentFilter: $0, configuration: $1) } as @MainActor @Sendable (SCContentFilter, SCStreamConfiguration) async throws -> CoreMedia.CMSampleBuffer, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
