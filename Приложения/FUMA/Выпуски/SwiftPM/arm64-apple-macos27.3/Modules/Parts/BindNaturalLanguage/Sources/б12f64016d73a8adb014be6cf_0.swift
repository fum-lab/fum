// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreML
import Foundation
import NaturalLanguage

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б12f64016d73a8adb014be6cf_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NaturalLanguage.NLModel.init(mlModel:CoreML.MLModel) throws", "NLModel", "{ try NLModel(mlModel: $0) } as @MainActor @Sendable (CoreML.MLModel) throws -> NLModel", { try NLModel(mlModel: $0) } as @MainActor @Sendable (CoreML.MLModel) throws -> NLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
#endif
