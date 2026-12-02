// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreAudioTypes
import Foundation

extension КаталогAPI {
    mutating func б4b08ff6eed7626a0a3835666() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCaptureAudioDataOutput.spatialAudioChannelLayoutTag(AVCaptureAudioDataOutput)", "CoreAudioTypes.AudioChannelLayoutTag", "{ $0.spatialAudioChannelLayoutTag } as @MainActor @Sendable (AVCaptureAudioDataOutput) -> CoreAudioTypes.AudioChannelLayoutTag", { $0.spatialAudioChannelLayoutTag } as @MainActor @Sendable (AVCaptureAudioDataOutput) -> CoreAudioTypes.AudioChannelLayoutTag, зависимости: ["CoreAudioTypes"], главныйАктор: true)
        добавитьИзменение("AVFoundation.AVCaptureAudioDataOutput.spatialAudioChannelLayoutTag(AVCaptureAudioDataOutput,CoreAudioTypes.AudioChannelLayoutTag) set", "Void", "{ $0.spatialAudioChannelLayoutTag = $1 } as @MainActor @Sendable (inout AVCaptureAudioDataOutput, CoreAudioTypes.AudioChannelLayoutTag) -> Void", { $0.spatialAudioChannelLayoutTag = $1 } as @MainActor @Sendable (inout AVCaptureAudioDataOutput, CoreAudioTypes.AudioChannelLayoutTag) -> Void, зависимости: ["CoreAudioTypes"], главныйАктор: true)
    }
}
