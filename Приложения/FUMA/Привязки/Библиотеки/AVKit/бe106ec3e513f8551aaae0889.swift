// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import AVKit
import Foundation

extension КаталогAPI {
    mutating func бe106ec3e513f8551aaae0889() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVLegibleMediaOptionsMenuController.init(player:AVFoundation.AVPlayer?)", "AVLegibleMediaOptionsMenuController", "{ AVLegibleMediaOptionsMenuController(player: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer?) -> AVLegibleMediaOptionsMenuController", { AVLegibleMediaOptionsMenuController(player: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer?) -> AVLegibleMediaOptionsMenuController, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVLegibleMediaOptionsMenuController.player(AVLegibleMediaOptionsMenuController)", "AVFoundation.AVPlayer", "{ $0.player } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController) -> AVFoundation.AVPlayer", { $0.player } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController) -> AVFoundation.AVPlayer, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVLegibleMediaOptionsMenuController.player(AVLegibleMediaOptionsMenuController,AVFoundation.AVPlayer) set", "Void", "{ $0.player = $1 } as @MainActor @Sendable (inout AVLegibleMediaOptionsMenuController, AVFoundation.AVPlayer) -> Void", { $0.player = $1 } as @MainActor @Sendable (inout AVLegibleMediaOptionsMenuController, AVFoundation.AVPlayer) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
