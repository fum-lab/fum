// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б9fd1b467c47753a32f236494() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAssetWriter.init(contentType:UniformTypeIdentifiers.UTType)", "AVAssetWriter", "{ AVAssetWriter(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> AVAssetWriter", { AVAssetWriter(contentType: $0) } as @MainActor @Sendable (UniformTypeIdentifiers.UTType) -> AVAssetWriter, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("AVFoundation.AVURLAsset.audiovisualContentTypes()", "[UniformTypeIdentifiers.UTType]", "{ AVURLAsset.audiovisualContentTypes } as @Sendable () -> [UniformTypeIdentifiers.UTType]", { AVURLAsset.audiovisualContentTypes } as @Sendable () -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
    }
}
