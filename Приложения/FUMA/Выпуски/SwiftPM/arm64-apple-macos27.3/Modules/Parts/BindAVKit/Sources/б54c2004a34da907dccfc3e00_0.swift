// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б54c2004a34da907dccfc3e00_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVPictureInPictureController.contentSource(AVPictureInPictureController)", "AVPictureInPictureController.ContentSource?", "{ $0.contentSource } as @MainActor @Sendable (AVPictureInPictureController) -> AVPictureInPictureController.ContentSource?", { $0.contentSource } as @MainActor @Sendable (AVPictureInPictureController) -> AVPictureInPictureController.ContentSource?, главныйАктор: true)
        добавитьИзменение("AVKit.AVPictureInPictureController.contentSource(AVPictureInPictureController,AVPictureInPictureController.ContentSource?) set", "Void", "{ $0.contentSource = $1 } as @MainActor @Sendable (inout AVPictureInPictureController, AVPictureInPictureController.ContentSource?) -> Void", { $0.contentSource = $1 } as @MainActor @Sendable (inout AVPictureInPictureController, AVPictureInPictureController.ContentSource?) -> Void, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.init(contentSource:AVPictureInPictureController.ContentSource)", "AVPictureInPictureController", "{ AVPictureInPictureController(contentSource: $0) } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVPictureInPictureController", { AVPictureInPictureController(contentSource: $0) } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVPictureInPictureController, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.invalidatePlaybackState(AVPictureInPictureController)", "Void", "{ $0.invalidatePlaybackState() } as @MainActor @Sendable (AVPictureInPictureController) -> Void", { $0.invalidatePlaybackState() } as @MainActor @Sendable (AVPictureInPictureController) -> Void, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.isPictureInPictureActive(AVPictureInPictureController)", "Bool", "{ $0.isPictureInPictureActive } as @MainActor @Sendable (AVPictureInPictureController) -> Bool", { $0.isPictureInPictureActive } as @MainActor @Sendable (AVPictureInPictureController) -> Bool, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.isPictureInPicturePossible(AVPictureInPictureController)", "Bool", "{ $0.isPictureInPicturePossible } as @MainActor @Sendable (AVPictureInPictureController) -> Bool", { $0.isPictureInPicturePossible } as @MainActor @Sendable (AVPictureInPictureController) -> Bool, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.isPictureInPictureSupported()", "Bool", "{ AVPictureInPictureController.isPictureInPictureSupported() } as @Sendable () -> Bool", { AVPictureInPictureController.isPictureInPictureSupported() } as @Sendable () -> Bool)
        добавить("AVKit.AVPictureInPictureController.isPictureInPictureSuspended(AVPictureInPictureController)", "Bool", "{ $0.isPictureInPictureSuspended } as @MainActor @Sendable (AVPictureInPictureController) -> Bool", { $0.isPictureInPictureSuspended } as @MainActor @Sendable (AVPictureInPictureController) -> Bool, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.requiresLinearPlayback(AVPictureInPictureController)", "Bool", "{ $0.requiresLinearPlayback } as @MainActor @Sendable (AVPictureInPictureController) -> Bool", { $0.requiresLinearPlayback } as @MainActor @Sendable (AVPictureInPictureController) -> Bool, главныйАктор: true)
        добавитьИзменение("AVKit.AVPictureInPictureController.requiresLinearPlayback(AVPictureInPictureController,Bool) set", "Void", "{ $0.requiresLinearPlayback = $1 } as @MainActor @Sendable (inout AVPictureInPictureController, Bool) -> Void", { $0.requiresLinearPlayback = $1 } as @MainActor @Sendable (inout AVPictureInPictureController, Bool) -> Void, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.startPictureInPicture(AVPictureInPictureController)", "Void", "{ $0.startPictureInPicture() } as @MainActor @Sendable (AVPictureInPictureController) -> Void", { $0.startPictureInPicture() } as @MainActor @Sendable (AVPictureInPictureController) -> Void, главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.stopPictureInPicture(AVPictureInPictureController)", "Void", "{ $0.stopPictureInPicture() } as @MainActor @Sendable (AVPictureInPictureController) -> Void", { $0.stopPictureInPicture() } as @MainActor @Sendable (AVPictureInPictureController) -> Void, главныйАктор: true)
        добавить("AVKit.AVPlaybackSpeed.init(rate:Float,localizedName:String)", "AVPlaybackSpeed", "{ AVPlaybackSpeed(rate: $0, localizedName: $1) } as @MainActor @Sendable (Float, String) -> AVPlaybackSpeed", { AVPlaybackSpeed(rate: $0, localizedName: $1) } as @MainActor @Sendable (Float, String) -> AVPlaybackSpeed, главныйАктор: true)
        добавить("AVKit.AVPlaybackSpeed.localizedName(AVPlaybackSpeed)", "String", "{ $0.localizedName } as @MainActor @Sendable (AVPlaybackSpeed) -> String", { $0.localizedName } as @MainActor @Sendable (AVPlaybackSpeed) -> String, главныйАктор: true)
        добавить("AVKit.AVPlaybackSpeed.localizedNumericName(AVPlaybackSpeed)", "String", "{ $0.localizedNumericName } as @MainActor @Sendable (AVPlaybackSpeed) -> String", { $0.localizedNumericName } as @MainActor @Sendable (AVPlaybackSpeed) -> String, главныйАктор: true)
        добавить("AVKit.AVPlaybackSpeed.rate(AVPlaybackSpeed)", "Float", "{ $0.rate } as @MainActor @Sendable (AVPlaybackSpeed) -> Float", { $0.rate } as @MainActor @Sendable (AVPlaybackSpeed) -> Float, главныйАктор: true)
        добавить("AVKit.AVPlaybackSpeed.systemDefaultSpeeds()", "[AVPlaybackSpeed]", "{ AVPlaybackSpeed.systemDefaultSpeeds } as @MainActor @Sendable () -> [AVPlaybackSpeed]", { AVPlaybackSpeed.systemDefaultSpeeds } as @MainActor @Sendable () -> [AVPlaybackSpeed], главныйАктор: true)
        добавить("AVKit.PLATFORM_SUPPORTS_AVKITCORE() get", "Bool", "{ AVKit.PLATFORM_SUPPORTS_AVKITCORE } as @Sendable () -> Bool", { AVKit.PLATFORM_SUPPORTS_AVKITCORE } as @Sendable () -> Bool)
    }
}
#endif
