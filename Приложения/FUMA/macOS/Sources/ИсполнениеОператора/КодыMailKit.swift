// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MailKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMailKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MailKit.MEComposeSessionError.Code.rawValue(MEComposeSessionError.Code)", "Int", "{ $0.rawValue } as @Sendable (MEComposeSessionError.Code) -> Int", { $0.rawValue } as @Sendable (MEComposeSessionError.Code) -> Int)
        добавить("MailKit.MEComposeUserAction.rawValue(MEComposeUserAction)", "Int", "{ $0.rawValue } as @Sendable (MEComposeUserAction) -> Int", { $0.rawValue } as @Sendable (MEComposeUserAction) -> Int)
        добавить("MailKit.MEMessageAction.Flag.rawValue(MEMessageAction.Flag)", "Int", "{ $0.rawValue } as @Sendable (MEMessageAction.Flag) -> Int", { $0.rawValue } as @Sendable (MEMessageAction.Flag) -> Int)
        добавить("MailKit.MEMessageAction.MessageColor.rawValue(MEMessageAction.MessageColor)", "Int", "{ $0.rawValue } as @Sendable (MEMessageAction.MessageColor) -> Int", { $0.rawValue } as @Sendable (MEMessageAction.MessageColor) -> Int)
        добавить("MailKit.MEMessageEncryptionState.rawValue(MEMessageEncryptionState)", "Int", "{ $0.rawValue } as @Sendable (MEMessageEncryptionState) -> Int", { $0.rawValue } as @Sendable (MEMessageEncryptionState) -> Int)
        добавить("MailKit.MEMessageSecurityError.Code.rawValue(MEMessageSecurityError.Code)", "Int", "{ $0.rawValue } as @Sendable (MEMessageSecurityError.Code) -> Int", { $0.rawValue } as @Sendable (MEMessageSecurityError.Code) -> Int)
        добавить("MailKit.MEMessageState.rawValue(MEMessageState)", "Int", "{ $0.rawValue } as @Sendable (MEMessageState) -> Int", { $0.rawValue } as @Sendable (MEMessageState) -> Int)
    }
}
#endif
