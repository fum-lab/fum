// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Darwin
import Foundation
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0e9fcb81b8d6cf4ef6b701ab_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Security.CMSDecoderSetDetachedContent(CMSDecoder,CoreFoundation.CFData)", "Darwin.OSStatus", "Security.CMSDecoderSetDetachedContent as @MainActor @Sendable (CMSDecoder, CoreFoundation.CFData) -> Darwin.OSStatus", Security.CMSDecoderSetDetachedContent as @MainActor @Sendable (CMSDecoder, CoreFoundation.CFData) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.CMSEncoderSetSignerAlgorithm(CMSEncoder,CoreFoundation.CFString)", "Darwin.OSStatus", "Security.CMSEncoderSetSignerAlgorithm as @MainActor @Sendable (CMSEncoder, CoreFoundation.CFString) -> Darwin.OSStatus", Security.CMSEncoderSetSignerAlgorithm as @MainActor @Sendable (CMSEncoder, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecCertificateSetPreferred(SecCertificate?,CoreFoundation.CFString,CoreFoundation.CFArray?)", "Darwin.OSStatus", "Security.SecCertificateSetPreferred as @MainActor @Sendable (SecCertificate?, CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus", Security.SecCertificateSetPreferred as @MainActor @Sendable (SecCertificate?, CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecCodeValidateFileResource(SecStaticCode,CoreFoundation.CFString,CoreFoundation.CFData,SecCSFlags)", "Darwin.OSStatus", "Security.SecCodeValidateFileResource as @MainActor @Sendable (SecStaticCode, CoreFoundation.CFString, CoreFoundation.CFData, SecCSFlags) -> Darwin.OSStatus", Security.SecCodeValidateFileResource as @MainActor @Sendable (SecStaticCode, CoreFoundation.CFString, CoreFoundation.CFData, SecCSFlags) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecIdentitySetPreferred(SecIdentity?,CoreFoundation.CFString,CoreFoundation.CFArray?)", "Darwin.OSStatus", "Security.SecIdentitySetPreferred as @MainActor @Sendable (SecIdentity?, CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus", Security.SecIdentitySetPreferred as @MainActor @Sendable (SecIdentity?, CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecIdentitySetSystemIdentity(CoreFoundation.CFString,SecIdentity?)", "Darwin.OSStatus", "Security.SecIdentitySetSystemIdentity as @MainActor @Sendable (CoreFoundation.CFString, SecIdentity?) -> Darwin.OSStatus", Security.SecIdentitySetSystemIdentity as @MainActor @Sendable (CoreFoundation.CFString, SecIdentity?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecTrustSettingsImportExternalRepresentation(SecTrustSettingsDomain,CoreFoundation.CFData)", "Darwin.OSStatus", "Security.SecTrustSettingsImportExternalRepresentation as @MainActor @Sendable (SecTrustSettingsDomain, CoreFoundation.CFData) -> Darwin.OSStatus", Security.SecTrustSettingsImportExternalRepresentation as @MainActor @Sendable (SecTrustSettingsDomain, CoreFoundation.CFData) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
