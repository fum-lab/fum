// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreText
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б773c6c2ed0248a6ae6620393_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.Font.Resolved.ctFont(Font.Resolved)", "CoreText.CTFont", "{ $0.ctFont } as @MainActor @Sendable (Font.Resolved) -> CoreText.CTFont", { $0.ctFont } as @MainActor @Sendable (Font.Resolved) -> CoreText.CTFont, импорт: "SwiftUI", зависимости: ["CoreText"], главныйАктор: true)
        добавить("SwiftUICore.Font.init(CoreText.CTFont)", "Font", "{ Font($0) } as @MainActor @Sendable (CoreText.CTFont) -> Font", { Font($0) } as @MainActor @Sendable (CoreText.CTFont) -> Font, импорт: "SwiftUI", зависимости: ["CoreText"], главныйАктор: true)
    }
}
#endif
