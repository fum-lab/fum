// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CryptoTokenKit
import Foundation

@MainActor func примерCryptoTokenKit(_ значения: inout [String: String]) {
    значения["CryptoTokenKit.TKError.Code.init(rawValue:Int)"] = String(TKError.Code.authenticationFailed.rawValue as Int)
    значения["CryptoTokenKit.TKSmartCardPINFormat.Charset.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Charset.alphanumeric.rawValue as Int)
    значения["CryptoTokenKit.TKSmartCardPINFormat.Encoding.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Encoding.ascii.rawValue as Int)
    значения["CryptoTokenKit.TKSmartCardPINFormat.Justification.init(rawValue:Int)"] = String(TKSmartCardPINFormat.Justification.left.rawValue as Int)
    значения["CryptoTokenKit.TKSmartCardProtocol.init(rawValue:UInt)"] = String(TKSmartCardProtocol.any.rawValue as UInt)
    значения["CryptoTokenKit.TKSmartCardSlot.State.init(rawValue:Int)"] = String(TKSmartCardSlot.State.empty.rawValue as Int)
    значения["CryptoTokenKit.TKSmartCardUserInteractionForPINOperation.Completion.init(rawValue:UInt)"] = String(TKSmartCardUserInteractionForPINOperation.Completion.key.rawValue as UInt)
    значения["CryptoTokenKit.TKSmartCardUserInteractionForSecurePINChange.Confirmation.init(rawValue:UInt)"] = String(TKSmartCardUserInteractionForSecurePINChange.Confirmation.current.rawValue as UInt)
    значения["CryptoTokenKit.TKTokenOperation.init(rawValue:Int)"] = String(TKTokenOperation.decryptData.rawValue as Int)
}
