// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreMotion
import Foundation
@MainActor func часть5625(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAttitudeReferenceFrame.xArbitraryCorrectedZVertical()", { CMAttitudeReferenceFrame.xArbitraryCorrectedZVertical } as @Sendable () -> CMAttitudeReferenceFrame)
    } else {
        try обработать("CoreMotion.CMAttitudeReferenceFrame.xArbitraryCorrectedZVertical()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAttitudeReferenceFrame.rawValue(CMAttitudeReferenceFrame)", { $0.rawValue } as @Sendable (CMAttitudeReferenceFrame) -> UInt)
    } else {
        try обработать("CoreMotion.CMAttitudeReferenceFrame.rawValue(CMAttitudeReferenceFrame)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5628(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAttitudeReferenceFrame.init(rawValue:UInt)", { CMAttitudeReferenceFrame(rawValue: $0) } as @Sendable (UInt) -> CMAttitudeReferenceFrame)
    } else {
        try обработать("CoreMotion.CMAttitudeReferenceFrame.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAttitudeReferenceFrame.rawValue(CMAttitudeReferenceFrame)", { $0.rawValue } as @Sendable (CMAttitudeReferenceFrame) -> UInt)
    } else {
        try обработать("CoreMotion.CMAttitudeReferenceFrame.rawValue(CMAttitudeReferenceFrame)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5631(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAuthorizationStatus.authorized()", { CMAuthorizationStatus.authorized } as @Sendable () -> CMAuthorizationStatus)
    } else {
        try обработать("CoreMotion.CMAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAuthorizationStatus.rawValue(CMAuthorizationStatus)", { $0.rawValue } as @Sendable (CMAuthorizationStatus) -> Int)
    } else {
        try обработать("CoreMotion.CMAuthorizationStatus.rawValue(CMAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5634(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAuthorizationStatus.init(rawValue:Int)", { CMAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> CMAuthorizationStatus?)
    } else {
        try обработать("CoreMotion.CMAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMAuthorizationStatus.rawValue(CMAuthorizationStatus)", { $0.rawValue } as @Sendable (CMAuthorizationStatus) -> Int)
    } else {
        try обработать("CoreMotion.CMAuthorizationStatus.rawValue(CMAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5637(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMDeviceMotion.SensorLocation.headphoneLeft()", { CMDeviceMotion.SensorLocation.headphoneLeft } as @Sendable () -> CMDeviceMotion.SensorLocation)
    } else {
        try обработать("CoreMotion.CMDeviceMotion.SensorLocation.headphoneLeft()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMDeviceMotion.SensorLocation.rawValue(CMDeviceMotion.SensorLocation)", { $0.rawValue } as @Sendable (CMDeviceMotion.SensorLocation) -> Int)
    } else {
        try обработать("CoreMotion.CMDeviceMotion.SensorLocation.rawValue(CMDeviceMotion.SensorLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5640(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMDeviceMotion.SensorLocation.init(rawValue:Int)", { CMDeviceMotion.SensorLocation(rawValue: $0) } as @Sendable (Int) -> CMDeviceMotion.SensorLocation?)
    } else {
        try обработать("CoreMotion.CMDeviceMotion.SensorLocation.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMDeviceMotion.SensorLocation.rawValue(CMDeviceMotion.SensorLocation)", { $0.rawValue } as @Sendable (CMDeviceMotion.SensorLocation) -> Int)
    } else {
        try обработать("CoreMotion.CMDeviceMotion.SensorLocation.rawValue(CMDeviceMotion.SensorLocation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5643(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMError.init(rawValue:UInt32)", { CMError(rawValue: $0) } as @Sendable (UInt32) -> CMError)
    } else {
        try обработать("CoreMotion.CMError.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMError.rawValue(CMError)", { $0.rawValue } as @Sendable (CMError) -> UInt32)
    } else {
        try обработать("CoreMotion.CMError.rawValue(CMError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5646(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMHeadphoneActivityManager.Status.connected()", { CMHeadphoneActivityManager.Status.connected } as @Sendable () -> CMHeadphoneActivityManager.Status)
    } else {
        try обработать("CoreMotion.CMHeadphoneActivityManager.Status.connected()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMHeadphoneActivityManager.Status.rawValue(CMHeadphoneActivityManager.Status)", { $0.rawValue } as @Sendable (CMHeadphoneActivityManager.Status) -> Int)
    } else {
        try обработать("CoreMotion.CMHeadphoneActivityManager.Status.rawValue(CMHeadphoneActivityManager.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5649(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMHeadphoneActivityManager.Status.init(rawValue:Int)", { CMHeadphoneActivityManager.Status(rawValue: $0) } as @Sendable (Int) -> CMHeadphoneActivityManager.Status?)
    } else {
        try обработать("CoreMotion.CMHeadphoneActivityManager.Status.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMHeadphoneActivityManager.Status.rawValue(CMHeadphoneActivityManager.Status)", { $0.rawValue } as @Sendable (CMHeadphoneActivityManager.Status) -> Int)
    } else {
        try обработать("CoreMotion.CMHeadphoneActivityManager.Status.rawValue(CMHeadphoneActivityManager.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5652(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMagneticFieldCalibrationAccuracy.high()", { CMMagneticFieldCalibrationAccuracy.high } as @Sendable () -> CMMagneticFieldCalibrationAccuracy)
    } else {
        try обработать("CoreMotion.CMMagneticFieldCalibrationAccuracy.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMagneticFieldCalibrationAccuracy.rawValue(CMMagneticFieldCalibrationAccuracy)", { $0.rawValue } as @Sendable (CMMagneticFieldCalibrationAccuracy) -> Int32)
    } else {
        try обработать("CoreMotion.CMMagneticFieldCalibrationAccuracy.rawValue(CMMagneticFieldCalibrationAccuracy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5655(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMagneticFieldCalibrationAccuracy.init(rawValue:Int32)", { CMMagneticFieldCalibrationAccuracy(rawValue: $0) } as @Sendable (Int32) -> CMMagneticFieldCalibrationAccuracy?)
    } else {
        try обработать("CoreMotion.CMMagneticFieldCalibrationAccuracy.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMagneticFieldCalibrationAccuracy.rawValue(CMMagneticFieldCalibrationAccuracy)", { $0.rawValue } as @Sendable (CMMagneticFieldCalibrationAccuracy) -> Int32)
    } else {
        try обработать("CoreMotion.CMMagneticFieldCalibrationAccuracy.rawValue(CMMagneticFieldCalibrationAccuracy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5658(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMotionActivityConfidence.high()", { CMMotionActivityConfidence.high } as @Sendable () -> CMMotionActivityConfidence)
    } else {
        try обработать("CoreMotion.CMMotionActivityConfidence.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMotionActivityConfidence.rawValue(CMMotionActivityConfidence)", { $0.rawValue } as @Sendable (CMMotionActivityConfidence) -> Int)
    } else {
        try обработать("CoreMotion.CMMotionActivityConfidence.rawValue(CMMotionActivityConfidence)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5661(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMotionActivityConfidence.init(rawValue:Int)", { CMMotionActivityConfidence(rawValue: $0) } as @Sendable (Int) -> CMMotionActivityConfidence?)
    } else {
        try обработать("CoreMotion.CMMotionActivityConfidence.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMMotionActivityConfidence.rawValue(CMMotionActivityConfidence)", { $0.rawValue } as @Sendable (CMMotionActivityConfidence) -> Int)
    } else {
        try обработать("CoreMotion.CMMotionActivityConfidence.rawValue(CMMotionActivityConfidence)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5664(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMOdometerOriginDevice.local()", { CMOdometerOriginDevice.local } as @Sendable () -> CMOdometerOriginDevice)
    } else {
        try обработать("CoreMotion.CMOdometerOriginDevice.local()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMOdometerOriginDevice.rawValue(CMOdometerOriginDevice)", { $0.rawValue } as @Sendable (CMOdometerOriginDevice) -> Int)
    } else {
        try обработать("CoreMotion.CMOdometerOriginDevice.rawValue(CMOdometerOriginDevice)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5667(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMOdometerOriginDevice.init(rawValue:Int)", { CMOdometerOriginDevice(rawValue: $0) } as @Sendable (Int) -> CMOdometerOriginDevice?)
    } else {
        try обработать("CoreMotion.CMOdometerOriginDevice.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMOdometerOriginDevice.rawValue(CMOdometerOriginDevice)", { $0.rawValue } as @Sendable (CMOdometerOriginDevice) -> Int)
    } else {
        try обработать("CoreMotion.CMOdometerOriginDevice.rawValue(CMOdometerOriginDevice)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5670(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMPedometerEventType.pause()", { CMPedometerEventType.pause } as @Sendable () -> CMPedometerEventType)
    } else {
        try обработать("CoreMotion.CMPedometerEventType.pause()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMPedometerEventType.rawValue(CMPedometerEventType)", { $0.rawValue } as @Sendable (CMPedometerEventType) -> Int)
    } else {
        try обработать("CoreMotion.CMPedometerEventType.rawValue(CMPedometerEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5673(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMPedometerEventType.init(rawValue:Int)", { CMPedometerEventType(rawValue: $0) } as @Sendable (Int) -> CMPedometerEventType?)
    } else {
        try обработать("CoreMotion.CMPedometerEventType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMotion.CMPedometerEventType.rawValue(CMPedometerEventType)", { $0.rawValue } as @Sendable (CMPedometerEventType) -> Int)
    } else {
        try обработать("CoreMotion.CMPedometerEventType.rawValue(CMPedometerEventType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
