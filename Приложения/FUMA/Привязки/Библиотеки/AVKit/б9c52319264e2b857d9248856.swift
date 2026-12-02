// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

extension КаталогAPI {
    mutating func б9c52319264e2b857d9248856() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVPlayerViewController.isReadyForDisplay(AVPlayerViewController)", "Bool", "{ $0.isReadyForDisplay } as @MainActor @Sendable (AVPlayerViewController) -> Bool", { $0.isReadyForDisplay } as @MainActor @Sendable (AVPlayerViewController) -> Bool, главныйАктор: true)
        добавить("AVKit.AVRoutePickerView.prioritizesVideoDevices(AVRoutePickerView)", "Bool", "{ $0.prioritizesVideoDevices } as @MainActor @Sendable (AVRoutePickerView) -> Bool", { $0.prioritizesVideoDevices } as @MainActor @Sendable (AVRoutePickerView) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVRoutePickerView.prioritizesVideoDevices(AVRoutePickerView,Bool) set", "Void", "{ $0.prioritizesVideoDevices = $1 } as @MainActor @Sendable (inout AVRoutePickerView, Bool) -> Void", { $0.prioritizesVideoDevices = $1 } as @MainActor @Sendable (inout AVRoutePickerView, Bool) -> Void, главныйАктор: true)
    }
}
