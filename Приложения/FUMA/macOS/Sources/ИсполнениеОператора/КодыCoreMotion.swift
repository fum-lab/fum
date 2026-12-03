// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreMotion
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreMotion() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreMotion.CMAttitudeReferenceFrame.rawValue(CMAttitudeReferenceFrame)", "UInt", "{ $0.rawValue } as @Sendable (CMAttitudeReferenceFrame) -> UInt", { $0.rawValue } as @Sendable (CMAttitudeReferenceFrame) -> UInt)
        добавить("CoreMotion.CMAuthorizationStatus.rawValue(CMAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (CMAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (CMAuthorizationStatus) -> Int)
        добавить("CoreMotion.CMDeviceMotion.SensorLocation.rawValue(CMDeviceMotion.SensorLocation)", "Int", "{ $0.rawValue } as @Sendable (CMDeviceMotion.SensorLocation) -> Int", { $0.rawValue } as @Sendable (CMDeviceMotion.SensorLocation) -> Int)
        добавить("CoreMotion.CMHeadphoneActivityManager.Status.rawValue(CMHeadphoneActivityManager.Status)", "Int", "{ $0.rawValue } as @Sendable (CMHeadphoneActivityManager.Status) -> Int", { $0.rawValue } as @Sendable (CMHeadphoneActivityManager.Status) -> Int)
        добавить("CoreMotion.CMMagneticFieldCalibrationAccuracy.rawValue(CMMagneticFieldCalibrationAccuracy)", "Int32", "{ $0.rawValue } as @Sendable (CMMagneticFieldCalibrationAccuracy) -> Int32", { $0.rawValue } as @Sendable (CMMagneticFieldCalibrationAccuracy) -> Int32)
        добавить("CoreMotion.CMMotionActivityConfidence.rawValue(CMMotionActivityConfidence)", "Int", "{ $0.rawValue } as @Sendable (CMMotionActivityConfidence) -> Int", { $0.rawValue } as @Sendable (CMMotionActivityConfidence) -> Int)
        добавить("CoreMotion.CMOdometerOriginDevice.rawValue(CMOdometerOriginDevice)", "Int", "{ $0.rawValue } as @Sendable (CMOdometerOriginDevice) -> Int", { $0.rawValue } as @Sendable (CMOdometerOriginDevice) -> Int)
        добавить("CoreMotion.CMPedometerEventType.rawValue(CMPedometerEventType)", "Int", "{ $0.rawValue } as @Sendable (CMPedometerEventType) -> Int", { $0.rawValue } as @Sendable (CMPedometerEventType) -> Int)
    }
}
#endif
