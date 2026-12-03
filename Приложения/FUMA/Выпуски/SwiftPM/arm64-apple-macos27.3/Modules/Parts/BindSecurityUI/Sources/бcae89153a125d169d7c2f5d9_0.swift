// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security
import SecurityUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcae89153a125d169d7c2f5d9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityUI.SFCertificatePresentation.init(trust:Security.SecTrust)", "SFCertificatePresentation", "{ SFCertificatePresentation(trust: $0) } as @MainActor @Sendable (Security.SecTrust) -> SFCertificatePresentation", { SFCertificatePresentation(trust: $0) } as @MainActor @Sendable (Security.SecTrust) -> SFCertificatePresentation, зависимости: ["Security"], главныйАктор: true)
        добавить("SecurityUI.SFCertificatePresentation.trust(SFCertificatePresentation)", "Security.SecTrust", "{ $0.trust } as @MainActor @Sendable (SFCertificatePresentation) -> Security.SecTrust", { $0.trust } as @MainActor @Sendable (SFCertificatePresentation) -> Security.SecTrust, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
