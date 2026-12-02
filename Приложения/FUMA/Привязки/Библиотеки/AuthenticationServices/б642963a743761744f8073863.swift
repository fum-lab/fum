// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import Foundation

extension КаталогAPI {
    mutating func б642963a743761744f8073863() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("AuthenticationServices.ASCredentialProviderExtensionContext.completeRequest(ASCredentialProviderExtensionContext,String) async", "Bool", "{ await $0.completeRequest(withTextToInsert: $1) } as @MainActor @Sendable (ASCredentialProviderExtensionContext, String) async -> Bool", { await $0.completeRequest(withTextToInsert: $1) } as @MainActor @Sendable (ASCredentialProviderExtensionContext, String) async -> Bool, главныйАктор: true)
        добавить("AuthenticationServices.ASCredentialProviderViewController.prepareInterfaceForUserChoosingTextToInsert(ASCredentialProviderViewController)", "Void", "{ $0.prepareInterfaceForUserChoosingTextToInsert() } as @MainActor @Sendable (ASCredentialProviderViewController) -> Void", { $0.prepareInterfaceForUserChoosingTextToInsert() } as @MainActor @Sendable (ASCredentialProviderViewController) -> Void, главныйАктор: true)
    }
}
