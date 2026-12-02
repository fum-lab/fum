// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeveloperToolsSupport
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func б97db66533266dd4cd7e68437() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.Color.init(DeveloperToolsSupport.ColorResource)", "Color", "{ Color($0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> Color", { Color($0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> Color, импорт: "SwiftUI", зависимости: ["DeveloperToolsSupport"])
        добавить("SwiftUICore.Image.init(DeveloperToolsSupport.ImageResource)", "Image", "{ Image($0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> Image", { Image($0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> Image, импорт: "SwiftUI", зависимости: ["DeveloperToolsSupport"])
    }
}
