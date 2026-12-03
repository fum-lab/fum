// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Cinematic
import Foundation

@MainActor func примерCinematic(_ значения: inout [String: String]) {
    значения["Cinematic.CNCinematicCapability.init(rawValue:Int)"] = String(CNCinematicCapability.needsPreprocessing.rawValue as Int)
    значения["Cinematic.CNCinematicError.Code.init(rawValue:Int)"] = String(CNCinematicError.Code.cancelled.rawValue as Int)
    значения["Cinematic.CNCinematicResourceVersion.init(rawValue:Int)"] = String(CNCinematicResourceVersion.version1.rawValue as Int)
    значения["Cinematic.CNDetectionGroupID.init(rawValue:Int64)"] = подобрать { (n: Int64) -> Int64? in CNDetectionGroupID(rawValue: n).rawValue }
    значения["Cinematic.CNDetectionID.init(rawValue:Int64)"] = подобрать { (n: Int64) -> Int64? in CNDetectionID(rawValue: n).rawValue }
    значения["Cinematic.CNDetectionType.init(rawValue:Int)"] = String(CNDetectionType.autoFocus.rawValue as Int)
    значения["Cinematic.CNRenderingQuality.init(rawValue:Int)"] = String(CNRenderingQuality.export.rawValue as Int)
    значения["Cinematic.CNResourceStatus.init(rawValue:Int)"] = String(CNResourceStatus.needsDownloading.rawValue as Int)
    значения["Cinematic.CNSpatialAudioContentType.init(rawValue:Int)"] = String(CNSpatialAudioContentType.spatial.rawValue as Int)
    значения["Cinematic.CNSpatialAudioRenderingStyle.init(rawValue:Int)"] = String(CNSpatialAudioRenderingStyle.cinematic.rawValue as Int)
}
