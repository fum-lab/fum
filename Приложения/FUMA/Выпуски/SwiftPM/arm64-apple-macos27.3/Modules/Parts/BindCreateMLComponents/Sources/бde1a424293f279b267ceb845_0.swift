// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import CoreML
import CreateMLComponents
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бde1a424293f279b267ceb845_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.MLModelImageFeatureExtractor.init(model:CoreML.MLModel,inputName:String,outputName:String,context:CoreImage.CIContext) throws", "MLModelImageFeatureExtractor", "{ try MLModelImageFeatureExtractor(model: $0, inputName: $1, outputName: $2, context: $3) } as @MainActor @Sendable (CoreML.MLModel, String, String, CoreImage.CIContext) throws -> MLModelImageFeatureExtractor", { try MLModelImageFeatureExtractor(model: $0, inputName: $1, outputName: $2, context: $3) } as @MainActor @Sendable (CoreML.MLModel, String, String, CoreImage.CIContext) throws -> MLModelImageFeatureExtractor, зависимости: ["CoreImage", "CoreML"], главныйАктор: true)
    }
}
#endif
