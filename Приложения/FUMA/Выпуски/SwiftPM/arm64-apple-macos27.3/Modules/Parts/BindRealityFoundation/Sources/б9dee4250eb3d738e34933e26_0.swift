// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9dee4250eb3d738e34933e26_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.Scene.timebase(Scene)", "CoreMedia.CMTimebase", "{ $0.timebase } as @MainActor @Sendable (Scene) -> CoreMedia.CMTimebase", { $0.timebase } as @MainActor @Sendable (Scene) -> CoreMedia.CMTimebase, импорт: "RealityKit", зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
