// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import BackgroundAssets
import Foundation

@MainActor func примерBackgroundAssets(_ числа: inout [String: String]) {
    числа["BackgroundAssets.AssetPack.Status.init(rawValue:Int)"] = String(AssetPack.Status.downloadAvailable.rawValue as Int)
    числа["BackgroundAssets.BAContentRequest.init(rawValue:Int)"] = String(BAContentRequest.install.rawValue as Int)
    числа["BackgroundAssets.BADownload.Priority.init(rawValue:Int)"] = String(BADownload.Priority.default.rawValue as Int)
    числа["BackgroundAssets.BADownload.State.init(rawValue:Int)"] = String(BADownload.State.created.rawValue as Int)
    числа["BackgroundAssets.BAErrorCode.init(rawValue:Int)"] = String(BAErrorCode.callFromExtensionNotAllowed.rawValue as Int)
    числа["BackgroundAssets.SizeCalculationMethod.init(rawValue:Int)"] = String(SizeCalculationMethod.allocated.rawValue as Int)
}
