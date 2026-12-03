// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecurityUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa0f258747d38dedf9ed293cc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityUI.SFCertificatePresentation.dismissSheet(SFCertificatePresentation)", "Void", "{ $0.dismissSheet() } as @MainActor @Sendable (SFCertificatePresentation) -> Void", { $0.dismissSheet() } as @MainActor @Sendable (SFCertificatePresentation) -> Void, главныйАктор: true)
        добавить("SecurityUI.SFCertificatePresentation.helpURL(SFCertificatePresentation)", "Foundation.URL?", "{ $0.helpURL } as @MainActor @Sendable (SFCertificatePresentation) -> Foundation.URL?", { $0.helpURL } as @MainActor @Sendable (SFCertificatePresentation) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("SecurityUI.SFCertificatePresentation.helpURL(SFCertificatePresentation,Foundation.URL?) set", "Void", "{ $0.helpURL = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, Foundation.URL?) -> Void", { $0.helpURL = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("SecurityUI.SFCertificatePresentation.message(SFCertificatePresentation)", "String?", "{ $0.message } as @MainActor @Sendable (SFCertificatePresentation) -> String?", { $0.message } as @MainActor @Sendable (SFCertificatePresentation) -> String?, главныйАктор: true)
        добавитьИзменение("SecurityUI.SFCertificatePresentation.message(SFCertificatePresentation,String?) set", "Void", "{ $0.message = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, String?) -> Void", { $0.message = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, String?) -> Void, главныйАктор: true)
        добавить("SecurityUI.SFCertificatePresentation.title(SFCertificatePresentation)", "String?", "{ $0.title } as @MainActor @Sendable (SFCertificatePresentation) -> String?", { $0.title } as @MainActor @Sendable (SFCertificatePresentation) -> String?, главныйАктор: true)
        добавитьИзменение("SecurityUI.SFCertificatePresentation.title(SFCertificatePresentation,String?) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, String?) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout SFCertificatePresentation, String?) -> Void, главныйАктор: true)
    }
}
#endif
