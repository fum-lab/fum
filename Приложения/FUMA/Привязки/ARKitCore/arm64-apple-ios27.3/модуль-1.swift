// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKitCore
import AVFoundation
import Foundation

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKitCore.ARConfiguration.VideoFormat.defaultPhotoSettings(ARConfiguration.VideoFormat)", "AVFoundation.AVCapturePhotoSettings", "{ $0.defaultPhotoSettings } as @MainActor @Sendable (ARConfiguration.VideoFormat) -> AVFoundation.AVCapturePhotoSettings", { $0.defaultPhotoSettings } as @MainActor @Sendable (ARConfiguration.VideoFormat) -> AVFoundation.AVCapturePhotoSettings, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("ARKitCore.ARConfiguration.configurableCaptureDeviceForPrimaryCamera()", "AVFoundation.AVCaptureDevice?", "{ ARConfiguration.configurableCaptureDeviceForPrimaryCamera } as @MainActor @Sendable () -> AVFoundation.AVCaptureDevice?", { ARConfiguration.configurableCaptureDeviceForPrimaryCamera } as @MainActor @Sendable () -> AVFoundation.AVCaptureDevice?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("ARKitCore.ARFrame.capturedDepthData(ARFrame)", "AVFoundation.AVDepthData?", "{ $0.capturedDepthData } as @MainActor @Sendable (ARFrame) -> AVFoundation.AVDepthData?", { $0.capturedDepthData } as @MainActor @Sendable (ARFrame) -> AVFoundation.AVDepthData?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("ARKitCore.ARFrame.metadataObjects(ARFrame)", "[AVFoundation.AVMetadataObject]", "{ $0.metadataObjects } as @MainActor @Sendable (ARFrame) -> [AVFoundation.AVMetadataObject]", { $0.metadataObjects } as @MainActor @Sendable (ARFrame) -> [AVFoundation.AVMetadataObject], зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьОжидание("ARKitCore.ARSession.captureHighResolutionFrame(ARSession,AVFoundation.AVCapturePhotoSettings?) async throws", "ARFrame", "{ try await $0.captureHighResolutionFrame(using: $1) } as @MainActor @Sendable (ARSession, AVFoundation.AVCapturePhotoSettings?) async throws -> ARFrame", { try await $0.captureHighResolutionFrame(using: $1) } as @MainActor @Sendable (ARSession, AVFoundation.AVCapturePhotoSettings?) async throws -> ARFrame, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
