// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Photos

extension КаталогAPI {
    mutating func б33defcc1b043426124378f91() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHContentEditingInput.audiovisualAsset(PHContentEditingInput)", "AVFoundation.AVAsset?", "{ $0.audiovisualAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?", { $0.audiovisualAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
