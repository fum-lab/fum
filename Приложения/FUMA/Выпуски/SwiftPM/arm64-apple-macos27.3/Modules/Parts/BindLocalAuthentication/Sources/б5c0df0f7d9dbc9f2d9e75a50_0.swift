// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5c0df0f7d9dbc9f2d9e75a50_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("LocalAuthentication.LAContext.evaluateAccessControl(LAContext,Security.SecAccessControl,LAAccessControlOperation,String) async throws", "Bool", "{ try await $0.evaluateAccessControl($1, operation: $2, localizedReason: $3) } as @MainActor @Sendable (LAContext, Security.SecAccessControl, LAAccessControlOperation, String) async throws -> Bool", { try await $0.evaluateAccessControl($1, operation: $2, localizedReason: $3) } as @MainActor @Sendable (LAContext, Security.SecAccessControl, LAAccessControlOperation, String) async throws -> Bool, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
