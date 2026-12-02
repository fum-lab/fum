// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Photos

extension КаталогAPI {
    mutating func б06ab49a2249b2b1554f60abc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHContentEditingInput.avAsset(PHContentEditingInput)", "AVFoundation.AVAsset?", "{ $0.avAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?", { $0.avAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
