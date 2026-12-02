// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Foundation

extension КаталогAPI {
    mutating func бa07ae779546d2154c50bd8f8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureSynchronizedSampleBufferData.sampleBuffer(AVCaptureSynchronizedSampleBufferData)", "CoreMedia.CMSampleBuffer", "{ $0.sampleBuffer } as @MainActor @Sendable (AVCaptureSynchronizedSampleBufferData) -> CoreMedia.CMSampleBuffer", { $0.sampleBuffer } as @MainActor @Sendable (AVCaptureSynchronizedSampleBufferData) -> CoreMedia.CMSampleBuffer, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
