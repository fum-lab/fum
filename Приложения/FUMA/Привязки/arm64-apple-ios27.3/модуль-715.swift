// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeveloperToolsSupport
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль715() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIColor.init(resource:DeveloperToolsSupport.ColorResource)", "UIColor", "{ UIColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> UIColor", { UIColor(resource: $0) } as @Sendable (DeveloperToolsSupport.ColorResource) -> UIColor, зависимости: ["DeveloperToolsSupport"])
        добавить("UIKit.UIImage.init(resource:DeveloperToolsSupport.ImageResource)", "UIImage", "{ UIImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> UIImage", { UIImage(resource: $0) } as @Sendable (DeveloperToolsSupport.ImageResource) -> UIImage, зависимости: ["DeveloperToolsSupport"])
    }
}
