// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLookUI

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыQuickLookUI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("QuickLookUI.QLPreviewViewStyle.rawValue(QLPreviewViewStyle)", "UInt", "{ $0.rawValue } as @Sendable (QLPreviewViewStyle) -> UInt", { $0.rawValue } as @Sendable (QLPreviewViewStyle) -> UInt)
    }
}
#endif
