// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreGraphics
import Foundation

extension КаталогAPI {
    mutating func б2a33fe360b5beed58a0a7a42() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCapturePhoto.cgImageRepresentation(AVCapturePhoto)", "CoreGraphics.CGImage?", "{ $0.cgImageRepresentation() } as @MainActor @Sendable (AVCapturePhoto) -> CoreGraphics.CGImage?", { $0.cgImageRepresentation() } as @MainActor @Sendable (AVCapturePhoto) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
