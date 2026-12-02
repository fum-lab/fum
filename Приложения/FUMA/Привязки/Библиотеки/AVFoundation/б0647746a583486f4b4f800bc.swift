// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation

extension КаталогAPI {
    mutating func б0647746a583486f4b4f800bc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVF_DEPLOYING_TO_2022_RELEASES_AND_LATER() get", "Int32", "{ AVFoundation.AVF_DEPLOYING_TO_2022_RELEASES_AND_LATER } as @Sendable () -> Int32", { AVFoundation.AVF_DEPLOYING_TO_2022_RELEASES_AND_LATER } as @Sendable () -> Int32)
        добавить("AVFoundation.AVPlayer.preventsAutomaticBackgroundingDuringVideoPlayback(AVPlayer)", "Bool", "{ $0.preventsAutomaticBackgroundingDuringVideoPlayback } as @Sendable (AVPlayer) -> Bool", { $0.preventsAutomaticBackgroundingDuringVideoPlayback } as @Sendable (AVPlayer) -> Bool)
        добавитьИзменение("AVFoundation.AVPlayer.preventsAutomaticBackgroundingDuringVideoPlayback(AVPlayer,Bool) set", "Void", "{ $0.preventsAutomaticBackgroundingDuringVideoPlayback = $1 } as @Sendable (inout AVPlayer, Bool) -> Void", { $0.preventsAutomaticBackgroundingDuringVideoPlayback = $1 } as @Sendable (inout AVPlayer, Bool) -> Void)
        добавить("AVFoundation.AVSampleBufferDisplayLayer.preventsAutomaticBackgroundingDuringVideoPlayback(AVSampleBufferDisplayLayer)", "Bool", "{ $0.preventsAutomaticBackgroundingDuringVideoPlayback } as @MainActor @Sendable (AVSampleBufferDisplayLayer) -> Bool", { $0.preventsAutomaticBackgroundingDuringVideoPlayback } as @MainActor @Sendable (AVSampleBufferDisplayLayer) -> Bool, главныйАктор: true)
        добавитьИзменение("AVFoundation.AVSampleBufferDisplayLayer.preventsAutomaticBackgroundingDuringVideoPlayback(AVSampleBufferDisplayLayer,Bool) set", "Void", "{ $0.preventsAutomaticBackgroundingDuringVideoPlayback = $1 } as @MainActor @Sendable (inout AVSampleBufferDisplayLayer, Bool) -> Void", { $0.preventsAutomaticBackgroundingDuringVideoPlayback = $1 } as @MainActor @Sendable (inout AVSampleBufferDisplayLayer, Bool) -> Void, главныйАктор: true)
    }
}
