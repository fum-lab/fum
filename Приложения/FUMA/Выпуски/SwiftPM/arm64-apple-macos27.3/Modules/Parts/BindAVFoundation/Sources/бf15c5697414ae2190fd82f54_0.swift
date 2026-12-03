// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf15c5697414ae2190fd82f54_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureScreenInput.init(displayID:CoreGraphics.CGDirectDisplayID)", "AVCaptureScreenInput?", "{ AVCaptureScreenInput(displayID: $0) } as @MainActor @Sendable (CoreGraphics.CGDirectDisplayID) -> AVCaptureScreenInput?", { AVCaptureScreenInput(displayID: $0) } as @MainActor @Sendable (CoreGraphics.CGDirectDisplayID) -> AVCaptureScreenInput?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
