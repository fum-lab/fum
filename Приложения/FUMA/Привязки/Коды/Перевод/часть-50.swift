// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreHID
import Foundation
@MainActor func часть5022(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDReportID.init(rawValue:UInt8)", { HIDReportID(rawValue: $0) } as @Sendable (UInt8) -> HIDReportID?)
    } else {
        try обработать("CoreHID.HIDReportID.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDReportID.rawValue(HIDReportID)", { $0.rawValue } as @Sendable (HIDReportID) -> HIDReportID.RawValue)
    } else {
        try обработать("CoreHID.HIDReportID.rawValue(HIDReportID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5025(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ArcadeUsage.alarmInput()", { HIDUsage.ArcadeUsage.alarmInput } as @Sendable () -> HIDUsage.ArcadeUsage)
    } else {
        try обработать("CoreHID.HIDUsage.ArcadeUsage.alarmInput()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ArcadeUsage.rawValue(HIDUsage.ArcadeUsage)", { $0.rawValue } as @Sendable (HIDUsage.ArcadeUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ArcadeUsage.rawValue(HIDUsage.ArcadeUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5028(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ArcadeUsage.init(rawValue:UInt16)", { HIDUsage.ArcadeUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.ArcadeUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.ArcadeUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ArcadeUsage.rawValue(HIDUsage.ArcadeUsage)", { $0.rawValue } as @Sendable (HIDUsage.ArcadeUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ArcadeUsage.rawValue(HIDUsage.ArcadeUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5031(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.AuxiliaryDisplayUsage.alphanumericDisplay()", { HIDUsage.AuxiliaryDisplayUsage.alphanumericDisplay } as @Sendable () -> HIDUsage.AuxiliaryDisplayUsage)
    } else {
        try обработать("CoreHID.HIDUsage.AuxiliaryDisplayUsage.alphanumericDisplay()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.AuxiliaryDisplayUsage.rawValue(HIDUsage.AuxiliaryDisplayUsage)", { $0.rawValue } as @Sendable (HIDUsage.AuxiliaryDisplayUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.AuxiliaryDisplayUsage.rawValue(HIDUsage.AuxiliaryDisplayUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5034(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.AuxiliaryDisplayUsage.init(rawValue:UInt16)", { HIDUsage.AuxiliaryDisplayUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.AuxiliaryDisplayUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.AuxiliaryDisplayUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.AuxiliaryDisplayUsage.rawValue(HIDUsage.AuxiliaryDisplayUsage)", { $0.rawValue } as @Sendable (HIDUsage.AuxiliaryDisplayUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.AuxiliaryDisplayUsage.rawValue(HIDUsage.AuxiliaryDisplayUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5037(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BarcodeScannerUsage.activeTime()", { HIDUsage.BarcodeScannerUsage.activeTime } as @Sendable () -> HIDUsage.BarcodeScannerUsage)
    } else {
        try обработать("CoreHID.HIDUsage.BarcodeScannerUsage.activeTime()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BarcodeScannerUsage.rawValue(HIDUsage.BarcodeScannerUsage)", { $0.rawValue } as @Sendable (HIDUsage.BarcodeScannerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BarcodeScannerUsage.rawValue(HIDUsage.BarcodeScannerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5040(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BarcodeScannerUsage.init(rawValue:UInt16)", { HIDUsage.BarcodeScannerUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.BarcodeScannerUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.BarcodeScannerUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BarcodeScannerUsage.rawValue(HIDUsage.BarcodeScannerUsage)", { $0.rawValue } as @Sendable (HIDUsage.BarcodeScannerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BarcodeScannerUsage.rawValue(HIDUsage.BarcodeScannerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5043(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BatterySystemUsage.absoluteStateOfCharge()", { HIDUsage.BatterySystemUsage.absoluteStateOfCharge } as @Sendable () -> HIDUsage.BatterySystemUsage)
    } else {
        try обработать("CoreHID.HIDUsage.BatterySystemUsage.absoluteStateOfCharge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BatterySystemUsage.rawValue(HIDUsage.BatterySystemUsage)", { $0.rawValue } as @Sendable (HIDUsage.BatterySystemUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BatterySystemUsage.rawValue(HIDUsage.BatterySystemUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5046(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BatterySystemUsage.init(rawValue:UInt16)", { HIDUsage.BatterySystemUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.BatterySystemUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.BatterySystemUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BatterySystemUsage.rawValue(HIDUsage.BatterySystemUsage)", { $0.rawValue } as @Sendable (HIDUsage.BatterySystemUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BatterySystemUsage.rawValue(HIDUsage.BatterySystemUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5049(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BrailleDisplayUsage.brailleButtons()", { HIDUsage.BrailleDisplayUsage.brailleButtons } as @Sendable () -> HIDUsage.BrailleDisplayUsage)
    } else {
        try обработать("CoreHID.HIDUsage.BrailleDisplayUsage.brailleButtons()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BrailleDisplayUsage.rawValue(HIDUsage.BrailleDisplayUsage)", { $0.rawValue } as @Sendable (HIDUsage.BrailleDisplayUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BrailleDisplayUsage.rawValue(HIDUsage.BrailleDisplayUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5052(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BrailleDisplayUsage.init(rawValue:UInt16)", { HIDUsage.BrailleDisplayUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.BrailleDisplayUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.BrailleDisplayUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.BrailleDisplayUsage.rawValue(HIDUsage.BrailleDisplayUsage)", { $0.rawValue } as @Sendable (HIDUsage.BrailleDisplayUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.BrailleDisplayUsage.rawValue(HIDUsage.BrailleDisplayUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5055(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.CameraControlUsage.cameraAutoFocus()", { HIDUsage.CameraControlUsage.cameraAutoFocus } as @Sendable () -> HIDUsage.CameraControlUsage)
    } else {
        try обработать("CoreHID.HIDUsage.CameraControlUsage.cameraAutoFocus()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.CameraControlUsage.rawValue(HIDUsage.CameraControlUsage)", { $0.rawValue } as @Sendable (HIDUsage.CameraControlUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.CameraControlUsage.rawValue(HIDUsage.CameraControlUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5058(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.CameraControlUsage.init(rawValue:UInt16)", { HIDUsage.CameraControlUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.CameraControlUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.CameraControlUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.CameraControlUsage.rawValue(HIDUsage.CameraControlUsage)", { $0.rawValue } as @Sendable (HIDUsage.CameraControlUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.CameraControlUsage.rawValue(HIDUsage.CameraControlUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5061(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ConsumerUsage.acAddToCart()", { HIDUsage.ConsumerUsage.acAddToCart } as @Sendable () -> HIDUsage.ConsumerUsage)
    } else {
        try обработать("CoreHID.HIDUsage.ConsumerUsage.acAddToCart()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ConsumerUsage.rawValue(HIDUsage.ConsumerUsage)", { $0.rawValue } as @Sendable (HIDUsage.ConsumerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ConsumerUsage.rawValue(HIDUsage.ConsumerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5064(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ConsumerUsage.init(rawValue:UInt16)", { HIDUsage.ConsumerUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.ConsumerUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.ConsumerUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ConsumerUsage.rawValue(HIDUsage.ConsumerUsage)", { $0.rawValue } as @Sendable (HIDUsage.ConsumerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ConsumerUsage.rawValue(HIDUsage.ConsumerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5067(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.DigitizersUsage.altitude()", { HIDUsage.DigitizersUsage.altitude } as @Sendable () -> HIDUsage.DigitizersUsage)
    } else {
        try обработать("CoreHID.HIDUsage.DigitizersUsage.altitude()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.DigitizersUsage.rawValue(HIDUsage.DigitizersUsage)", { $0.rawValue } as @Sendable (HIDUsage.DigitizersUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.DigitizersUsage.rawValue(HIDUsage.DigitizersUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5070(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.DigitizersUsage.init(rawValue:UInt16)", { HIDUsage.DigitizersUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.DigitizersUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.DigitizersUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.DigitizersUsage.rawValue(HIDUsage.DigitizersUsage)", { $0.rawValue } as @Sendable (HIDUsage.DigitizersUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.DigitizersUsage.rawValue(HIDUsage.DigitizersUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5073(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.EyeAndHeadTrackersUsage.calibratedScreenHeight()", { HIDUsage.EyeAndHeadTrackersUsage.calibratedScreenHeight } as @Sendable () -> HIDUsage.EyeAndHeadTrackersUsage)
    } else {
        try обработать("CoreHID.HIDUsage.EyeAndHeadTrackersUsage.calibratedScreenHeight()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.EyeAndHeadTrackersUsage.rawValue(HIDUsage.EyeAndHeadTrackersUsage)", { $0.rawValue } as @Sendable (HIDUsage.EyeAndHeadTrackersUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.EyeAndHeadTrackersUsage.rawValue(HIDUsage.EyeAndHeadTrackersUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5076(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.EyeAndHeadTrackersUsage.init(rawValue:UInt16)", { HIDUsage.EyeAndHeadTrackersUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.EyeAndHeadTrackersUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.EyeAndHeadTrackersUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.EyeAndHeadTrackersUsage.rawValue(HIDUsage.EyeAndHeadTrackersUsage)", { $0.rawValue } as @Sendable (HIDUsage.EyeAndHeadTrackersUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.EyeAndHeadTrackersUsage.rawValue(HIDUsage.EyeAndHeadTrackersUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5079(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.FIDOAllianceUsage.inputReportData()", { HIDUsage.FIDOAllianceUsage.inputReportData } as @Sendable () -> HIDUsage.FIDOAllianceUsage)
    } else {
        try обработать("CoreHID.HIDUsage.FIDOAllianceUsage.inputReportData()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.FIDOAllianceUsage.rawValue(HIDUsage.FIDOAllianceUsage)", { $0.rawValue } as @Sendable (HIDUsage.FIDOAllianceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.FIDOAllianceUsage.rawValue(HIDUsage.FIDOAllianceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5082(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.FIDOAllianceUsage.init(rawValue:UInt16)", { HIDUsage.FIDOAllianceUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.FIDOAllianceUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.FIDOAllianceUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.FIDOAllianceUsage.rawValue(HIDUsage.FIDOAllianceUsage)", { $0.rawValue } as @Sendable (HIDUsage.FIDOAllianceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.FIDOAllianceUsage.rawValue(HIDUsage.FIDOAllianceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5085(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GameControlsUsage.bump()", { HIDUsage.GameControlsUsage.bump } as @Sendable () -> HIDUsage.GameControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.GameControlsUsage.bump()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GameControlsUsage.rawValue(HIDUsage.GameControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.GameControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GameControlsUsage.rawValue(HIDUsage.GameControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5088(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GameControlsUsage.init(rawValue:UInt16)", { HIDUsage.GameControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.GameControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.GameControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GameControlsUsage.rawValue(HIDUsage.GameControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.GameControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GameControlsUsage.rawValue(HIDUsage.GameControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5091(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDesktopUsage.applicationBreak()", { HIDUsage.GenericDesktopUsage.applicationBreak } as @Sendable () -> HIDUsage.GenericDesktopUsage)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDesktopUsage.applicationBreak()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDesktopUsage.rawValue(HIDUsage.GenericDesktopUsage)", { $0.rawValue } as @Sendable (HIDUsage.GenericDesktopUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDesktopUsage.rawValue(HIDUsage.GenericDesktopUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5094(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDesktopUsage.init(rawValue:UInt16)", { HIDUsage.GenericDesktopUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.GenericDesktopUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDesktopUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDesktopUsage.rawValue(HIDUsage.GenericDesktopUsage)", { $0.rawValue } as @Sendable (HIDUsage.GenericDesktopUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDesktopUsage.rawValue(HIDUsage.GenericDesktopUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5097(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDeviceControlsUsage.backgroundOrNonuserControls()", { HIDUsage.GenericDeviceControlsUsage.backgroundOrNonuserControls } as @Sendable () -> HIDUsage.GenericDeviceControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDeviceControlsUsage.backgroundOrNonuserControls()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDeviceControlsUsage.rawValue(HIDUsage.GenericDeviceControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.GenericDeviceControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDeviceControlsUsage.rawValue(HIDUsage.GenericDeviceControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5100(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDeviceControlsUsage.init(rawValue:UInt16)", { HIDUsage.GenericDeviceControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.GenericDeviceControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDeviceControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.GenericDeviceControlsUsage.rawValue(HIDUsage.GenericDeviceControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.GenericDeviceControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.GenericDeviceControlsUsage.rawValue(HIDUsage.GenericDeviceControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5103(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.HapticsUsage.autoTrigger()", { HIDUsage.HapticsUsage.autoTrigger } as @Sendable () -> HIDUsage.HapticsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.HapticsUsage.autoTrigger()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.HapticsUsage.rawValue(HIDUsage.HapticsUsage)", { $0.rawValue } as @Sendable (HIDUsage.HapticsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.HapticsUsage.rawValue(HIDUsage.HapticsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5106(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.HapticsUsage.init(rawValue:UInt16)", { HIDUsage.HapticsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.HapticsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.HapticsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.HapticsUsage.rawValue(HIDUsage.HapticsUsage)", { $0.rawValue } as @Sendable (HIDUsage.HapticsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.HapticsUsage.rawValue(HIDUsage.HapticsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5109(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.KeyboardOrKeypadUsage.currencySubUnit()", { HIDUsage.KeyboardOrKeypadUsage.currencySubUnit } as @Sendable () -> HIDUsage.KeyboardOrKeypadUsage)
    } else {
        try обработать("CoreHID.HIDUsage.KeyboardOrKeypadUsage.currencySubUnit()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.KeyboardOrKeypadUsage.rawValue(HIDUsage.KeyboardOrKeypadUsage)", { $0.rawValue } as @Sendable (HIDUsage.KeyboardOrKeypadUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.KeyboardOrKeypadUsage.rawValue(HIDUsage.KeyboardOrKeypadUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5112(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.KeyboardOrKeypadUsage.init(rawValue:UInt16)", { HIDUsage.KeyboardOrKeypadUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.KeyboardOrKeypadUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.KeyboardOrKeypadUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.KeyboardOrKeypadUsage.rawValue(HIDUsage.KeyboardOrKeypadUsage)", { $0.rawValue } as @Sendable (HIDUsage.KeyboardOrKeypadUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.KeyboardOrKeypadUsage.rawValue(HIDUsage.KeyboardOrKeypadUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5115(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LEDUsage.batteryLow()", { HIDUsage.LEDUsage.batteryLow } as @Sendable () -> HIDUsage.LEDUsage)
    } else {
        try обработать("CoreHID.HIDUsage.LEDUsage.batteryLow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LEDUsage.rawValue(HIDUsage.LEDUsage)", { $0.rawValue } as @Sendable (HIDUsage.LEDUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.LEDUsage.rawValue(HIDUsage.LEDUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5118(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LEDUsage.init(rawValue:UInt16)", { HIDUsage.LEDUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.LEDUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.LEDUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LEDUsage.rawValue(HIDUsage.LEDUsage)", { $0.rawValue } as @Sendable (HIDUsage.LEDUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.LEDUsage.rawValue(HIDUsage.LEDUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5121(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LightingAndIlluminationUsage.autonomousMode()", { HIDUsage.LightingAndIlluminationUsage.autonomousMode } as @Sendable () -> HIDUsage.LightingAndIlluminationUsage)
    } else {
        try обработать("CoreHID.HIDUsage.LightingAndIlluminationUsage.autonomousMode()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LightingAndIlluminationUsage.rawValue(HIDUsage.LightingAndIlluminationUsage)", { $0.rawValue } as @Sendable (HIDUsage.LightingAndIlluminationUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.LightingAndIlluminationUsage.rawValue(HIDUsage.LightingAndIlluminationUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5124(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LightingAndIlluminationUsage.init(rawValue:UInt16)", { HIDUsage.LightingAndIlluminationUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.LightingAndIlluminationUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.LightingAndIlluminationUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.LightingAndIlluminationUsage.rawValue(HIDUsage.LightingAndIlluminationUsage)", { $0.rawValue } as @Sendable (HIDUsage.LightingAndIlluminationUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.LightingAndIlluminationUsage.rawValue(HIDUsage.LightingAndIlluminationUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5127(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MagneticStripeReaderUsage.msrDeviceReadOnly()", { HIDUsage.MagneticStripeReaderUsage.msrDeviceReadOnly } as @Sendable () -> HIDUsage.MagneticStripeReaderUsage)
    } else {
        try обработать("CoreHID.HIDUsage.MagneticStripeReaderUsage.msrDeviceReadOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MagneticStripeReaderUsage.rawValue(HIDUsage.MagneticStripeReaderUsage)", { $0.rawValue } as @Sendable (HIDUsage.MagneticStripeReaderUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MagneticStripeReaderUsage.rawValue(HIDUsage.MagneticStripeReaderUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5130(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MagneticStripeReaderUsage.init(rawValue:UInt16)", { HIDUsage.MagneticStripeReaderUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.MagneticStripeReaderUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.MagneticStripeReaderUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MagneticStripeReaderUsage.rawValue(HIDUsage.MagneticStripeReaderUsage)", { $0.rawValue } as @Sendable (HIDUsage.MagneticStripeReaderUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MagneticStripeReaderUsage.rawValue(HIDUsage.MagneticStripeReaderUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5133(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MedicalInstrumentUsage.cine()", { HIDUsage.MedicalInstrumentUsage.cine } as @Sendable () -> HIDUsage.MedicalInstrumentUsage)
    } else {
        try обработать("CoreHID.HIDUsage.MedicalInstrumentUsage.cine()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MedicalInstrumentUsage.rawValue(HIDUsage.MedicalInstrumentUsage)", { $0.rawValue } as @Sendable (HIDUsage.MedicalInstrumentUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MedicalInstrumentUsage.rawValue(HIDUsage.MedicalInstrumentUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5136(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MedicalInstrumentUsage.init(rawValue:UInt16)", { HIDUsage.MedicalInstrumentUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.MedicalInstrumentUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.MedicalInstrumentUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MedicalInstrumentUsage.rawValue(HIDUsage.MedicalInstrumentUsage)", { $0.rawValue } as @Sendable (HIDUsage.MedicalInstrumentUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MedicalInstrumentUsage.rawValue(HIDUsage.MedicalInstrumentUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5139(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MonitorUsage.edidInformation()", { HIDUsage.MonitorUsage.edidInformation } as @Sendable () -> HIDUsage.MonitorUsage)
    } else {
        try обработать("CoreHID.HIDUsage.MonitorUsage.edidInformation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MonitorUsage.rawValue(HIDUsage.MonitorUsage)", { $0.rawValue } as @Sendable (HIDUsage.MonitorUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MonitorUsage.rawValue(HIDUsage.MonitorUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5142(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MonitorUsage.init(rawValue:UInt16)", { HIDUsage.MonitorUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.MonitorUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.MonitorUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.MonitorUsage.rawValue(HIDUsage.MonitorUsage)", { $0.rawValue } as @Sendable (HIDUsage.MonitorUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.MonitorUsage.rawValue(HIDUsage.MonitorUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5145(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PhysicalInputDeviceUsage.actuatorOverrideSwitch()", { HIDUsage.PhysicalInputDeviceUsage.actuatorOverrideSwitch } as @Sendable () -> HIDUsage.PhysicalInputDeviceUsage)
    } else {
        try обработать("CoreHID.HIDUsage.PhysicalInputDeviceUsage.actuatorOverrideSwitch()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PhysicalInputDeviceUsage.rawValue(HIDUsage.PhysicalInputDeviceUsage)", { $0.rawValue } as @Sendable (HIDUsage.PhysicalInputDeviceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.PhysicalInputDeviceUsage.rawValue(HIDUsage.PhysicalInputDeviceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5148(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PhysicalInputDeviceUsage.init(rawValue:UInt16)", { HIDUsage.PhysicalInputDeviceUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.PhysicalInputDeviceUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.PhysicalInputDeviceUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PhysicalInputDeviceUsage.rawValue(HIDUsage.PhysicalInputDeviceUsage)", { $0.rawValue } as @Sendable (HIDUsage.PhysicalInputDeviceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.PhysicalInputDeviceUsage.rawValue(HIDUsage.PhysicalInputDeviceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5151(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PowerUsage.activePower()", { HIDUsage.PowerUsage.activePower } as @Sendable () -> HIDUsage.PowerUsage)
    } else {
        try обработать("CoreHID.HIDUsage.PowerUsage.activePower()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PowerUsage.rawValue(HIDUsage.PowerUsage)", { $0.rawValue } as @Sendable (HIDUsage.PowerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.PowerUsage.rawValue(HIDUsage.PowerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5154(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PowerUsage.init(rawValue:UInt16)", { HIDUsage.PowerUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.PowerUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.PowerUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.PowerUsage.rawValue(HIDUsage.PowerUsage)", { $0.rawValue } as @Sendable (HIDUsage.PowerUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.PowerUsage.rawValue(HIDUsage.PowerUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5157(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SOCUsage.fileOffsetInBytes()", { HIDUsage.SOCUsage.fileOffsetInBytes } as @Sendable () -> HIDUsage.SOCUsage)
    } else {
        try обработать("CoreHID.HIDUsage.SOCUsage.fileOffsetInBytes()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SOCUsage.rawValue(HIDUsage.SOCUsage)", { $0.rawValue } as @Sendable (HIDUsage.SOCUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SOCUsage.rawValue(HIDUsage.SOCUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5160(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SOCUsage.init(rawValue:UInt16)", { HIDUsage.SOCUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.SOCUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.SOCUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SOCUsage.rawValue(HIDUsage.SOCUsage)", { $0.rawValue } as @Sendable (HIDUsage.SOCUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SOCUsage.rawValue(HIDUsage.SOCUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5163(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ScalesUsage.calibrationCount()", { HIDUsage.ScalesUsage.calibrationCount } as @Sendable () -> HIDUsage.ScalesUsage)
    } else {
        try обработать("CoreHID.HIDUsage.ScalesUsage.calibrationCount()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ScalesUsage.rawValue(HIDUsage.ScalesUsage)", { $0.rawValue } as @Sendable (HIDUsage.ScalesUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ScalesUsage.rawValue(HIDUsage.ScalesUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5166(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ScalesUsage.init(rawValue:UInt16)", { HIDUsage.ScalesUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.ScalesUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.ScalesUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.ScalesUsage.rawValue(HIDUsage.ScalesUsage)", { $0.rawValue } as @Sendable (HIDUsage.ScalesUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.ScalesUsage.rawValue(HIDUsage.ScalesUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5169(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SensorsUsage.accuracyDefault()", { HIDUsage.SensorsUsage.accuracyDefault } as @Sendable () -> HIDUsage.SensorsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.SensorsUsage.accuracyDefault()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SensorsUsage.rawValue(HIDUsage.SensorsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SensorsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SensorsUsage.rawValue(HIDUsage.SensorsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5172(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SensorsUsage.init(rawValue:UInt16)", { HIDUsage.SensorsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.SensorsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.SensorsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SensorsUsage.rawValue(HIDUsage.SensorsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SensorsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SensorsUsage.rawValue(HIDUsage.SensorsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5175(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SimulationControlsUsage.accelerator()", { HIDUsage.SimulationControlsUsage.accelerator } as @Sendable () -> HIDUsage.SimulationControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.SimulationControlsUsage.accelerator()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SimulationControlsUsage.rawValue(HIDUsage.SimulationControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SimulationControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SimulationControlsUsage.rawValue(HIDUsage.SimulationControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5178(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SimulationControlsUsage.init(rawValue:UInt16)", { HIDUsage.SimulationControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.SimulationControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.SimulationControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SimulationControlsUsage.rawValue(HIDUsage.SimulationControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SimulationControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SimulationControlsUsage.rawValue(HIDUsage.SimulationControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5181(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SportControlsUsage.baseballBat()", { HIDUsage.SportControlsUsage.baseballBat } as @Sendable () -> HIDUsage.SportControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.SportControlsUsage.baseballBat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SportControlsUsage.rawValue(HIDUsage.SportControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SportControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SportControlsUsage.rawValue(HIDUsage.SportControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5184(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SportControlsUsage.init(rawValue:UInt16)", { HIDUsage.SportControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.SportControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.SportControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.SportControlsUsage.rawValue(HIDUsage.SportControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.SportControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.SportControlsUsage.rawValue(HIDUsage.SportControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5187(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.TelephonyDeviceUsage.activateHandsetAudio()", { HIDUsage.TelephonyDeviceUsage.activateHandsetAudio } as @Sendable () -> HIDUsage.TelephonyDeviceUsage)
    } else {
        try обработать("CoreHID.HIDUsage.TelephonyDeviceUsage.activateHandsetAudio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.TelephonyDeviceUsage.rawValue(HIDUsage.TelephonyDeviceUsage)", { $0.rawValue } as @Sendable (HIDUsage.TelephonyDeviceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.TelephonyDeviceUsage.rawValue(HIDUsage.TelephonyDeviceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5190(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.TelephonyDeviceUsage.init(rawValue:UInt16)", { HIDUsage.TelephonyDeviceUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.TelephonyDeviceUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.TelephonyDeviceUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.TelephonyDeviceUsage.rawValue(HIDUsage.TelephonyDeviceUsage)", { $0.rawValue } as @Sendable (HIDUsage.TelephonyDeviceUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.TelephonyDeviceUsage.rawValue(HIDUsage.TelephonyDeviceUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5193(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VESAVirtualControlsUsage.autoSizeCenter()", { HIDUsage.VESAVirtualControlsUsage.autoSizeCenter } as @Sendable () -> HIDUsage.VESAVirtualControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.VESAVirtualControlsUsage.autoSizeCenter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VESAVirtualControlsUsage.rawValue(HIDUsage.VESAVirtualControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.VESAVirtualControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.VESAVirtualControlsUsage.rawValue(HIDUsage.VESAVirtualControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5196(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VESAVirtualControlsUsage.init(rawValue:UInt16)", { HIDUsage.VESAVirtualControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.VESAVirtualControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.VESAVirtualControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VESAVirtualControlsUsage.rawValue(HIDUsage.VESAVirtualControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.VESAVirtualControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.VESAVirtualControlsUsage.rawValue(HIDUsage.VESAVirtualControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5199(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VRControlsUsage.animatronicDevice()", { HIDUsage.VRControlsUsage.animatronicDevice } as @Sendable () -> HIDUsage.VRControlsUsage)
    } else {
        try обработать("CoreHID.HIDUsage.VRControlsUsage.animatronicDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VRControlsUsage.rawValue(HIDUsage.VRControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.VRControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.VRControlsUsage.rawValue(HIDUsage.VRControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5202(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VRControlsUsage.init(rawValue:UInt16)", { HIDUsage.VRControlsUsage(rawValue: $0) } as @Sendable (UInt16) -> HIDUsage.VRControlsUsage?)
    } else {
        try обработать("CoreHID.HIDUsage.VRControlsUsage.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreHID.HIDUsage.VRControlsUsage.rawValue(HIDUsage.VRControlsUsage)", { $0.rawValue } as @Sendable (HIDUsage.VRControlsUsage) -> UInt16)
    } else {
        try обработать("CoreHID.HIDUsage.VRControlsUsage.rawValue(HIDUsage.VRControlsUsage)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
