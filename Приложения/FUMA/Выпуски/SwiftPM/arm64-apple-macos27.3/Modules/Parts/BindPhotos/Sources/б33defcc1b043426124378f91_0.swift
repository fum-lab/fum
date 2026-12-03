// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Photos

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б33defcc1b043426124378f91_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHContentEditingInput.audiovisualAsset(PHContentEditingInput)", "AVFoundation.AVAsset?", "{ $0.audiovisualAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?", { $0.audiovisualAsset } as @MainActor @Sendable (PHContentEditingInput) -> AVFoundation.AVAsset?, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
