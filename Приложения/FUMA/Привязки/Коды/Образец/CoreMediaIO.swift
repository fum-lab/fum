// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMediaIO
import Foundation

@MainActor func примерCoreMediaIO(_ значения: inout [String: String]) {
    значения["CoreMediaIO.CMIOExtensionProperty.init(rawValue:String)"] = String(CMIOExtensionProperty.deviceCanBeDefaultInputDevice.rawValue as String)
    значения["CoreMediaIO.CMIOExtensionStream.ClockType.init(rawValue:Int)"] = String(CMIOExtensionStream.ClockType.custom.rawValue as Int)
    значения["CoreMediaIO.CMIOExtensionStream.Direction.init(rawValue:Int)"] = String(CMIOExtensionStream.Direction.sink.rawValue as Int)
    значения["CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.init(rawValue:UInt32)"] = String(CMIOExtensionStream.DiscontinuityFlags.sampleDropped.rawValue as UInt32)
}
