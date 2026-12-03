// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreHID
import Foundation

@MainActor func примерCoreHID(_ значения: inout [String: String]) {
    let _: UInt8.Type = HIDReportID.RawValue.self
    значения["CoreHID.HIDReportID.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in HIDReportID(rawValue: n)?.rawValue }
    значения["CoreHID.HIDUsage.ArcadeUsage.init(rawValue:UInt16)"] = String(HIDUsage.ArcadeUsage.alarmInput.rawValue as UInt16)
    значения["CoreHID.HIDUsage.AuxiliaryDisplayUsage.init(rawValue:UInt16)"] = String(HIDUsage.AuxiliaryDisplayUsage.alphanumericDisplay.rawValue as UInt16)
    значения["CoreHID.HIDUsage.BarcodeScannerUsage.init(rawValue:UInt16)"] = String(HIDUsage.BarcodeScannerUsage.activeTime.rawValue as UInt16)
    значения["CoreHID.HIDUsage.BatterySystemUsage.init(rawValue:UInt16)"] = String(HIDUsage.BatterySystemUsage.absoluteStateOfCharge.rawValue as UInt16)
    значения["CoreHID.HIDUsage.BrailleDisplayUsage.init(rawValue:UInt16)"] = String(HIDUsage.BrailleDisplayUsage.brailleButtons.rawValue as UInt16)
    значения["CoreHID.HIDUsage.CameraControlUsage.init(rawValue:UInt16)"] = String(HIDUsage.CameraControlUsage.cameraAutoFocus.rawValue as UInt16)
    значения["CoreHID.HIDUsage.ConsumerUsage.init(rawValue:UInt16)"] = String(HIDUsage.ConsumerUsage.acAddToCart.rawValue as UInt16)
    значения["CoreHID.HIDUsage.DigitizersUsage.init(rawValue:UInt16)"] = String(HIDUsage.DigitizersUsage.altitude.rawValue as UInt16)
    значения["CoreHID.HIDUsage.EyeAndHeadTrackersUsage.init(rawValue:UInt16)"] = String(HIDUsage.EyeAndHeadTrackersUsage.calibratedScreenHeight.rawValue as UInt16)
    значения["CoreHID.HIDUsage.FIDOAllianceUsage.init(rawValue:UInt16)"] = String(HIDUsage.FIDOAllianceUsage.inputReportData.rawValue as UInt16)
    значения["CoreHID.HIDUsage.GameControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.GameControlsUsage.bump.rawValue as UInt16)
    значения["CoreHID.HIDUsage.GenericDesktopUsage.init(rawValue:UInt16)"] = String(HIDUsage.GenericDesktopUsage.applicationBreak.rawValue as UInt16)
    значения["CoreHID.HIDUsage.GenericDeviceControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.GenericDeviceControlsUsage.backgroundOrNonuserControls.rawValue as UInt16)
    значения["CoreHID.HIDUsage.HapticsUsage.init(rawValue:UInt16)"] = String(HIDUsage.HapticsUsage.autoTrigger.rawValue as UInt16)
    значения["CoreHID.HIDUsage.KeyboardOrKeypadUsage.init(rawValue:UInt16)"] = String(HIDUsage.KeyboardOrKeypadUsage.currencySubUnit.rawValue as UInt16)
    значения["CoreHID.HIDUsage.LEDUsage.init(rawValue:UInt16)"] = String(HIDUsage.LEDUsage.batteryLow.rawValue as UInt16)
    значения["CoreHID.HIDUsage.LightingAndIlluminationUsage.init(rawValue:UInt16)"] = String(HIDUsage.LightingAndIlluminationUsage.autonomousMode.rawValue as UInt16)
    значения["CoreHID.HIDUsage.MagneticStripeReaderUsage.init(rawValue:UInt16)"] = String(HIDUsage.MagneticStripeReaderUsage.msrDeviceReadOnly.rawValue as UInt16)
    значения["CoreHID.HIDUsage.MedicalInstrumentUsage.init(rawValue:UInt16)"] = String(HIDUsage.MedicalInstrumentUsage.cine.rawValue as UInt16)
    значения["CoreHID.HIDUsage.MonitorUsage.init(rawValue:UInt16)"] = String(HIDUsage.MonitorUsage.edidInformation.rawValue as UInt16)
    значения["CoreHID.HIDUsage.PhysicalInputDeviceUsage.init(rawValue:UInt16)"] = String(HIDUsage.PhysicalInputDeviceUsage.actuatorOverrideSwitch.rawValue as UInt16)
    значения["CoreHID.HIDUsage.PowerUsage.init(rawValue:UInt16)"] = String(HIDUsage.PowerUsage.activePower.rawValue as UInt16)
    значения["CoreHID.HIDUsage.SOCUsage.init(rawValue:UInt16)"] = String(HIDUsage.SOCUsage.fileOffsetInBytes.rawValue as UInt16)
    значения["CoreHID.HIDUsage.ScalesUsage.init(rawValue:UInt16)"] = String(HIDUsage.ScalesUsage.calibrationCount.rawValue as UInt16)
    значения["CoreHID.HIDUsage.SensorsUsage.init(rawValue:UInt16)"] = String(HIDUsage.SensorsUsage.accuracyDefault.rawValue as UInt16)
    значения["CoreHID.HIDUsage.SimulationControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.SimulationControlsUsage.accelerator.rawValue as UInt16)
    значения["CoreHID.HIDUsage.SportControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.SportControlsUsage.baseballBat.rawValue as UInt16)
    значения["CoreHID.HIDUsage.TelephonyDeviceUsage.init(rawValue:UInt16)"] = String(HIDUsage.TelephonyDeviceUsage.activateHandsetAudio.rawValue as UInt16)
    значения["CoreHID.HIDUsage.VESAVirtualControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.VESAVirtualControlsUsage.autoSizeCenter.rawValue as UInt16)
    значения["CoreHID.HIDUsage.VRControlsUsage.init(rawValue:UInt16)"] = String(HIDUsage.VRControlsUsage.animatronicDevice.rawValue as UInt16)
}
