// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CryptoTokenKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCryptoTokenKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CryptoTokenKit.TKError.Code.rawValue(TKError.Code)", "Int", "{ $0.rawValue } as @Sendable (TKError.Code) -> Int", { $0.rawValue } as @Sendable (TKError.Code) -> Int)
        добавить("CryptoTokenKit.TKSmartCardPINFormat.Charset.rawValue(TKSmartCardPINFormat.Charset)", "Int", "{ $0.rawValue } as @Sendable (TKSmartCardPINFormat.Charset) -> Int", { $0.rawValue } as @Sendable (TKSmartCardPINFormat.Charset) -> Int)
        добавить("CryptoTokenKit.TKSmartCardPINFormat.Encoding.rawValue(TKSmartCardPINFormat.Encoding)", "Int", "{ $0.rawValue } as @Sendable (TKSmartCardPINFormat.Encoding) -> Int", { $0.rawValue } as @Sendable (TKSmartCardPINFormat.Encoding) -> Int)
        добавить("CryptoTokenKit.TKSmartCardPINFormat.Justification.rawValue(TKSmartCardPINFormat.Justification)", "Int", "{ $0.rawValue } as @Sendable (TKSmartCardPINFormat.Justification) -> Int", { $0.rawValue } as @Sendable (TKSmartCardPINFormat.Justification) -> Int)
        добавить("CryptoTokenKit.TKSmartCardProtocol.rawValue(TKSmartCardProtocol)", "UInt", "{ $0.rawValue } as @Sendable (TKSmartCardProtocol) -> UInt", { $0.rawValue } as @Sendable (TKSmartCardProtocol) -> UInt)
        добавить("CryptoTokenKit.TKSmartCardSlot.State.rawValue(TKSmartCardSlot.State)", "Int", "{ $0.rawValue } as @Sendable (TKSmartCardSlot.State) -> Int", { $0.rawValue } as @Sendable (TKSmartCardSlot.State) -> Int)
        добавить("CryptoTokenKit.TKSmartCardUserInteractionForPINOperation.Completion.rawValue(TKSmartCardUserInteractionForPINOperation.Completion)", "UInt", "{ $0.rawValue } as @Sendable (TKSmartCardUserInteractionForPINOperation.Completion) -> UInt", { $0.rawValue } as @Sendable (TKSmartCardUserInteractionForPINOperation.Completion) -> UInt)
        добавить("CryptoTokenKit.TKSmartCardUserInteractionForSecurePINChange.Confirmation.rawValue(TKSmartCardUserInteractionForSecurePINChange.Confirmation)", "UInt", "{ $0.rawValue } as @Sendable (TKSmartCardUserInteractionForSecurePINChange.Confirmation) -> UInt", { $0.rawValue } as @Sendable (TKSmartCardUserInteractionForSecurePINChange.Confirmation) -> UInt)
        добавить("CryptoTokenKit.TKTokenOperation.rawValue(TKTokenOperation)", "Int", "{ $0.rawValue } as @Sendable (TKTokenOperation) -> Int", { $0.rawValue } as @Sendable (TKTokenOperation) -> Int)
    }
}
#endif
