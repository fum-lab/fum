// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation

extension КаталогAPI {
    mutating func б801baba3628b88638fac1667() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVMovie.is(AVMovie,AVFileType)", "Bool", "{ $0.is(compatibleWithFileType: $1) } as @MainActor @Sendable (AVMovie, AVFileType) -> Bool", { $0.is(compatibleWithFileType: $1) } as @MainActor @Sendable (AVMovie, AVFileType) -> Bool, главныйАктор: true)
        добавить("AVFoundation.AVMutableMovie.isCompatibleWithSavedPhotosAlbum(AVMutableMovie)", "Bool", "{ $0.isCompatibleWithSavedPhotosAlbum } as @MainActor @Sendable (AVMutableMovie) -> Bool", { $0.isCompatibleWithSavedPhotosAlbum } as @MainActor @Sendable (AVMutableMovie) -> Bool, главныйАктор: true)
    }
}
