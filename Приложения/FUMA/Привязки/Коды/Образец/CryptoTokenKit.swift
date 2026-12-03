// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CryptoTokenKit
import Foundation

@MainActor func примерCryptoTokenKit(_ числа: inout [String: String]) {
    числа["CryptoTokenKit.TKError.Code.init(rawValue:Int)"] = String(TKError.Code.authenticationFailed.rawValue as Int)
    числа["CryptoTokenKit.TKSmartCardPINFormat.Charset.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Charset.alphanumeric.rawValue as Int)
    числа["CryptoTokenKit.TKSmartCardPINFormat.Encoding.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Encoding.ascii.rawValue as Int)
    числа["CryptoTokenKit.TKSmartCardPINFormat.Justification.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Justification.left.rawValue as Int)
    числа["CryptoTokenKit.TKSmartCardProtocol.init(rawValue:UInt)"] = String(TKSmartCardProtocol.any.rawValue as UInt)
    числа["CryptoTokenKit.TKSmartCardSlot.State.init(rawValue:Int)"] = String(TKSmartCardSlot.State.empty.rawValue as Int)
    числа["CryptoTokenKit.TKSmartCardUserInteractionForPINOperation.Completion.init(rawValue:UInt)"] = String(TKSmartCardUserInteractionForPINOperation.Completion.key.rawValue as UInt)
    числа["CryptoTokenKit.TKSmartCardUserInteractionForSecurePINChange.Confirmation.init(rawValue:UInt)"] = String(TKSmartCardUserInteractionForSecurePINChange.Confirmation.current.rawValue as UInt)
    числа["CryptoTokenKit.TKTokenOperation.init(rawValue:Int)"] = String(TKTokenOperation.decryptData.rawValue as Int)
}
