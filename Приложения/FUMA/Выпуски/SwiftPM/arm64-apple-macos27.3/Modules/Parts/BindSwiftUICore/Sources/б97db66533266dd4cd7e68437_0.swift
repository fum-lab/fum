// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DeveloperToolsSupport
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б97db66533266dd4cd7e68437_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.Color.init(DeveloperToolsSupport.ColorResource)", "Color", "{ Color($0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> Color", { Color($0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> Color, импорт: "SwiftUI", зависимости: ["DeveloperToolsSupport"])
        добавить("SwiftUICore.Image.init(DeveloperToolsSupport.ImageResource)", "Image", "{ Image($0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> Image", { Image($0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> Image, импорт: "SwiftUI", зависимости: ["DeveloperToolsSupport"])
    }
}
#endif
