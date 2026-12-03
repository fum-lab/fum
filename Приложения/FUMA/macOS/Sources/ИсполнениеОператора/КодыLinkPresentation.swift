// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import LinkPresentation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыLinkPresentation() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("LinkPresentation.LPError.Code.rawValue(LPError.Code)", "Int", "{ $0.rawValue } as @Sendable (LPError.Code) -> Int", { $0.rawValue } as @Sendable (LPError.Code) -> Int)
    }
}
#endif
