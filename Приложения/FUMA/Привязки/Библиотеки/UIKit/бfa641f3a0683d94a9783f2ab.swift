// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import UIKit

extension КаталогAPI {
    mutating func бfa641f3a0683d94a9783f2ab() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIColor.ciColor(UIColor)", "CoreImage.CIColor", "{ $0.ciColor } as @Sendable (UIColor) -> CoreImage.CIColor", { $0.ciColor } as @Sendable (UIColor) -> CoreImage.CIColor, зависимости: ["CoreImage"])
        добавить("UIKit.UIColor.init(ciColor:CoreImage.CIColor)", "UIColor", "{ UIColor(ciColor: $0) } as @Sendable (CoreImage.CIColor) -> UIColor", { UIColor(ciColor: $0) } as @Sendable (CoreImage.CIColor) -> UIColor, зависимости: ["CoreImage"])
        добавить("UIKit.UIImage.ciImage(UIImage)", "CoreImage.CIImage?", "{ $0.ciImage } as @Sendable (UIImage) -> CoreImage.CIImage?", { $0.ciImage } as @Sendable (UIImage) -> CoreImage.CIImage?, зависимости: ["CoreImage"])
        добавить("UIKit.UIImage.init(ciImage:CoreImage.CIImage)", "UIImage", "{ UIImage(ciImage: $0) } as @Sendable (CoreImage.CIImage) -> UIImage", { UIImage(ciImage: $0) } as @Sendable (CoreImage.CIImage) -> UIImage, зависимости: ["CoreImage"])
        добавить("UIKit.UIImage.init(ciImage:CoreImage.CIImage,scale:CGFloat,orientation:UIImage.Orientation)", "UIImage", "{ UIImage(ciImage: $0, scale: $1, orientation: $2) } as @Sendable (CoreImage.CIImage, CGFloat, UIImage.Orientation) -> UIImage", { UIImage(ciImage: $0, scale: $1, orientation: $2) } as @Sendable (CoreImage.CIImage, CGFloat, UIImage.Orientation) -> UIImage, зависимости: ["CoreImage"])
    }
}
