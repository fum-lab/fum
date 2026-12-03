// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CreateMLComponents
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б99bfdcc2630ca40b792c4d0b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.VideoReader.CameraAsyncBuffers.captureSession(VideoReader.CameraAsyncBuffers)", "AVFoundation.AVCaptureSession", "{ $0.captureSession } as @MainActor @Sendable (VideoReader.CameraAsyncBuffers) -> AVFoundation.AVCaptureSession", { $0.captureSession } as @MainActor @Sendable (VideoReader.CameraAsyncBuffers) -> AVFoundation.AVCaptureSession, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
