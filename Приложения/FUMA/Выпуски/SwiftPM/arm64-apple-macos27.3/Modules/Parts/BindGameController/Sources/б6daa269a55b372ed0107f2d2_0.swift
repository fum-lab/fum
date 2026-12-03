// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreHaptics
import Foundation
import GameController

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6daa269a55b372ed0107f2d2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameController.GCDeviceHaptics.createEngine(GCDeviceHaptics,GCHapticsLocality)", "CoreHaptics.CHHapticEngine?", "{ $0.createEngine(withLocality: $1) } as @MainActor @Sendable (GCDeviceHaptics, GCHapticsLocality) -> CoreHaptics.CHHapticEngine?", { $0.createEngine(withLocality: $1) } as @MainActor @Sendable (GCDeviceHaptics, GCHapticsLocality) -> CoreHaptics.CHHapticEngine?, зависимости: ["CoreHaptics"], главныйАктор: true)
    }
}
#endif
