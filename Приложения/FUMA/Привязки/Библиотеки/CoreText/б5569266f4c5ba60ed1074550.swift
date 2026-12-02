// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreText
import Foundation

extension КаталогAPI {
    mutating func б5569266f4c5ba60ed1074550() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreText.CTFontCollectionCreateMutableCopy(CTFontCollection)", "CTMutableFontCollection", "CoreText.CTFontCollectionCreateMutableCopy as @MainActor @Sendable (CTFontCollection) -> CTMutableFontCollection", CoreText.CTFontCollectionCreateMutableCopy as @MainActor @Sendable (CTFontCollection) -> CTMutableFontCollection, главныйАктор: true)
        добавить("CoreText.CTFontManagerScope.session()", "CTFontManagerScope", "{ CTFontManagerScope.session } as @Sendable () -> CTFontManagerScope", { CTFontManagerScope.session } as @Sendable () -> CTFontManagerScope)
    }
}
