// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import MediaExtension

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9fdb665d466ae33cc764a184_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.METrackInfo.naturalTimescale(METrackInfo)", "CoreMedia.CMTimeScale", "{ $0.naturalTimescale } as @Sendable (METrackInfo) -> CoreMedia.CMTimeScale", { $0.naturalTimescale } as @Sendable (METrackInfo) -> CoreMedia.CMTimeScale, зависимости: ["CoreMedia"])
        добавитьИзменение("MediaExtension.METrackInfo.naturalTimescale(METrackInfo,CoreMedia.CMTimeScale) set", "Void", "{ $0.naturalTimescale = $1 } as @Sendable (inout METrackInfo, CoreMedia.CMTimeScale) -> Void", { $0.naturalTimescale = $1 } as @Sendable (inout METrackInfo, CoreMedia.CMTimeScale) -> Void, зависимости: ["CoreMedia"])
        добавить("MediaExtension.METrackInfo.trackID(METrackInfo)", "CoreMedia.CMPersistentTrackID", "{ $0.trackID } as @Sendable (METrackInfo) -> CoreMedia.CMPersistentTrackID", { $0.trackID } as @Sendable (METrackInfo) -> CoreMedia.CMPersistentTrackID, зависимости: ["CoreMedia"])
    }
}
#endif
