// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Speech

extension КаталогAPI {
    mutating func модуль396() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.CaptureInputSequenceProvider.captureAudioDataOutput(CaptureInputSequenceProvider)", "AVFoundation.AVCaptureAudioDataOutput", "{ $0.captureAudioDataOutput } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureAudioDataOutput", { $0.captureAudioDataOutput } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureAudioDataOutput, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("Speech.CaptureInputSequenceProvider.captureSession(CaptureInputSequenceProvider)", "AVFoundation.AVCaptureSession", "{ $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession", { $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
