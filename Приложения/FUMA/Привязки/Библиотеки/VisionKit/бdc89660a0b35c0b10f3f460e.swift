// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Vision
import VisionKit

extension КаталогAPI {
    mutating func бdc89660a0b35c0b10f3f460e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisionKit.RecognizedItem.Barcode.observation(RecognizedItem.Barcode)", "Vision.VNBarcodeObservation", "{ $0.observation } as @MainActor @Sendable (RecognizedItem.Barcode) -> Vision.VNBarcodeObservation", { $0.observation } as @MainActor @Sendable (RecognizedItem.Barcode) -> Vision.VNBarcodeObservation, зависимости: ["Vision"], главныйАктор: true)
        добавить("VisionKit.RecognizedItem.Text.observation(RecognizedItem.Text)", "Vision.VNRecognizedTextObservation", "{ $0.observation } as @MainActor @Sendable (RecognizedItem.Text) -> Vision.VNRecognizedTextObservation", { $0.observation } as @MainActor @Sendable (RecognizedItem.Text) -> Vision.VNRecognizedTextObservation, зависимости: ["Vision"], главныйАктор: true)
    }
}
