// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CreateMLComponents
import Foundation

extension КаталогAPI {
    mutating func модуль220() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.VideoReader.CameraAsyncBuffers.captureSession(VideoReader.CameraAsyncBuffers)", "AVFoundation.AVCaptureSession", "{ $0.captureSession } as @MainActor @Sendable (VideoReader.CameraAsyncBuffers) -> AVFoundation.AVCaptureSession", { $0.captureSession } as @MainActor @Sendable (VideoReader.CameraAsyncBuffers) -> AVFoundation.AVCaptureSession, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
