// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreMediaIO
import Foundation

@MainActor func примерCoreMediaIO(_ числа: inout [String: String]) {
    числа["CoreMediaIO.CMIOExtensionStream.ClockType.init(rawValue:Int)"] = String(CMIOExtensionStream.ClockType.custom.rawValue as Int)
    числа["CoreMediaIO.CMIOExtensionStream.Direction.init(rawValue:Int)"] = String(CMIOExtensionStream.Direction.sink.rawValue as Int)
    числа["CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.init(rawValue:UInt32)"] = String(CMIOExtensionStream.DiscontinuityFlags.sampleDropped.rawValue as UInt32)
}
