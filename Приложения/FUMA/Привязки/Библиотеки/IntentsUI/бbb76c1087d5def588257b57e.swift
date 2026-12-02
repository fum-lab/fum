// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import Intents
import IntentsUI

extension КаталогAPI {
    mutating func бbb76c1087d5def588257b57e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IntentsUI.INImage.init(cgImage:CoreGraphics.CGImage)", "Intents.INImage", "{ Intents.INImage(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> Intents.INImage", { Intents.INImage(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> Intents.INImage, зависимости: ["CoreGraphics", "Intents"], главныйАктор: true)
    }
}
