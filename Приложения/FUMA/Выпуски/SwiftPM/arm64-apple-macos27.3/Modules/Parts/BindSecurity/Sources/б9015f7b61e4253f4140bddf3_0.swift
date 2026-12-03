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
    mutating func б9015f7b61e4253f4140bddf3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Security.SecItemDelete(CoreFoundation.CFDictionary)", "Darwin.OSStatus", "Security.SecItemDelete as @MainActor @Sendable (CoreFoundation.CFDictionary) -> Darwin.OSStatus", Security.SecItemDelete as @MainActor @Sendable (CoreFoundation.CFDictionary) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecItemUpdate(CoreFoundation.CFDictionary,CoreFoundation.CFDictionary)", "Darwin.OSStatus", "Security.SecItemUpdate as @MainActor @Sendable (CoreFoundation.CFDictionary, CoreFoundation.CFDictionary) -> Darwin.OSStatus", Security.SecItemUpdate as @MainActor @Sendable (CoreFoundation.CFDictionary, CoreFoundation.CFDictionary) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecTrustSetAnchorCertificates(SecTrust,CoreFoundation.CFArray?)", "Darwin.OSStatus", "Security.SecTrustSetAnchorCertificates as @MainActor @Sendable (SecTrust, CoreFoundation.CFArray?) -> Darwin.OSStatus", Security.SecTrustSetAnchorCertificates as @MainActor @Sendable (SecTrust, CoreFoundation.CFArray?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecTrustSetSignedCertificateTimestamps(SecTrust,CoreFoundation.CFArray?)", "Darwin.OSStatus", "Security.SecTrustSetSignedCertificateTimestamps as @MainActor @Sendable (SecTrust, CoreFoundation.CFArray?) -> Darwin.OSStatus", Security.SecTrustSetSignedCertificateTimestamps as @MainActor @Sendable (SecTrust, CoreFoundation.CFArray?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("Security.SecTrustSetVerifyDate(SecTrust,CoreFoundation.CFDate)", "Darwin.OSStatus", "Security.SecTrustSetVerifyDate as @MainActor @Sendable (SecTrust, CoreFoundation.CFDate) -> Darwin.OSStatus", Security.SecTrustSetVerifyDate as @MainActor @Sendable (SecTrust, CoreFoundation.CFDate) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
