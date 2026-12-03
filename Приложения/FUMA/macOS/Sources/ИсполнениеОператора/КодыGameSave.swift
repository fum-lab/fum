// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameSave

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыGameSave() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("GameSave.GSSyncState.rawValue(GSSyncState)", "Int", "{ $0.rawValue } as @Sendable (GSSyncState) -> Int", { $0.rawValue } as @Sendable (GSSyncState) -> Int)
    }
}
#endif
