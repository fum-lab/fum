// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MachO

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMachO() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MachO.DYLD_BOOL.rawValue(DYLD_BOOL)", "UInt32", "{ $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32", { $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32)
    }
}
#endif
