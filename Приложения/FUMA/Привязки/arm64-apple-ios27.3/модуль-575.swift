// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func модуль575() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.PhotogrammetrySample.Camera.calibrationData(PhotogrammetrySample.Camera)", "AVFoundation.AVCameraCalibrationData?", "{ $0.calibrationData } as @MainActor @Sendable (PhotogrammetrySample.Camera) -> AVFoundation.AVCameraCalibrationData?", { $0.calibrationData } as @MainActor @Sendable (PhotogrammetrySample.Camera) -> AVFoundation.AVCameraCalibrationData?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoMaterial.avPlayer(VideoMaterial)", "AVFoundation.AVPlayer?", "{ $0.avPlayer } as @MainActor @Sendable (VideoMaterial) -> AVFoundation.AVPlayer?", { $0.avPlayer } as @MainActor @Sendable (VideoMaterial) -> AVFoundation.AVPlayer?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавитьИзменение("RealityFoundation.VideoMaterial.avPlayer(VideoMaterial,AVFoundation.AVPlayer?) set", "Void", "{ $0.avPlayer = $1 } as @MainActor @Sendable (inout VideoMaterial, AVFoundation.AVPlayer?) -> Void", { $0.avPlayer = $1 } as @MainActor @Sendable (inout VideoMaterial, AVFoundation.AVPlayer?) -> Void, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoMaterial.init(avPlayer:AVFoundation.AVPlayer)", "VideoMaterial", "{ VideoMaterial(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> VideoMaterial", { VideoMaterial(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> VideoMaterial, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoMaterial.init(videoRenderer:AVFoundation.AVSampleBufferVideoRenderer)", "VideoMaterial", "{ VideoMaterial(videoRenderer: $0) } as @MainActor @Sendable (AVFoundation.AVSampleBufferVideoRenderer) -> VideoMaterial", { VideoMaterial(videoRenderer: $0) } as @MainActor @Sendable (AVFoundation.AVSampleBufferVideoRenderer) -> VideoMaterial, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoMaterial.videoRenderer(VideoMaterial)", "AVFoundation.AVSampleBufferVideoRenderer?", "{ $0.videoRenderer } as @MainActor @Sendable (VideoMaterial) -> AVFoundation.AVSampleBufferVideoRenderer?", { $0.videoRenderer } as @MainActor @Sendable (VideoMaterial) -> AVFoundation.AVSampleBufferVideoRenderer?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoPlayerComponent.avPlayer(VideoPlayerComponent)", "AVFoundation.AVPlayer?", "{ $0.avPlayer } as @MainActor @Sendable (VideoPlayerComponent) -> AVFoundation.AVPlayer?", { $0.avPlayer } as @MainActor @Sendable (VideoPlayerComponent) -> AVFoundation.AVPlayer?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoPlayerComponent.init(avPlayer:AVFoundation.AVPlayer)", "VideoPlayerComponent", "{ VideoPlayerComponent(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> VideoPlayerComponent", { VideoPlayerComponent(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> VideoPlayerComponent, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoPlayerComponent.init(videoRenderer:AVFoundation.AVSampleBufferVideoRenderer)", "VideoPlayerComponent", "{ VideoPlayerComponent(videoRenderer: $0) } as @MainActor @Sendable (AVFoundation.AVSampleBufferVideoRenderer) -> VideoPlayerComponent", { VideoPlayerComponent(videoRenderer: $0) } as @MainActor @Sendable (AVFoundation.AVSampleBufferVideoRenderer) -> VideoPlayerComponent, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("RealityFoundation.VideoPlayerComponent.videoRenderer(VideoPlayerComponent)", "AVFoundation.AVSampleBufferVideoRenderer?", "{ $0.videoRenderer } as @MainActor @Sendable (VideoPlayerComponent) -> AVFoundation.AVSampleBufferVideoRenderer?", { $0.videoRenderer } as @MainActor @Sendable (VideoPlayerComponent) -> AVFoundation.AVSampleBufferVideoRenderer?, импорт: "RealityKit", зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
