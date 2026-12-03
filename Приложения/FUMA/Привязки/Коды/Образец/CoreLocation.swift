// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreLocation
import Foundation

@MainActor func примерCoreLocation(_ числа: inout [String: String]) {
    числа["CoreLocation.CLAccuracyAuthorization.init(rawValue:Int)"] = String(CLAccuracyAuthorization.fullAccuracy.rawValue as Int)
    числа["CoreLocation.CLActivityType.init(rawValue:Int)"] = String(CLActivityType.airborne.rawValue as Int)
    числа["CoreLocation.CLAuthorizationStatus.init(rawValue:Int32)"] = String(CLAuthorizationStatus.authorized.rawValue as Int32)
    числа["CoreLocation.CLDeviceOrientation.init(rawValue:Int32)"] = String(CLDeviceOrientation.faceDown.rawValue as Int32)
    числа["CoreLocation.CLError.Code.init(rawValue:Int)"] = String(CLError.Code.deferredAccuracyTooLow.rawValue as Int)
    числа["CoreLocation.CLProximity.init(rawValue:Int)"] = String(CLProximity.far.rawValue as Int)
    числа["CoreLocation.CLRegionState.init(rawValue:Int)"] = String(CLRegionState.inside.rawValue as Int)
}
