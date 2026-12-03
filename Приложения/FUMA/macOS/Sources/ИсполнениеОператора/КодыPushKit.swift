// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PushKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPushKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PushKit.PKPushType.rawValue(PKPushType)", "String", "{ $0.rawValue } as @Sendable (PKPushType) -> String", { $0.rawValue } as @Sendable (PKPushType) -> String)
    }
}
#endif
