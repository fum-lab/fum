// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import AVKit
import Foundation

extension КаталогAPI {
    mutating func б6daa07cd565abaf3b2ffe2ee() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVPlayerItem.externalMetadata(AVFoundation.AVPlayerItem)", "[AVFoundation.AVMetadataItem]", "{ $0.externalMetadata } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> [AVFoundation.AVMetadataItem]", { $0.externalMetadata } as @MainActor @Sendable (AVFoundation.AVPlayerItem) -> [AVFoundation.AVMetadataItem], зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerItem.externalMetadata(AVFoundation.AVPlayerItem,[AVFoundation.AVMetadataItem]) set", "Void", "{ $0.externalMetadata = $1 } as @MainActor @Sendable (inout AVFoundation.AVPlayerItem, [AVFoundation.AVMetadataItem]) -> Void", { $0.externalMetadata = $1 } as @MainActor @Sendable (inout AVFoundation.AVPlayerItem, [AVFoundation.AVMetadataItem]) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPlayerViewController.player(AVPlayerViewController)", "AVFoundation.AVPlayer?", "{ $0.player } as @MainActor @Sendable (AVPlayerViewController) -> AVFoundation.AVPlayer?", { $0.player } as @MainActor @Sendable (AVPlayerViewController) -> AVFoundation.AVPlayer?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerViewController.player(AVPlayerViewController,AVFoundation.AVPlayer?) set", "Void", "{ $0.player = $1 } as @MainActor @Sendable (inout AVPlayerViewController, AVFoundation.AVPlayer?) -> Void", { $0.player = $1 } as @MainActor @Sendable (inout AVPlayerViewController, AVFoundation.AVPlayer?) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
