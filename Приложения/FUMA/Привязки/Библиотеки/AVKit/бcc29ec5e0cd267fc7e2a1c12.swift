// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import AVKit
import Foundation

extension КаталогAPI {
    mutating func бcc29ec5e0cd267fc7e2a1c12() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVCaptureView.fileOutput(AVCaptureView)", "AVFoundation.AVCaptureFileOutput?", "{ $0.fileOutput } as @MainActor @Sendable (AVCaptureView) -> AVFoundation.AVCaptureFileOutput?", { $0.fileOutput } as @MainActor @Sendable (AVCaptureView) -> AVFoundation.AVCaptureFileOutput?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVCaptureView.session(AVCaptureView)", "AVFoundation.AVCaptureSession?", "{ $0.session } as @MainActor @Sendable (AVCaptureView) -> AVFoundation.AVCaptureSession?", { $0.session } as @MainActor @Sendable (AVCaptureView) -> AVFoundation.AVCaptureSession?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVCaptureView.setSession(AVCaptureView,AVFoundation.AVCaptureSession?,Bool,Bool)", "Void", "{ $0.setSession($1, showVideoPreview: $2, showAudioPreview: $3) } as @MainActor @Sendable (AVCaptureView, AVFoundation.AVCaptureSession?, Bool, Bool) -> Void", { $0.setSession($1, showVideoPreview: $2, showAudioPreview: $3) } as @MainActor @Sendable (AVCaptureView, AVFoundation.AVCaptureSession?, Bool, Bool) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVPlayerView.player(AVPlayerView)", "AVFoundation.AVPlayer?", "{ $0.player } as @MainActor @Sendable (AVPlayerView) -> AVFoundation.AVPlayer?", { $0.player } as @MainActor @Sendable (AVPlayerView) -> AVFoundation.AVPlayer?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerView.player(AVPlayerView,AVFoundation.AVPlayer?) set", "Void", "{ $0.player = $1 } as @MainActor @Sendable (inout AVPlayerView, AVFoundation.AVPlayer?) -> Void", { $0.player = $1 } as @MainActor @Sendable (inout AVPlayerView, AVFoundation.AVPlayer?) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("AVKit.AVRoutePickerView.player(AVRoutePickerView)", "AVFoundation.AVPlayer?", "{ $0.player } as @MainActor @Sendable (AVRoutePickerView) -> AVFoundation.AVPlayer?", { $0.player } as @MainActor @Sendable (AVRoutePickerView) -> AVFoundation.AVPlayer?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("AVKit.AVRoutePickerView.player(AVRoutePickerView,AVFoundation.AVPlayer?) set", "Void", "{ $0.player = $1 } as @MainActor @Sendable (inout AVRoutePickerView, AVFoundation.AVPlayer?) -> Void", { $0.player = $1 } as @MainActor @Sendable (inout AVRoutePickerView, AVFoundation.AVPlayer?) -> Void, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
