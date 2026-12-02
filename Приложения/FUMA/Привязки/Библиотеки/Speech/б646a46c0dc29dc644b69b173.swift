// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Speech

extension КаталогAPI {
    mutating func б646a46c0dc29dc644b69b173() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.CaptureInputSequenceProvider.captureSession(CaptureInputSequenceProvider)", "AVFoundation.AVCaptureSession", "{ $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession", { $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
