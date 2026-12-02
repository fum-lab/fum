// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImageIO
import RealityKit

extension КаталогAPI {
    mutating func модуль463() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.ImagePresentationComponent.supportedViewingModes(for:ImageIO.CGImageSource)", "Set<ImagePresentationComponent.ViewingMode>", "{ ImagePresentationComponent.supportedViewingModes(for: $0) } as @MainActor @Sendable (ImageIO.CGImageSource) -> Set<ImagePresentationComponent.ViewingMode>", { ImagePresentationComponent.supportedViewingModes(for: $0) } as @MainActor @Sendable (ImageIO.CGImageSource) -> Set<ImagePresentationComponent.ViewingMode>, импорт: "RealityKit", зависимости: ["ImageIO"], главныйАктор: true)
    }
}
