// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreHaptics
import Foundation
import GameController

extension КаталогAPI {
    mutating func б6daa269a55b372ed0107f2d2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCDeviceHaptics.createEngine(GCDeviceHaptics,GCHapticsLocality)", "CoreHaptics.CHHapticEngine?", "{ $0.createEngine(withLocality: $1) } as @MainActor @Sendable (GCDeviceHaptics, GCHapticsLocality) -> CoreHaptics.CHHapticEngine?", { $0.createEngine(withLocality: $1) } as @MainActor @Sendable (GCDeviceHaptics, GCHapticsLocality) -> CoreHaptics.CHHapticEngine?, зависимости: ["CoreHaptics"], главныйАктор: true)
    }
}
