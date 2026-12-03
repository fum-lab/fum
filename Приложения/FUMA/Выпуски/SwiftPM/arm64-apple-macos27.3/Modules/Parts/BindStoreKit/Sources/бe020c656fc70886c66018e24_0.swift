// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe020c656fc70886c66018e24_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.RedeemOption.!=(RedeemOption,RedeemOption)", "Bool", "{ $0 != $1 } as @Sendable (RedeemOption, RedeemOption) -> Bool", { $0 != $1 } as @Sendable (RedeemOption, RedeemOption) -> Bool)
        добавить("StoreKit.RedeemOption.==(RedeemOption,RedeemOption)", "Bool", "{ $0 == $1 } as @Sendable (RedeemOption, RedeemOption) -> Bool", { $0 == $1 } as @Sendable (RedeemOption, RedeemOption) -> Bool)
        добавить("StoreKit.RedeemOption.hashValue(RedeemOption)", "Int", "{ $0.hashValue } as @Sendable (RedeemOption) -> Int", { $0.hashValue } as @Sendable (RedeemOption) -> Int)
        добавить("StoreKit.SKError.Code.unsupportedPlatform()", "SKError.Code", "{ SKError.Code.unsupportedPlatform } as @Sendable () -> SKError.Code", { SKError.Code.unsupportedPlatform } as @Sendable () -> SKError.Code)
        добавить("StoreKit.SKError.unsupportedPlatform()", "SKError.Code", "{ SKError.unsupportedPlatform } as @Sendable () -> SKError.Code", { SKError.unsupportedPlatform } as @Sendable () -> SKError.Code)
    }
}
#endif
