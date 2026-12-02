// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit

extension КаталогAPI {
    mutating func бe020c656fc70886c66018e24() {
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
