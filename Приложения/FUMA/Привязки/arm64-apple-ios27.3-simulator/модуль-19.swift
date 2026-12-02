// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import Darwin
import Foundation

extension КаталогAPI {
    mutating func модуль19() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureSpatialAudioMetadataSampleGenerator.analyzeAudioSample(AVCaptureSpatialAudioMetadataSampleGenerator,CoreMedia.CMSampleBuffer)", "Darwin.OSStatus", "{ $0.analyzeAudioSample($1) } as @MainActor @Sendable (AVCaptureSpatialAudioMetadataSampleGenerator, CoreMedia.CMSampleBuffer) -> Darwin.OSStatus", { $0.analyzeAudioSample($1) } as @MainActor @Sendable (AVCaptureSpatialAudioMetadataSampleGenerator, CoreMedia.CMSampleBuffer) -> Darwin.OSStatus, зависимости: ["CoreMedia", "Darwin"], главныйАктор: true)
    }
}
