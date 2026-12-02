// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import Vision

extension КаталогAPI {
    mutating func бc6f705cb4e71fdbaf380da63() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.VNSequenceRequestHandler.perform(VNSequenceRequestHandler,[VNRequest],CoreMedia.CMSampleBuffer) throws", "Void", "{ try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreMedia.CMSampleBuffer) throws -> Void", { try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreMedia.CMSampleBuffer) throws -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
