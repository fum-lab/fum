// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MailKit

@MainActor func примерMailKit(_ числа: inout [String: String]) {
    числа["MailKit.MEComposeSessionError.Code.init(rawValue:Int)"] = String(MEComposeSessionError.Code.invalidBody.rawValue as Int)
    числа["MailKit.MEComposeUserAction.init(rawValue:Int)"] = String(MEComposeUserAction.forward.rawValue as Int)
    числа["MailKit.MEMessageAction.Flag.init(rawValue:Int)"] = String(MEMessageAction.Flag.blue.rawValue as Int)
    числа["MailKit.MEMessageAction.MessageColor.init(rawValue:Int)"] = String(MEMessageAction.MessageColor.blue.rawValue as Int)
    числа["MailKit.MEMessageEncryptionState.init(rawValue:Int)"] = String(MEMessageEncryptionState.encrypted.rawValue as Int)
    числа["MailKit.MEMessageSecurityError.Code.init(rawValue:Int)"] = String(MEMessageSecurityError.Code.decodingError.rawValue as Int)
    числа["MailKit.MEMessageState.init(rawValue:Int)"] = String(MEMessageState.draft.rawValue as Int)
}
