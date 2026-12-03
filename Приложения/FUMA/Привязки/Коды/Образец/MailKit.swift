// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MailKit

@MainActor func примерMailKit(_ значения: inout [String: String]) {
    значения["MailKit.MEComposeSessionError.Code.init(rawValue:Int)"] = String(MEComposeSessionError.Code.invalidBody.rawValue as Int)
    значения["MailKit.MEComposeUserAction.init(rawValue:Int)"] = String(MEComposeUserAction.forward.rawValue as Int)
    значения["MailKit.MEMessageAction.Flag.init(rawValue:Int)"] = String(MEMessageAction.Flag.blue.rawValue as Int)
    значения["MailKit.MEMessageAction.MessageColor.init(rawValue:Int)"] = String(MEMessageAction.MessageColor.blue.rawValue as Int)
    значения["MailKit.MEMessageEncryptionState.init(rawValue:Int)"] = String(MEMessageEncryptionState.encrypted.rawValue as Int)
    значения["MailKit.MEMessageSecurityError.Code.init(rawValue:Int)"] = String(MEMessageSecurityError.Code.decodingError.rawValue as Int)
    значения["MailKit.MEMessageState.init(rawValue:Int)"] = String(MEMessageState.draft.rawValue as Int)
}
