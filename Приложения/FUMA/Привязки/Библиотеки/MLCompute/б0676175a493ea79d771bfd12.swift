// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MLCompute

extension КаталогAPI {
    mutating func б0676175a493ea79d771bfd12() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MLCompute.MLCRMSPropOptimizer.alpha(MLCRMSPropOptimizer)", "Float", "{ $0.alpha } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float", { $0.alpha } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float, главныйАктор: true)
        добавить("MLCompute.MLCRMSPropOptimizer.epsilon(MLCRMSPropOptimizer)", "Float", "{ $0.epsilon } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float", { $0.epsilon } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float, главныйАктор: true)
        добавить("MLCompute.MLCRMSPropOptimizer.isCentered(MLCRMSPropOptimizer)", "Bool", "{ $0.isCentered } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Bool", { $0.isCentered } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Bool, главныйАктор: true)
        добавить("MLCompute.MLCRMSPropOptimizer.momentumScale(MLCRMSPropOptimizer)", "Float", "{ $0.momentumScale } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float", { $0.momentumScale } as @MainActor @Sendable (MLCRMSPropOptimizer) -> Float, главныйАктор: true)
    }
}
