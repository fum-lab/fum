// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import Vision

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc6f705cb4e71fdbaf380da63_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.VNSequenceRequestHandler.perform(VNSequenceRequestHandler,[VNRequest],CoreMedia.CMSampleBuffer) throws", "Void", "{ try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreMedia.CMSampleBuffer) throws -> Void", { try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreMedia.CMSampleBuffer) throws -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
