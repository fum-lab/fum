// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IdentityDocumentServices
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б65fdc6c6a2c3402e65121ba6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IdentityDocumentServices.ISO18013MobileDocumentRequest.RequestAuthentication.authenticationCertificateChain(ISO18013MobileDocumentRequest.RequestAuthentication)", "[Security.SecCertificate]", "{ $0.authenticationCertificateChain } as @Sendable (ISO18013MobileDocumentRequest.RequestAuthentication) -> [Security.SecCertificate]", { $0.authenticationCertificateChain } as @Sendable (ISO18013MobileDocumentRequest.RequestAuthentication) -> [Security.SecCertificate], зависимости: ["Security"])
        добавитьИзменение("IdentityDocumentServices.ISO18013MobileDocumentRequest.RequestAuthentication.authenticationCertificateChain(ISO18013MobileDocumentRequest.RequestAuthentication,[Security.SecCertificate]) set", "Void", "{ $0.authenticationCertificateChain = $1 } as @Sendable (inout ISO18013MobileDocumentRequest.RequestAuthentication, [Security.SecCertificate]) -> Void", { $0.authenticationCertificateChain = $1 } as @Sendable (inout ISO18013MobileDocumentRequest.RequestAuthentication, [Security.SecCertificate]) -> Void, зависимости: ["Security"])
        добавить("IdentityDocumentServices.ISO18013MobileDocumentRequest.RequestAuthentication.init(authenticationCertificateChain:[Security.SecCertificate])", "ISO18013MobileDocumentRequest.RequestAuthentication", "{ ISO18013MobileDocumentRequest.RequestAuthentication(authenticationCertificateChain: $0) } as @Sendable ([Security.SecCertificate]) -> ISO18013MobileDocumentRequest.RequestAuthentication", { ISO18013MobileDocumentRequest.RequestAuthentication(authenticationCertificateChain: $0) } as @Sendable ([Security.SecCertificate]) -> ISO18013MobileDocumentRequest.RequestAuthentication, зависимости: ["Security"])
        добавить("IdentityDocumentServices.OpenID4VPRequest.RequestAuthentication.certificateChain(OpenID4VPRequest.RequestAuthentication)", "[Security.SecCertificate]", "{ $0.certificateChain } as @Sendable (OpenID4VPRequest.RequestAuthentication) -> [Security.SecCertificate]", { $0.certificateChain } as @Sendable (OpenID4VPRequest.RequestAuthentication) -> [Security.SecCertificate], зависимости: ["Security"])
        добавитьИзменение("IdentityDocumentServices.OpenID4VPRequest.RequestAuthentication.certificateChain(OpenID4VPRequest.RequestAuthentication,[Security.SecCertificate]) set", "Void", "{ $0.certificateChain = $1 } as @Sendable (inout OpenID4VPRequest.RequestAuthentication, [Security.SecCertificate]) -> Void", { $0.certificateChain = $1 } as @Sendable (inout OpenID4VPRequest.RequestAuthentication, [Security.SecCertificate]) -> Void, зависимости: ["Security"])
        добавить("IdentityDocumentServices.OpenID4VPRequest.RequestAuthentication.init(prefix:OpenID4VPRequest.ClientIdentifierPrefix?,identifier:String,certificateChain:[Security.SecCertificate])", "OpenID4VPRequest.RequestAuthentication", "{ OpenID4VPRequest.RequestAuthentication(prefix: $0, identifier: $1, certificateChain: $2) } as @Sendable (OpenID4VPRequest.ClientIdentifierPrefix?, String, [Security.SecCertificate]) -> OpenID4VPRequest.RequestAuthentication", { OpenID4VPRequest.RequestAuthentication(prefix: $0, identifier: $1, certificateChain: $2) } as @Sendable (OpenID4VPRequest.ClientIdentifierPrefix?, String, [Security.SecCertificate]) -> OpenID4VPRequest.RequestAuthentication, зависимости: ["Security"])
    }
}
#endif
