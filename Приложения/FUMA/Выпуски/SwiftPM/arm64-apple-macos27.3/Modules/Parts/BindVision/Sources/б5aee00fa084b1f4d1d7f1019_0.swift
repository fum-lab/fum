// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import Vision

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5aee00fa084b1f4d1d7f1019_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.ContoursObservation.Contour.normalizedPath(ContoursObservation.Contour)", "CoreGraphics.CGPath", "{ $0.normalizedPath } as @MainActor @Sendable (ContoursObservation.Contour) -> CoreGraphics.CGPath", { $0.normalizedPath } as @MainActor @Sendable (ContoursObservation.Contour) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Vision.ContoursObservation.normalizedPath(ContoursObservation)", "CoreGraphics.CGPath", "{ $0.normalizedPath } as @MainActor @Sendable (ContoursObservation) -> CoreGraphics.CGPath", { $0.normalizedPath } as @MainActor @Sendable (ContoursObservation) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Vision.PixelBufferObservation.cgImage(PixelBufferObservation) throws", "CoreGraphics.CGImage", "{ try $0.cgImage } as @Sendable (PixelBufferObservation) throws -> CoreGraphics.CGImage", { try $0.cgImage } as @Sendable (PixelBufferObservation) throws -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"])
        добавить("Vision.VNContour.normalizedPath(VNContour)", "CoreGraphics.CGPath", "{ $0.normalizedPath } as @MainActor @Sendable (VNContour) -> CoreGraphics.CGPath", { $0.normalizedPath } as @MainActor @Sendable (VNContour) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Vision.VNContoursObservation.normalizedPath(VNContoursObservation)", "CoreGraphics.CGPath", "{ $0.normalizedPath } as @MainActor @Sendable (VNContoursObservation) -> CoreGraphics.CGPath", { $0.normalizedPath } as @MainActor @Sendable (VNContoursObservation) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("Vision.VNSequenceRequestHandler.perform(VNSequenceRequestHandler,[VNRequest],CoreGraphics.CGImage) throws", "Void", "{ try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreGraphics.CGImage) throws -> Void", { try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreGraphics.CGImage) throws -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
