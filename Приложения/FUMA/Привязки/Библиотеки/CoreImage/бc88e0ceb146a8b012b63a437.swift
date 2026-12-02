// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation

extension КаталогAPI {
    mutating func бc88e0ceb146a8b012b63a437() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIContext.inputImageMaximumSize(CIContext)", "CGSize", "{ $0.inputImageMaximumSize() } as @Sendable (CIContext) -> CGSize", { $0.inputImageMaximumSize() } as @Sendable (CIContext) -> CGSize)
        добавить("CoreImage.CIContext.outputImageMaximumSize(CIContext)", "CGSize", "{ $0.outputImageMaximumSize() } as @Sendable (CIContext) -> CGSize", { $0.outputImageMaximumSize() } as @Sendable (CIContext) -> CGSize)
    }
}
