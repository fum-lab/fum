// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImageCaptureCore

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыImageCaptureCore() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ImageCaptureCore.ICAuthorizationStatus.rawValue(ICAuthorizationStatus)", "String", "{ $0.rawValue } as @Sendable (ICAuthorizationStatus) -> String", { $0.rawValue } as @Sendable (ICAuthorizationStatus) -> String)
        добавить("ImageCaptureCore.ICCameraItemMetadataOption.rawValue(ICCameraItemMetadataOption)", "String", "{ $0.rawValue } as @Sendable (ICCameraItemMetadataOption) -> String", { $0.rawValue } as @Sendable (ICCameraItemMetadataOption) -> String)
        добавить("ImageCaptureCore.ICCameraItemThumbnailOption.rawValue(ICCameraItemThumbnailOption)", "String", "{ $0.rawValue } as @Sendable (ICCameraItemThumbnailOption) -> String", { $0.rawValue } as @Sendable (ICCameraItemThumbnailOption) -> String)
        добавить("ImageCaptureCore.ICDeleteError.rawValue(ICDeleteError)", "String", "{ $0.rawValue } as @Sendable (ICDeleteError) -> String", { $0.rawValue } as @Sendable (ICDeleteError) -> String)
        добавить("ImageCaptureCore.ICDeleteResult.rawValue(ICDeleteResult)", "String", "{ $0.rawValue } as @Sendable (ICDeleteResult) -> String", { $0.rawValue } as @Sendable (ICDeleteResult) -> String)
        добавить("ImageCaptureCore.ICDeviceCapability.rawValue(ICDeviceCapability)", "String", "{ $0.rawValue } as @Sendable (ICDeviceCapability) -> String", { $0.rawValue } as @Sendable (ICDeviceCapability) -> String)
        добавить("ImageCaptureCore.ICDeviceLocationOptions.rawValue(ICDeviceLocationOptions)", "String", "{ $0.rawValue } as @Sendable (ICDeviceLocationOptions) -> String", { $0.rawValue } as @Sendable (ICDeviceLocationOptions) -> String)
        добавить("ImageCaptureCore.ICDeviceLocationType.rawValue(ICDeviceLocationType)", "UInt", "{ $0.rawValue } as @Sendable (ICDeviceLocationType) -> UInt", { $0.rawValue } as @Sendable (ICDeviceLocationType) -> UInt)
        добавить("ImageCaptureCore.ICDeviceLocationTypeMask.rawValue(ICDeviceLocationTypeMask)", "UInt", "{ $0.rawValue } as @Sendable (ICDeviceLocationTypeMask) -> UInt", { $0.rawValue } as @Sendable (ICDeviceLocationTypeMask) -> UInt)
        добавить("ImageCaptureCore.ICDeviceStatus.rawValue(ICDeviceStatus)", "String", "{ $0.rawValue } as @Sendable (ICDeviceStatus) -> String", { $0.rawValue } as @Sendable (ICDeviceStatus) -> String)
        добавить("ImageCaptureCore.ICDeviceTransport.rawValue(ICDeviceTransport)", "String", "{ $0.rawValue } as @Sendable (ICDeviceTransport) -> String", { $0.rawValue } as @Sendable (ICDeviceTransport) -> String)
        добавить("ImageCaptureCore.ICDeviceType.rawValue(ICDeviceType)", "UInt", "{ $0.rawValue } as @Sendable (ICDeviceType) -> UInt", { $0.rawValue } as @Sendable (ICDeviceType) -> UInt)
        добавить("ImageCaptureCore.ICDeviceTypeMask.rawValue(ICDeviceTypeMask)", "UInt", "{ $0.rawValue } as @Sendable (ICDeviceTypeMask) -> UInt", { $0.rawValue } as @Sendable (ICDeviceTypeMask) -> UInt)
        добавить("ImageCaptureCore.ICDownloadOption.rawValue(ICDownloadOption)", "String", "{ $0.rawValue } as @Sendable (ICDownloadOption) -> String", { $0.rawValue } as @Sendable (ICDownloadOption) -> String)
        добавить("ImageCaptureCore.ICEXIFOrientationType.rawValue(ICEXIFOrientationType)", "UInt", "{ $0.rawValue } as @Sendable (ICEXIFOrientationType) -> UInt", { $0.rawValue } as @Sendable (ICEXIFOrientationType) -> UInt)
        добавить("ImageCaptureCore.ICLegacyReturn.Code.rawValue(ICLegacyReturn.Code)", "Int", "{ $0.rawValue } as @Sendable (ICLegacyReturn.Code) -> Int", { $0.rawValue } as @Sendable (ICLegacyReturn.Code) -> Int)
        добавить("ImageCaptureCore.ICMediaPresentation.rawValue(ICMediaPresentation)", "UInt", "{ $0.rawValue } as @Sendable (ICMediaPresentation) -> UInt", { $0.rawValue } as @Sendable (ICMediaPresentation) -> UInt)
        добавить("ImageCaptureCore.ICReturn.Code.rawValue(ICReturn.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturn.Code) -> Int", { $0.rawValue } as @Sendable (ICReturn.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnCodeOffset.rawValue(ICReturnCodeOffset)", "Int", "{ $0.rawValue } as @Sendable (ICReturnCodeOffset) -> Int", { $0.rawValue } as @Sendable (ICReturnCodeOffset) -> Int)
        добавить("ImageCaptureCore.ICReturnConnectionError.Code.rawValue(ICReturnConnectionError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnConnectionError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnConnectionError.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnDownloadError.Code.rawValue(ICReturnDownloadError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnDownloadError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnDownloadError.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnMetadataError.Code.rawValue(ICReturnMetadataError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnMetadataError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnMetadataError.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnObjectError.Code.rawValue(ICReturnObjectError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnObjectError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnObjectError.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnPTPDeviceError.Code.rawValue(ICReturnPTPDeviceError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnPTPDeviceError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnPTPDeviceError.Code) -> Int)
        добавить("ImageCaptureCore.ICReturnThumbnailError.Code.rawValue(ICReturnThumbnailError.Code)", "Int", "{ $0.rawValue } as @Sendable (ICReturnThumbnailError.Code) -> Int", { $0.rawValue } as @Sendable (ICReturnThumbnailError.Code) -> Int)
        добавить("ImageCaptureCore.ICScannerBitDepth.rawValue(ICScannerBitDepth)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerBitDepth) -> UInt", { $0.rawValue } as @Sendable (ICScannerBitDepth) -> UInt)
        добавить("ImageCaptureCore.ICScannerColorDataFormatType.rawValue(ICScannerColorDataFormatType)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerColorDataFormatType) -> UInt", { $0.rawValue } as @Sendable (ICScannerColorDataFormatType) -> UInt)
        добавить("ImageCaptureCore.ICScannerDocumentType.rawValue(ICScannerDocumentType)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerDocumentType) -> UInt", { $0.rawValue } as @Sendable (ICScannerDocumentType) -> UInt)
        добавить("ImageCaptureCore.ICScannerFeatureType.rawValue(ICScannerFeatureType)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerFeatureType) -> UInt", { $0.rawValue } as @Sendable (ICScannerFeatureType) -> UInt)
        добавить("ImageCaptureCore.ICScannerFunctionalUnitState.rawValue(ICScannerFunctionalUnitState)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerFunctionalUnitState) -> UInt", { $0.rawValue } as @Sendable (ICScannerFunctionalUnitState) -> UInt)
        добавить("ImageCaptureCore.ICScannerFunctionalUnitType.rawValue(ICScannerFunctionalUnitType)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerFunctionalUnitType) -> UInt", { $0.rawValue } as @Sendable (ICScannerFunctionalUnitType) -> UInt)
        добавить("ImageCaptureCore.ICScannerMeasurementUnit.rawValue(ICScannerMeasurementUnit)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerMeasurementUnit) -> UInt", { $0.rawValue } as @Sendable (ICScannerMeasurementUnit) -> UInt)
        добавить("ImageCaptureCore.ICScannerPixelDataType.rawValue(ICScannerPixelDataType)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerPixelDataType) -> UInt", { $0.rawValue } as @Sendable (ICScannerPixelDataType) -> UInt)
        добавить("ImageCaptureCore.ICScannerTransferMode.rawValue(ICScannerTransferMode)", "UInt", "{ $0.rawValue } as @Sendable (ICScannerTransferMode) -> UInt", { $0.rawValue } as @Sendable (ICScannerTransferMode) -> UInt)
        добавить("ImageCaptureCore.ICSessionOptions.rawValue(ICSessionOptions)", "String", "{ $0.rawValue } as @Sendable (ICSessionOptions) -> String", { $0.rawValue } as @Sendable (ICSessionOptions) -> String)
        добавить("ImageCaptureCore.ICUploadOption.rawValue(ICUploadOption)", "String", "{ $0.rawValue } as @Sendable (ICUploadOption) -> String", { $0.rawValue } as @Sendable (ICUploadOption) -> String)
    }
}
#endif
