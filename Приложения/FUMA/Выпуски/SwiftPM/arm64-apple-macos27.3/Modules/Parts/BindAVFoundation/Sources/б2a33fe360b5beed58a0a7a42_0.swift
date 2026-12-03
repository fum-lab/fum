// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2a33fe360b5beed58a0a7a42_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCapturePhoto.cgImageRepresentation(AVCapturePhoto)", "CoreGraphics.CGImage?", "{ $0.cgImageRepresentation() } as @MainActor @Sendable (AVCapturePhoto) -> CoreGraphics.CGImage?", { $0.cgImageRepresentation() } as @MainActor @Sendable (AVCapturePhoto) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
