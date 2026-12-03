// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import AVKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe99b003a9ab11bd516fd3284_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVPictureInPictureController.ContentSource.init(playerLayer:AVFoundation.AVPlayerLayer)", "AVPictureInPictureController.ContentSource", "{ AVPictureInPictureController.ContentSource(playerLayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayerLayer) -> AVPictureInPictureController.ContentSource", { AVPictureInPictureController.ContentSource(playerLayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayerLayer) -> AVPictureInPictureController.ContentSource, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.ContentSource.playerLayer(AVPictureInPictureController.ContentSource)", "AVFoundation.AVPlayerLayer?", "{ $0.playerLayer } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVFoundation.AVPlayerLayer?", { $0.playerLayer } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVFoundation.AVPlayerLayer?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.ContentSource.sampleBufferDisplayLayer(AVPictureInPictureController.ContentSource)", "AVFoundation.AVSampleBufferDisplayLayer?", "{ $0.sampleBufferDisplayLayer } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVFoundation.AVSampleBufferDisplayLayer?", { $0.sampleBufferDisplayLayer } as @MainActor @Sendable (AVPictureInPictureController.ContentSource) -> AVFoundation.AVSampleBufferDisplayLayer?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.init(playerLayer:AVFoundation.AVPlayerLayer)", "AVPictureInPictureController?", "{ AVPictureInPictureController(playerLayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayerLayer) -> AVPictureInPictureController?", { AVPictureInPictureController(playerLayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayerLayer) -> AVPictureInPictureController?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.playerLayer(AVPictureInPictureController)", "AVFoundation.AVPlayerLayer", "{ $0.playerLayer } as @MainActor @Sendable (AVPictureInPictureController) -> AVFoundation.AVPlayerLayer", { $0.playerLayer } as @MainActor @Sendable (AVPictureInPictureController) -> AVFoundation.AVPlayerLayer, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
