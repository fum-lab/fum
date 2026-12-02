// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

extension КаталогAPI {
    mutating func бf661285ca97b3f65fa4b0222() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVDisplayManager.isDisplayCriteriaMatchingEnabled(AVDisplayManager)", "Bool", "{ $0.isDisplayCriteriaMatchingEnabled } as @MainActor @Sendable (AVDisplayManager) -> Bool", { $0.isDisplayCriteriaMatchingEnabled } as @MainActor @Sendable (AVDisplayManager) -> Bool, главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.appliesPreferredDisplayCriteriaAutomatically(AVPlayerViewController)", "Bool", "{ $0.appliesPreferredDisplayCriteriaAutomatically } as @MainActor @Sendable (AVPlayerViewController) -> Bool", { $0.appliesPreferredDisplayCriteriaAutomatically } as @MainActor @Sendable (AVPlayerViewController) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.appliesPreferredDisplayCriteriaAutomatically(AVPlayerViewController,Bool) set", "Void", "{ $0.appliesPreferredDisplayCriteriaAutomatically = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void", { $0.appliesPreferredDisplayCriteriaAutomatically = $1 } as @MainActor @Sendable (inout AVPlayerViewController, Bool) -> Void, главныйАктор: true)
    }
}
