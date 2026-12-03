// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0b640a65977a2b609cc4d76c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLImageClassifier.prediction(MLImageClassifier,CoreGraphics.CGImage) throws", "String", "{ try $0.prediction(from: $1) } as @Sendable (MLImageClassifier, CoreGraphics.CGImage) throws -> String", { try $0.prediction(from: $1) } as @Sendable (MLImageClassifier, CoreGraphics.CGImage) throws -> String, зависимости: ["CoreGraphics"])
        добавить("CreateML.MLStyleTransfer.stylize(MLStyleTransfer,CoreGraphics.CGImage) throws", "CoreGraphics.CGImage?", "{ try $0.stylize(image: $1) } as @Sendable (MLStyleTransfer, CoreGraphics.CGImage) throws -> CoreGraphics.CGImage?", { try $0.stylize(image: $1) } as @Sendable (MLStyleTransfer, CoreGraphics.CGImage) throws -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"])
    }
}
#endif
