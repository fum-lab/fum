// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б646a46c0dc29dc644b69b173_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.CaptureInputSequenceProvider.captureSession(CaptureInputSequenceProvider)", "AVFoundation.AVCaptureSession", "{ $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession", { $0.captureSession } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureSession, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
