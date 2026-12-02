// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreGraphics
import Foundation

extension КаталогAPI {
    mutating func бf15c5697414ae2190fd82f54() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureScreenInput.init(displayID:CoreGraphics.CGDirectDisplayID)", "AVCaptureScreenInput?", "{ AVCaptureScreenInput(displayID: $0) } as @MainActor @Sendable (CoreGraphics.CGDirectDisplayID) -> AVCaptureScreenInput?", { AVCaptureScreenInput(displayID: $0) } as @MainActor @Sendable (CoreGraphics.CGDirectDisplayID) -> AVCaptureScreenInput?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
