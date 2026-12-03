// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import xcselect

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыxcselect() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("xcselect.HostSDKPolicy.rawValue(HostSDKPolicy)", "UInt32", "{ $0.rawValue } as @Sendable (HostSDKPolicy) -> UInt32", { $0.rawValue } as @Sendable (HostSDKPolicy) -> UInt32)
    }
}
#endif
