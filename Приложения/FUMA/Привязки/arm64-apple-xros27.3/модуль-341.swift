// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication
import Security

extension КаталогAPI {
    mutating func модуль341() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("LocalAuthentication.LAContext.evaluateAccessControl(LAContext,Security.SecAccessControl,LAAccessControlOperation,String) async throws", "Bool", "{ try await $0.evaluateAccessControl($1, operation: $2, localizedReason: $3) } as @MainActor @Sendable (LAContext, Security.SecAccessControl, LAAccessControlOperation, String) async throws -> Bool", { try await $0.evaluateAccessControl($1, operation: $2, localizedReason: $3) } as @MainActor @Sendable (LAContext, Security.SecAccessControl, LAAccessControlOperation, String) async throws -> Bool, зависимости: ["Security"], главныйАктор: true)
    }
}
