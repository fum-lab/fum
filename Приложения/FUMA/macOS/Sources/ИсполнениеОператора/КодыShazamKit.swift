// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import ShazamKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыShazamKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ShazamKit.SHError.Code.rawValue(SHError.Code)", "Int", "{ $0.rawValue } as @Sendable (SHError.Code) -> Int", { $0.rawValue } as @Sendable (SHError.Code) -> Int)
        добавить("ShazamKit.SHMediaItemProperty.rawValue(SHMediaItemProperty)", "String", "{ $0.rawValue } as @Sendable (SHMediaItemProperty) -> String", { $0.rawValue } as @Sendable (SHMediaItemProperty) -> String)
    }
}
#endif
