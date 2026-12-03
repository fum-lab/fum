// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecurityFoundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb005f7aa119e1c83415a0179_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityFoundation.SFAuthorization.init(coder:Foundation.NSCoder)", "SFAuthorization?", "{ SFAuthorization(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SFAuthorization?", { SFAuthorization(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SFAuthorization?, главныйАктор: true)
        добавить("SecurityFoundation.SFAuthorization.invalidateCredentials(SFAuthorization)", "Void", "{ $0.invalidateCredentials() } as @MainActor @Sendable (SFAuthorization) -> Void", { $0.invalidateCredentials() } as @MainActor @Sendable (SFAuthorization) -> Void, главныйАктор: true)
    }
}
#endif
