// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import Security

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSecurity() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Security.AuthorizationFlags.rawValue(AuthorizationFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AuthorizationFlags) -> UInt32", { $0.rawValue } as @Sendable (AuthorizationFlags) -> UInt32)
        добавить("Security.CMSCertificateChainMode.rawValue(CMSCertificateChainMode)", "UInt32", "{ $0.rawValue } as @Sendable (CMSCertificateChainMode) -> UInt32", { $0.rawValue } as @Sendable (CMSCertificateChainMode) -> UInt32)
        добавить("Security.CMSSignedAttributes.rawValue(CMSSignedAttributes)", "UInt32", "{ $0.rawValue } as @Sendable (CMSSignedAttributes) -> UInt32", { $0.rawValue } as @Sendable (CMSSignedAttributes) -> UInt32)
        добавить("Security.CMSSignerStatus.rawValue(CMSSignerStatus)", "UInt32", "{ $0.rawValue } as @Sendable (CMSSignerStatus) -> UInt32", { $0.rawValue } as @Sendable (CMSSignerStatus) -> UInt32)
        добавить("Security.SSLAuthenticate.rawValue(SSLAuthenticate)", "Int32", "{ $0.rawValue } as @Sendable (SSLAuthenticate) -> Int32", { $0.rawValue } as @Sendable (SSLAuthenticate) -> Int32)
        добавить("Security.SSLCiphersuiteGroup.rawValue(SSLCiphersuiteGroup)", "Int32", "{ $0.rawValue } as @Sendable (SSLCiphersuiteGroup) -> Int32", { $0.rawValue } as @Sendable (SSLCiphersuiteGroup) -> Int32)
        добавить("Security.SSLClientCertificateState.rawValue(SSLClientCertificateState)", "Int32", "{ $0.rawValue } as @Sendable (SSLClientCertificateState) -> Int32", { $0.rawValue } as @Sendable (SSLClientCertificateState) -> Int32)
        добавить("Security.SSLConnectionType.rawValue(SSLConnectionType)", "Int32", "{ $0.rawValue } as @Sendable (SSLConnectionType) -> Int32", { $0.rawValue } as @Sendable (SSLConnectionType) -> Int32)
        добавить("Security.SSLProtocol.rawValue(SSLProtocol)", "Int32", "{ $0.rawValue } as @Sendable (SSLProtocol) -> Int32", { $0.rawValue } as @Sendable (SSLProtocol) -> Int32)
        добавить("Security.SSLProtocolSide.rawValue(SSLProtocolSide)", "Int32", "{ $0.rawValue } as @Sendable (SSLProtocolSide) -> Int32", { $0.rawValue } as @Sendable (SSLProtocolSide) -> Int32)
        добавить("Security.SSLSessionOption.rawValue(SSLSessionOption)", "Int32", "{ $0.rawValue } as @Sendable (SSLSessionOption) -> Int32", { $0.rawValue } as @Sendable (SSLSessionOption) -> Int32)
        добавить("Security.SSLSessionState.rawValue(SSLSessionState)", "Int32", "{ $0.rawValue } as @Sendable (SSLSessionState) -> Int32", { $0.rawValue } as @Sendable (SSLSessionState) -> Int32)
        добавить("Security.SecAccessControlCreateFlags.rawValue(SecAccessControlCreateFlags)", "UInt", "{ $0.rawValue } as @Sendable (SecAccessControlCreateFlags) -> UInt", { $0.rawValue } as @Sendable (SecAccessControlCreateFlags) -> UInt)
        добавить("Security.SecCSDigestAlgorithm.rawValue(SecCSDigestAlgorithm)", "UInt32", "{ $0.rawValue } as @Sendable (SecCSDigestAlgorithm) -> UInt32", { $0.rawValue } as @Sendable (SecCSDigestAlgorithm) -> UInt32)
        добавить("Security.SecCSFlags.rawValue(SecCSFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SecCSFlags) -> UInt32", { $0.rawValue } as @Sendable (SecCSFlags) -> UInt32)
        добавить("Security.SecCodeSignatureFlags.rawValue(SecCodeSignatureFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SecCodeSignatureFlags) -> UInt32", { $0.rawValue } as @Sendable (SecCodeSignatureFlags) -> UInt32)
        добавить("Security.SecCodeStatus.rawValue(SecCodeStatus)", "UInt32", "{ $0.rawValue } as @Sendable (SecCodeStatus) -> UInt32", { $0.rawValue } as @Sendable (SecCodeStatus) -> UInt32)
        добавить("Security.SecExternalFormat.rawValue(SecExternalFormat)", "UInt32", "{ $0.rawValue } as @Sendable (SecExternalFormat) -> UInt32", { $0.rawValue } as @Sendable (SecExternalFormat) -> UInt32)
        добавить("Security.SecExternalItemType.rawValue(SecExternalItemType)", "UInt32", "{ $0.rawValue } as @Sendable (SecExternalItemType) -> UInt32", { $0.rawValue } as @Sendable (SecExternalItemType) -> UInt32)
        добавить("Security.SecItemImportExportFlags.rawValue(SecItemImportExportFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SecItemImportExportFlags) -> UInt32", { $0.rawValue } as @Sendable (SecItemImportExportFlags) -> UInt32)
        добавить("Security.SecKeyImportExportFlags.rawValue(SecKeyImportExportFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SecKeyImportExportFlags) -> UInt32", { $0.rawValue } as @Sendable (SecKeyImportExportFlags) -> UInt32)
        добавить("Security.SecKeyOperationType.rawValue(SecKeyOperationType)", "Int", "{ $0.rawValue } as @Sendable (SecKeyOperationType) -> Int", { $0.rawValue } as @Sendable (SecKeyOperationType) -> Int)
        добавить("Security.SecKeyUsage.rawValue(SecKeyUsage)", "UInt32", "{ $0.rawValue } as @Sendable (SecKeyUsage) -> UInt32", { $0.rawValue } as @Sendable (SecKeyUsage) -> UInt32)
        добавить("Security.SecKeychainEvent.rawValue(SecKeychainEvent)", "UInt32", "{ $0.rawValue } as @Sendable (SecKeychainEvent) -> UInt32", { $0.rawValue } as @Sendable (SecKeychainEvent) -> UInt32)
        добавить("Security.SecKeychainEventMask.rawValue(SecKeychainEventMask)", "UInt32", "{ $0.rawValue } as @Sendable (SecKeychainEventMask) -> UInt32", { $0.rawValue } as @Sendable (SecKeychainEventMask) -> UInt32)
        добавить("Security.SecKeychainPromptSelector.rawValue(SecKeychainPromptSelector)", "UInt16", "{ $0.rawValue } as @Sendable (SecKeychainPromptSelector) -> UInt16", { $0.rawValue } as @Sendable (SecKeychainPromptSelector) -> UInt16)
        добавить("Security.SecPreferencesDomain.rawValue(SecPreferencesDomain)", "Int32", "{ $0.rawValue } as @Sendable (SecPreferencesDomain) -> Int32", { $0.rawValue } as @Sendable (SecPreferencesDomain) -> Int32)
        добавить("Security.SecQWACTLSBindingError.rawValue(SecQWACTLSBindingError)", "Int", "{ $0.rawValue } as @Sendable (SecQWACTLSBindingError) -> Int", { $0.rawValue } as @Sendable (SecQWACTLSBindingError) -> Int)
        добавить("Security.SecRequirementType.rawValue(SecRequirementType)", "UInt32", "{ $0.rawValue } as @Sendable (SecRequirementType) -> UInt32", { $0.rawValue } as @Sendable (SecRequirementType) -> UInt32)
        добавить("Security.SecTrustOptionFlags.rawValue(SecTrustOptionFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SecTrustOptionFlags) -> UInt32", { $0.rawValue } as @Sendable (SecTrustOptionFlags) -> UInt32)
        добавить("Security.SecTrustResultType.rawValue(SecTrustResultType)", "UInt32", "{ $0.rawValue } as @Sendable (SecTrustResultType) -> UInt32", { $0.rawValue } as @Sendable (SecTrustResultType) -> UInt32)
        добавить("Security.SecTrustSettingsDomain.rawValue(SecTrustSettingsDomain)", "UInt32", "{ $0.rawValue } as @Sendable (SecTrustSettingsDomain) -> UInt32", { $0.rawValue } as @Sendable (SecTrustSettingsDomain) -> UInt32)
        добавить("Security.SecTrustSettingsKeyUsage.rawValue(SecTrustSettingsKeyUsage)", "UInt32", "{ $0.rawValue } as @Sendable (SecTrustSettingsKeyUsage) -> UInt32", { $0.rawValue } as @Sendable (SecTrustSettingsKeyUsage) -> UInt32)
        добавить("Security.SecTrustSettingsResult.rawValue(SecTrustSettingsResult)", "UInt32", "{ $0.rawValue } as @Sendable (SecTrustSettingsResult) -> UInt32", { $0.rawValue } as @Sendable (SecTrustSettingsResult) -> UInt32)
        добавить("Security.SessionAttributeBits.rawValue(SessionAttributeBits)", "UInt32", "{ $0.rawValue } as @Sendable (SessionAttributeBits) -> UInt32", { $0.rawValue } as @Sendable (SessionAttributeBits) -> UInt32)
        добавить("Security.SessionCreationFlags.rawValue(SessionCreationFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SessionCreationFlags) -> UInt32", { $0.rawValue } as @Sendable (SessionCreationFlags) -> UInt32)
        добавить("Security.tls_ciphersuite_group_t.rawValue(tls_ciphersuite_group_t)", "UInt16", "{ $0.rawValue } as @Sendable (tls_ciphersuite_group_t) -> UInt16", { $0.rawValue } as @Sendable (tls_ciphersuite_group_t) -> UInt16)
        добавить("Security.tls_ciphersuite_t.rawValue(tls_ciphersuite_t)", "UInt16", "{ $0.rawValue } as @Sendable (tls_ciphersuite_t) -> UInt16", { $0.rawValue } as @Sendable (tls_ciphersuite_t) -> UInt16)
        добавить("Security.tls_protocol_version_t.rawValue(tls_protocol_version_t)", "UInt16", "{ $0.rawValue } as @Sendable (tls_protocol_version_t) -> UInt16", { $0.rawValue } as @Sendable (tls_protocol_version_t) -> UInt16)
    }
}
#endif
