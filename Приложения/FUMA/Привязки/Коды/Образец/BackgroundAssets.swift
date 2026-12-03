// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import BackgroundAssets
import Foundation

@MainActor func примерBackgroundAssets(_ значения: inout [String: String]) {
    значения["BackgroundAssets.AssetPack.Status.init(rawValue:Int)"] = String(AssetPack.Status.downloadAvailable.rawValue as Int)
    значения["BackgroundAssets.BAContentRequest.init(rawValue:Int)"] = String(BAContentRequest.install.rawValue as Int)
    значения["BackgroundAssets.BADownload.Priority.init(rawValue:Int)"] = String(BADownload.Priority.default.rawValue as Int)
    значения["BackgroundAssets.BADownload.State.init(rawValue:Int)"] = String(BADownload.State.created.rawValue as Int)
    значения["BackgroundAssets.BAErrorCode.init(rawValue:Int)"] = String(BAErrorCode.callFromExtensionNotAllowed.rawValue as Int)
    значения["BackgroundAssets.SizeCalculationMethod.init(rawValue:Int)"] = String(SizeCalculationMethod.allocated.rawValue as Int)
}
