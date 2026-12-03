// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import CreateMLComponents
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0ff40e498c58060b3e32d63d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.VideoReader.AsyncFrames.timescale(VideoReader.AsyncFrames)", "CoreMedia.CMTimeScale", "{ $0.timescale } as @MainActor @Sendable (VideoReader.AsyncFrames) -> CoreMedia.CMTimeScale", { $0.timescale } as @MainActor @Sendable (VideoReader.AsyncFrames) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
