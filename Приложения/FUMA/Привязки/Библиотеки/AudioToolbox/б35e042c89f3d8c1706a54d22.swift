// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import Foundation

extension КаталогAPI {
    mutating func б35e042c89f3d8c1706a54d22() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.AUHeadTrackingBinauralRenderer.deviceUID(AUHeadTrackingBinauralRenderer)", "String?", "{ $0.deviceUID } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> String?", { $0.deviceUID } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> String?, главныйАктор: true)
        добавить("AudioToolbox.AUHeadTrackingBinauralRenderer.isDisabled(AUHeadTrackingBinauralRenderer)", "Bool", "{ $0.isDisabled } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> Bool", { $0.isDisabled } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> Bool, главныйАктор: true)
        добавить("AudioToolbox.AUHeadTrackingBinauralRenderer.isHeadTracking(AUHeadTrackingBinauralRenderer)", "Bool", "{ $0.isHeadTracking } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> Bool", { $0.isHeadTracking } as @MainActor @Sendable (AUHeadTrackingBinauralRenderer) -> Bool, главныйАктор: true)
    }
}
