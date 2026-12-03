// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc22f232bf3aa3eb404e5a964_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("AuthenticationServices.CredentialDataManager.reportAllAcceptedPublicKeyCredentials(CredentialDataManager,String,Foundation.Data,[Foundation.Data]) async throws", "Void", "{ try await $0.reportAllAcceptedPublicKeyCredentials(relyingPartyIdentifier: $1, userHandle: $2, acceptedCredentialIDs: $3) } as @Sendable (CredentialDataManager, String, Foundation.Data, [Foundation.Data]) async throws -> Void", { try await $0.reportAllAcceptedPublicKeyCredentials(relyingPartyIdentifier: $1, userHandle: $2, acceptedCredentialIDs: $3) } as @Sendable (CredentialDataManager, String, Foundation.Data, [Foundation.Data]) async throws -> Void, зависимости: ["SwiftUI"])
        добавитьОжидание("AuthenticationServices.CredentialDataManager.reportPublicKeyCredentialUpdate(CredentialDataManager,String,Foundation.Data,String) async throws", "Void", "{ try await $0.reportPublicKeyCredentialUpdate(relyingPartyIdentifier: $1, userHandle: $2, newName: $3) } as @Sendable (CredentialDataManager, String, Foundation.Data, String) async throws -> Void", { try await $0.reportPublicKeyCredentialUpdate(relyingPartyIdentifier: $1, userHandle: $2, newName: $3) } as @Sendable (CredentialDataManager, String, Foundation.Data, String) async throws -> Void, зависимости: ["SwiftUI"])
        добавитьОжидание("AuthenticationServices.CredentialDataManager.reportUnknownPublicKeyCredential(CredentialDataManager,String,Foundation.Data) async throws", "Void", "{ try await $0.reportUnknownPublicKeyCredential(relyingPartyIdentifier: $1, credentialID: $2) } as @Sendable (CredentialDataManager, String, Foundation.Data) async throws -> Void", { try await $0.reportUnknownPublicKeyCredential(relyingPartyIdentifier: $1, credentialID: $2) } as @Sendable (CredentialDataManager, String, Foundation.Data) async throws -> Void, зависимости: ["SwiftUI"])
        добавитьОжидание("AuthenticationServices.CredentialDataManager.reportUnusedPasswordCredential(CredentialDataManager,String,String) async throws", "Void", "{ try await $0.reportUnusedPasswordCredential(domain: $1, userName: $2) } as @Sendable (CredentialDataManager, String, String) async throws -> Void", { try await $0.reportUnusedPasswordCredential(domain: $1, userName: $2) } as @Sendable (CredentialDataManager, String, String) async throws -> Void, зависимости: ["SwiftUI"])
    }
}
#endif
