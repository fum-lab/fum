// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ImageCaptureCore

@MainActor func примерImageCaptureCore(_ значения: inout [String: String]) {
    значения["ImageCaptureCore.ICAuthorizationStatus.init(rawValue:String)"] = подобрать { (n: String) -> String? in ICAuthorizationStatus(rawValue: n).rawValue }
    значения["ImageCaptureCore.ICCameraItemMetadataOption.init(rawValue:String)"] = подобрать { (n: String) -> String? in ICCameraItemMetadataOption(rawValue: n).rawValue }
    значения["ImageCaptureCore.ICCameraItemThumbnailOption.init(rawValue:String)"] = String(ICCameraItemThumbnailOption.imageSourceShouldCache.rawValue as String)
    значения["ImageCaptureCore.ICDeleteError.init(rawValue:String)"] = String(ICDeleteError.canceled.rawValue as String)
    значения["ImageCaptureCore.ICDeleteResult.init(rawValue:String)"] = String(ICDeleteResult.canceled.rawValue as String)
    значения["ImageCaptureCore.ICDeviceCapability.init(rawValue:String)"] = String(ICDeviceCapability.cameraDeviceCanAcceptPTPCommands.rawValue as String)
    значения["ImageCaptureCore.ICDeviceLocationOptions.init(rawValue:String)"] = String(ICDeviceLocationOptions.descriptionBluetooth.rawValue as String)
    значения["ImageCaptureCore.ICDeviceLocationType.init(rawValue:UInt)"] = String(ICDeviceLocationType.bluetooth.rawValue as UInt)
    значения["ImageCaptureCore.ICDeviceLocationTypeMask.init(rawValue:UInt)"] = String(ICDeviceLocationTypeMask.bluetooth.rawValue as UInt)
    значения["ImageCaptureCore.ICDeviceStatus.init(rawValue:String)"] = String(ICDeviceStatus.localizedStatusNotificationKey.rawValue as String)
    значения["ImageCaptureCore.ICDeviceTransport.init(rawValue:String)"] = String(ICDeviceTransport.transportTypeBluetooth.rawValue as String)
    значения["ImageCaptureCore.ICDeviceType.init(rawValue:UInt)"] = String(ICDeviceType.camera.rawValue as UInt)
    значения["ImageCaptureCore.ICDeviceTypeMask.init(rawValue:UInt)"] = String(ICDeviceTypeMask.camera.rawValue as UInt)
    значения["ImageCaptureCore.ICDownloadOption.init(rawValue:String)"] = String(ICDownloadOption.deleteAfterSuccessfulDownload.rawValue as String)
    значения["ImageCaptureCore.ICEXIFOrientationType.init(rawValue:UInt)"] = String(ICEXIFOrientationType.orientation1.rawValue as UInt)
    значения["ImageCaptureCore.ICLegacyReturn.Code.init(rawValue:Int)"] = String(ICLegacyReturn.Code.cannotYieldDevice.rawValue as Int)
    значения["ImageCaptureCore.ICMediaPresentation.init(rawValue:UInt)"] = String(ICMediaPresentation.convertedAssets.rawValue as UInt)
    значения["ImageCaptureCore.ICReturn.Code.init(rawValue:Int)"] = String(ICReturn.Code.communicationTimedOut.rawValue as Int)
    значения["ImageCaptureCore.ICReturnCodeOffset.init(rawValue:Int)"] = String(ICReturnCodeOffset.deleteOffset.rawValue as Int)
    значения["ImageCaptureCore.ICReturnConnectionError.Code.init(rawValue:Int)"] = String(ICReturnConnectionError.Code.closedSessionSuddenly.rawValue as Int)
    значения["ImageCaptureCore.ICReturnDownloadError.Code.init(rawValue:Int)"] = String(ICReturnDownloadError.Code.fileWritable.rawValue as Int)
    значения["ImageCaptureCore.ICReturnMetadataError.Code.init(rawValue:Int)"] = String(ICReturnMetadataError.Code.alreadyFetching.rawValue as Int)
    значения["ImageCaptureCore.ICReturnObjectError.Code.init(rawValue:Int)"] = String(ICReturnObjectError.Code.codeObjectCouldNotBeRead.rawValue as Int)
    значения["ImageCaptureCore.ICReturnPTPDeviceError.Code.init(rawValue:Int)"] = String(ICReturnPTPDeviceError.Code.failedToSendCommand.rawValue as Int)
    значения["ImageCaptureCore.ICReturnThumbnailError.Code.init(rawValue:Int)"] = String(ICReturnThumbnailError.Code.alreadyFetching.rawValue as Int)
    значения["ImageCaptureCore.ICScannerBitDepth.init(rawValue:UInt)"] = String(ICScannerBitDepth.depth16Bits.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerColorDataFormatType.init(rawValue:UInt)"] = String(ICScannerColorDataFormatType.chunky.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerDocumentType.init(rawValue:UInt)"] = String(ICScannerDocumentType.type10.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerFeatureType.init(rawValue:UInt)"] = String(ICScannerFeatureType.boolean.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerFunctionalUnitState.init(rawValue:UInt)"] = String(ICScannerFunctionalUnitState.overviewScanInProgress.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerFunctionalUnitType.init(rawValue:UInt)"] = String(ICScannerFunctionalUnitType.documentFeeder.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerMeasurementUnit.init(rawValue:UInt)"] = String(ICScannerMeasurementUnit.centimeters.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerPixelDataType.init(rawValue:UInt)"] = String(ICScannerPixelDataType.BW.rawValue as UInt)
    значения["ImageCaptureCore.ICScannerTransferMode.init(rawValue:UInt)"] = String(ICScannerTransferMode.fileBased.rawValue as UInt)
    значения["ImageCaptureCore.ICSessionOptions.init(rawValue:String)"] = String(ICSessionOptions.enumerationChronologicalOrder.rawValue as String)
    значения["ImageCaptureCore.ICUploadOption.init(rawValue:String)"] = подобрать { (n: String) -> String? in ICUploadOption(rawValue: n).rawValue }
}
