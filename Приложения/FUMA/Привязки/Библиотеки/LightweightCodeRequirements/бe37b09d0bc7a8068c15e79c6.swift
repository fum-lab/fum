// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import LightweightCodeRequirements

extension КаталогAPI {
    mutating func бe37b09d0bc7a8068c15e79c6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LightweightCodeRequirements.ValidationResult.requirementMatched(ValidationResult)", "Bool", "{ $0.requirementMatched } as @MainActor @Sendable (ValidationResult) -> Bool", { $0.requirementMatched } as @MainActor @Sendable (ValidationResult) -> Bool, главныйАктор: true)
        добавить("LightweightCodeRequirements.ValidationResult.signatureIsValid(ValidationResult)", "Bool", "{ $0.signatureIsValid } as @MainActor @Sendable (ValidationResult) -> Bool", { $0.signatureIsValid } as @MainActor @Sendable (ValidationResult) -> Bool, главныйАктор: true)
    }
}
