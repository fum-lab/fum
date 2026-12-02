// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication
import MarketplaceKit
import UIKit

extension КаталогAPI {
    mutating func б02e8c8116abd871624498589() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MarketplaceKit.InstallConfirmationResult.confirmed(installVerificationToken:String,authenticationContext:LocalAuthentication.LAContext?)", "InstallConfirmationResult", "{ InstallConfirmationResult.confirmed(installVerificationToken: $0, authenticationContext: $1) } as @MainActor @Sendable (String, LocalAuthentication.LAContext?) -> InstallConfirmationResult", { InstallConfirmationResult.confirmed(installVerificationToken: $0, authenticationContext: $1) } as @MainActor @Sendable (String, LocalAuthentication.LAContext?) -> InstallConfirmationResult, зависимости: ["LocalAuthentication", "UIKit"], главныйАктор: true)
    }
}
