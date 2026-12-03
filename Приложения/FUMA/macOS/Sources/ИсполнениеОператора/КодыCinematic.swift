// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Cinematic
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCinematic() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Cinematic.CNCinematicCapability.rawValue(CNCinematicCapability)", "Int", "{ $0.rawValue } as @Sendable (CNCinematicCapability) -> Int", { $0.rawValue } as @Sendable (CNCinematicCapability) -> Int)
        добавить("Cinematic.CNCinematicError.Code.rawValue(CNCinematicError.Code)", "Int", "{ $0.rawValue } as @Sendable (CNCinematicError.Code) -> Int", { $0.rawValue } as @Sendable (CNCinematicError.Code) -> Int)
        добавить("Cinematic.CNCinematicResourceVersion.rawValue(CNCinematicResourceVersion)", "Int", "{ $0.rawValue } as @Sendable (CNCinematicResourceVersion) -> Int", { $0.rawValue } as @Sendable (CNCinematicResourceVersion) -> Int)
        добавить("Cinematic.CNDetectionGroupID.rawValue(CNDetectionGroupID)", "Int64", "{ $0.rawValue } as @Sendable (CNDetectionGroupID) -> Int64", { $0.rawValue } as @Sendable (CNDetectionGroupID) -> Int64)
        добавить("Cinematic.CNDetectionID.rawValue(CNDetectionID)", "Int64", "{ $0.rawValue } as @Sendable (CNDetectionID) -> Int64", { $0.rawValue } as @Sendable (CNDetectionID) -> Int64)
        добавить("Cinematic.CNDetectionType.rawValue(CNDetectionType)", "Int", "{ $0.rawValue } as @Sendable (CNDetectionType) -> Int", { $0.rawValue } as @Sendable (CNDetectionType) -> Int)
        добавить("Cinematic.CNRenderingQuality.rawValue(CNRenderingQuality)", "Int", "{ $0.rawValue } as @Sendable (CNRenderingQuality) -> Int", { $0.rawValue } as @Sendable (CNRenderingQuality) -> Int)
        добавить("Cinematic.CNResourceStatus.rawValue(CNResourceStatus)", "Int", "{ $0.rawValue } as @Sendable (CNResourceStatus) -> Int", { $0.rawValue } as @Sendable (CNResourceStatus) -> Int)
        добавить("Cinematic.CNSpatialAudioContentType.rawValue(CNSpatialAudioContentType)", "Int", "{ $0.rawValue } as @Sendable (CNSpatialAudioContentType) -> Int", { $0.rawValue } as @Sendable (CNSpatialAudioContentType) -> Int)
        добавить("Cinematic.CNSpatialAudioRenderingStyle.rawValue(CNSpatialAudioRenderingStyle)", "Int", "{ $0.rawValue } as @Sendable (CNSpatialAudioRenderingStyle) -> Int", { $0.rawValue } as @Sendable (CNSpatialAudioRenderingStyle) -> Int)
    }
}
#endif
