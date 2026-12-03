// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IdentityDocumentServices

@MainActor func примерIdentityDocumentServices(_ значения: inout [String: String]) {
    значения["IdentityDocumentServices.DigitalCredentialsQuery.TrustedAuthoritiesQuery.AuthorityType.init(rawValue:String)"] = String(DigitalCredentialsQuery.TrustedAuthoritiesQuery.AuthorityType.authorityKeyIdentifier.rawValue as String)
    значения["IdentityDocumentServices.IdentityDocumentPresentmentError.Code.init(rawValue:Int)"] = String(IdentityDocumentPresentmentError.Code.cancelled.rawValue as Int)
    значения["IdentityDocumentServices.OpenID4VPExchangeProtocolIdentifier.init(rawValue:String)"] = String(OpenID4VPExchangeProtocolIdentifier.multisignedV1.rawValue as String)
    значения["IdentityDocumentServices.OpenID4VPRequest.ClientIdentifierPrefix.init(rawValue:String)"] = String(OpenID4VPRequest.ClientIdentifierPrefix.decentralizedIdentifier.rawValue as String)
}
