// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PencilKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPencilKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PencilKit.PKContentVersion.rawValue(PKContentVersion)", "Int", "{ $0.rawValue } as @Sendable (PKContentVersion) -> Int", { $0.rawValue } as @Sendable (PKContentVersion) -> Int)
    }
}
#endif
