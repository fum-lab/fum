// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation
import Security

@MainActor func примерSecurity(_ значения: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    let _: UInt.Type = CoreFoundation.CFOptionFlags.self
    let _: UInt16.Type = uint16.self
    значения["Security.AuthorizationFlags.init(rawValue:UInt32)"] = String(AuthorizationFlags.destroyRights.rawValue as UInt32)
    значения["Security.CE_DataType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CE_DataType(rawValue: n).rawValue }
    значения["Security.CE_GeneralNameType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CE_GeneralNameType(rawValue: n).rawValue }
    значения["Security.CMSCertificateChainMode.init(rawValue:UInt32)"] = String(CMSCertificateChainMode.chain.rawValue as UInt32)
    значения["Security.CMSSignedAttributes.init(rawValue:UInt32)"] = String(CMSSignedAttributes.attrAppleCodesigningHashAgility.rawValue as UInt32)
    значения["Security.CMSSignerStatus.init(rawValue:UInt32)"] = String(CMSSignerStatus.invalidCert.rawValue as UInt32)
    значения["Security.SSLAuthenticate.init(rawValue:Int32)"] = String(SSLAuthenticate.alwaysAuthenticate.rawValue as Int32)
    значения["Security.SSLCiphersuiteGroup.init(rawValue:Int32)"] = String(SSLCiphersuiteGroup.ATS.rawValue as Int32)
    значения["Security.SSLClientCertificateState.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLClientCertificateState(rawValue: n)?.rawValue }
    значения["Security.SSLConnectionType.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLConnectionType(rawValue: n)?.rawValue }
    значения["Security.SSLProtocol.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLProtocol(rawValue: n)?.rawValue }
    значения["Security.SSLProtocolSide.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLProtocolSide(rawValue: n)?.rawValue }
    значения["Security.SSLSessionOption.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLSessionOption(rawValue: n)?.rawValue }
    значения["Security.SSLSessionState.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in SSLSessionState(rawValue: n)?.rawValue }
    значения["Security.SecAccessControlCreateFlags.init(rawValue:CoreFoundation.CFOptionFlags)"] = String(SecAccessControlCreateFlags.and.rawValue as UInt)
    значения["Security.SecCSDigestAlgorithm.init(rawValue:UInt32)"] = String(SecCSDigestAlgorithm.codeSignatureHashSHA1.rawValue as UInt32)
    значения["Security.SecCSFlags.init(rawValue:UInt32)"] = String(SecCSFlags.applyEmbeddedPolicy.rawValue as UInt32)
    значения["Security.SecCodeSignatureFlags.init(rawValue:UInt32)"] = String(SecCodeSignatureFlags.adhoc.rawValue as UInt32)
    значения["Security.SecCodeStatus.init(rawValue:UInt32)"] = String(SecCodeStatus.debugged.rawValue as UInt32)
    значения["Security.SecExternalFormat.init(rawValue:UInt32)"] = String(SecExternalFormat.formatBSAFE.rawValue as UInt32)
    значения["Security.SecExternalItemType.init(rawValue:UInt32)"] = String(SecExternalItemType.itemTypeAggregate.rawValue as UInt32)
    значения["Security.SecItemImportExportFlags.init(rawValue:UInt32)"] = String(SecItemImportExportFlags.pemArmour.rawValue as UInt32)
    значения["Security.SecKeyImportExportFlags.init(rawValue:UInt32)"] = String(SecKeyImportExportFlags.importOnlyOne.rawValue as UInt32)
    значения["Security.SecKeyOperationType.init(rawValue:CoreFoundation.CFIndex)"] = String(SecKeyOperationType.decrypt.rawValue as Int)
    значения["Security.SecKeyUsage.init(rawValue:UInt32)"] = String(SecKeyUsage.all.rawValue as UInt32)
    значения["Security.SecKeychainEvent.init(rawValue:UInt32)"] = String(SecKeychainEvent.addEvent.rawValue as UInt32)
    значения["Security.SecKeychainEventMask.init(rawValue:UInt32)"] = String(SecKeychainEventMask.addEventMask.rawValue as UInt32)
    значения["Security.SecKeychainPromptSelector.init(rawValue:uint16)"] = String(SecKeychainPromptSelector.invalid.rawValue as UInt16)
    значения["Security.SecPreferencesDomain.init(rawValue:Int32)"] = String(SecPreferencesDomain.common.rawValue as Int32)
    значения["Security.SecQWACTLSBindingError.init(rawValue:CoreFoundation.CFIndex)"] = String(SecQWACTLSBindingError.certificate.rawValue as Int)
    значения["Security.SecRequirementType.init(rawValue:UInt32)"] = String(SecRequirementType.designatedRequirementType.rawValue as UInt32)
    значения["Security.SecTrustOptionFlags.init(rawValue:UInt32)"] = String(SecTrustOptionFlags.allowExpired.rawValue as UInt32)
    значения["Security.SecTrustResultType.init(rawValue:UInt32)"] = String(SecTrustResultType.deny.rawValue as UInt32)
    значения["Security.SecTrustSettingsDomain.init(rawValue:UInt32)"] = String(SecTrustSettingsDomain.admin.rawValue as UInt32)
    значения["Security.SecTrustSettingsKeyUsage.init(rawValue:UInt32)"] = String(SecTrustSettingsKeyUsage.useAny.rawValue as UInt32)
    значения["Security.SecTrustSettingsResult.init(rawValue:UInt32)"] = String(SecTrustSettingsResult.deny.rawValue as UInt32)
    значения["Security.SessionAttributeBits.init(rawValue:UInt32)"] = String(SessionAttributeBits.sessionHasGraphicAccess.rawValue as UInt32)
    значения["Security.SessionCreationFlags.init(rawValue:UInt32)"] = String(SessionCreationFlags.sessionKeepCurrentBootstrap.rawValue as UInt32)
    значения["Security.cssm_appledl_open_parameters_mask.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in cssm_appledl_open_parameters_mask(rawValue: n).rawValue }
    значения["Security.extension_data_format.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in extension_data_format(rawValue: n).rawValue }
    значения["Security.tls_ciphersuite_group_t.init(rawValue:UInt16)"] = String(tls_ciphersuite_group_t.ats.rawValue as UInt16)
    значения["Security.tls_ciphersuite_t.init(rawValue:UInt16)"] = String(tls_ciphersuite_t.AES_128_GCM_SHA256.rawValue as UInt16)
    значения["Security.tls_protocol_version_t.init(rawValue:UInt16)"] = String(tls_protocol_version_t.DTLSv12.rawValue as UInt16)
}
