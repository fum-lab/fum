// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import FinderSync
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыFinderSync() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("FinderSync.FIMenuKind.rawValue(FIMenuKind)", "UInt", "{ $0.rawValue } as @Sendable (FIMenuKind) -> UInt", { $0.rawValue } as @Sendable (FIMenuKind) -> UInt)
    }
}
#endif
