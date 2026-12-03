// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LightweightCodeRequirements
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б72230ffbfcb84a0af5a4170a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LightweightCodeRequirements.SecTaskValidateForRequirement(Security.SecTask,ProcessCodeRequirement) throws", "Bool", "LightweightCodeRequirements.SecTaskValidateForRequirement as @MainActor @Sendable (Security.SecTask, ProcessCodeRequirement) throws -> Bool", LightweightCodeRequirements.SecTaskValidateForRequirement as @MainActor @Sendable (Security.SecTask, ProcessCodeRequirement) throws -> Bool, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
