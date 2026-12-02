// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreML
import Foundation
import SoundAnalysis

extension КаталогAPI {
    mutating func б5ec78a06d08eb512cb647f64() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SoundAnalysis.SNClassifySoundRequest.init(mlModel:CoreML.MLModel) throws", "SNClassifySoundRequest", "{ try SNClassifySoundRequest(mlModel: $0) } as @MainActor @Sendable (CoreML.MLModel) throws -> SNClassifySoundRequest", { try SNClassifySoundRequest(mlModel: $0) } as @MainActor @Sendable (CoreML.MLModel) throws -> SNClassifySoundRequest, зависимости: ["CoreML"], главныйАктор: true)
    }
}
