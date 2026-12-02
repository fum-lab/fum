// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func модуль461() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.Scene.timebase(Scene)", "CoreMedia.CMTimebase", "{ $0.timebase } as @MainActor @Sendable (Scene) -> CoreMedia.CMTimebase", { $0.timebase } as @MainActor @Sendable (Scene) -> CoreMedia.CMTimebase, импорт: "RealityKit", зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
