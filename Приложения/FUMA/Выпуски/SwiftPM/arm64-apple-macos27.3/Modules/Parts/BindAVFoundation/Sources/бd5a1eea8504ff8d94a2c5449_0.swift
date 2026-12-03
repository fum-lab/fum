// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreMedia
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd5a1eea8504ff8d94a2c5449_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAsynchronousVideoCompositionRequest.sourceReadOnlyPixelBuffer(AVAsynchronousVideoCompositionRequest,CoreMedia.CMPersistentTrackID)", "CoreVideo.CVReadOnlyPixelBuffer?", "{ $0.sourceReadOnlyPixelBuffer(byTrackID: $1) } as @Sendable (AVAsynchronousVideoCompositionRequest, CoreMedia.CMPersistentTrackID) -> CoreVideo.CVReadOnlyPixelBuffer?", { $0.sourceReadOnlyPixelBuffer(byTrackID: $1) } as @Sendable (AVAsynchronousVideoCompositionRequest, CoreMedia.CMPersistentTrackID) -> CoreVideo.CVReadOnlyPixelBuffer?, зависимости: ["CoreMedia", "CoreVideo"])
    }
}
#endif
