// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Security

@MainActor func примерSecurity(_ числа: inout [String: String]) {
    числа["Security.AuthorizationFlags.init(rawValue:UInt32)"] = String(AuthorizationFlags.destroyRights.rawValue as UInt32)
    числа["Security.CMSCertificateChainMode.init(rawValue:UInt32)"] = String(CMSCertificateChainMode.chain.rawValue as UInt32)
    числа["Security.CMSSignedAttributes.init(rawValue:UInt32)"] = String(CMSSignedAttributes.attrAppleCodesigningHashAgility.rawValue as UInt32)
    числа["Security.CMSSignerStatus.init(rawValue:UInt32)"] = String(CMSSignerStatus.invalidCert.rawValue as UInt32)
    числа["Security.SSLAuthenticate.init(rawValue:Int32)"] = String(SSLAuthenticate.alwaysAuthenticate.rawValue as Int32)
    числа["Security.SSLCiphersuiteGroup.init(rawValue:Int32)"] = String(SSLCiphersuiteGroup.ATS.rawValue as Int32)
    числа["Security.SSLClientCertificateState.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLClientCertificateState(rawValue: n)?.rawValue }
    числа["Security.SSLConnectionType.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLConnectionType(rawValue: n)?.rawValue }
    числа["Security.SSLProtocol.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLProtocol(rawValue: n)?.rawValue }
    числа["Security.SSLProtocolSide.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLProtocolSide(rawValue: n)?.rawValue }
    числа["Security.SSLSessionOption.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLSessionOption(rawValue: n)?.rawValue }
    числа["Security.SSLSessionState.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLSessionState(rawValue: n)?.rawValue }
    числа["Security.SecCSDigestAlgorithm.init(rawValue:UInt32)"] = String(SecCSDigestAlgorithm.codeSignatureHashSHA1.rawValue as UInt32)
    числа["Security.SecCSFlags.init(rawValue:UInt32)"] = String(SecCSFlags.applyEmbeddedPolicy.rawValue as UInt32)
    числа["Security.SecCodeSignatureFlags.init(rawValue:UInt32)"] = String(SecCodeSignatureFlags.adhoc.rawValue as UInt32)
    числа["Security.SecCodeStatus.init(rawValue:UInt32)"] = String(SecCodeStatus.debugged.rawValue as UInt32)
    числа["Security.SecExternalFormat.init(rawValue:UInt32)"] = String(SecExternalFormat.formatBSAFE.rawValue as UInt32)
    числа["Security.SecExternalItemType.init(rawValue:UInt32)"] = String(SecExternalItemType.itemTypeAggregate.rawValue as UInt32)
    числа["Security.SecItemImportExportFlags.init(rawValue:UInt32)"] = String(SecItemImportExportFlags.pemArmour.rawValue as UInt32)
    числа["Security.SecKeyImportExportFlags.init(rawValue:UInt32)"] = String(SecKeyImportExportFlags.importOnlyOne.rawValue as UInt32)
    числа["Security.SecKeyUsage.init(rawValue:UInt32)"] = String(SecKeyUsage.all.rawValue as UInt32)
    числа["Security.SecKeychainEvent.init(rawValue:UInt32)"] = String(SecKeychainEvent.addEvent.rawValue as UInt32)
    числа["Security.SecKeychainEventMask.init(rawValue:UInt32)"] = String(SecKeychainEventMask.addEventMask.rawValue as UInt32)
    числа["Security.SecPreferencesDomain.init(rawValue:Int32)"] = String(SecPreferencesDomain.common.rawValue as Int32)
    числа["Security.SecRequirementType.init(rawValue:UInt32)"] = String(SecRequirementType.designatedRequirementType.rawValue as UInt32)
    числа["Security.SecTrustOptionFlags.init(rawValue:UInt32)"] = String(SecTrustOptionFlags.allowExpired.rawValue as UInt32)
    числа["Security.SecTrustResultType.init(rawValue:UInt32)"] = String(SecTrustResultType.deny.rawValue as UInt32)
    числа["Security.SecTrustSettingsDomain.init(rawValue:UInt32)"] = String(SecTrustSettingsDomain.admin.rawValue as UInt32)
    числа["Security.SecTrustSettingsKeyUsage.init(rawValue:UInt32)"] = String(SecTrustSettingsKeyUsage.useAny.rawValue as UInt32)
    числа["Security.SecTrustSettingsResult.init(rawValue:UInt32)"] = String(SecTrustSettingsResult.deny.rawValue as UInt32)
    числа["Security.SessionAttributeBits.init(rawValue:UInt32)"] = String(SessionAttributeBits.sessionHasGraphicAccess.rawValue as UInt32)
    числа["Security.SessionCreationFlags.init(rawValue:UInt32)"] = String(SessionCreationFlags.sessionKeepCurrentBootstrap.rawValue as UInt32)
    числа["Security.tls_ciphersuite_group_t.init(rawValue:UInt16)"] = String(tls_ciphersuite_group_t.ats.rawValue as UInt16)
    числа["Security.tls_ciphersuite_t.init(rawValue:UInt16)"] = String(tls_ciphersuite_t.AES_128_GCM_SHA256.rawValue as UInt16)
    числа["Security.tls_protocol_version_t.init(rawValue:UInt16)"] = String(tls_protocol_version_t.DTLSv12.rawValue as UInt16)
}
