// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreLocation
import Foundation

@MainActor func примерCoreLocation(_ значения: inout [String: String]) {
    значения["CoreLocation.CLAccuracyAuthorization.init(rawValue:Int)"] = String(CLAccuracyAuthorization.fullAccuracy.rawValue as Int)
    значения["CoreLocation.CLActivityType.init(rawValue:Int)"] = String(CLActivityType.airborne.rawValue as Int)
    значения["CoreLocation.CLAuthorizationStatus.init(rawValue:Int32)"] = String(CLAuthorizationStatus.authorized.rawValue as Int32)
    значения["CoreLocation.CLDeviceOrientation.init(rawValue:Int32)"] = String(CLDeviceOrientation.faceDown.rawValue as Int32)
    значения["CoreLocation.CLError.Code.init(rawValue:Int)"] = String(CLError.Code.deferredAccuracyTooLow.rawValue as Int)
    значения["CoreLocation.CLProximity.init(rawValue:Int)"] = String(CLProximity.far.rawValue as Int)
    значения["CoreLocation.CLRegionState.init(rawValue:Int)"] = String(CLRegionState.inside.rawValue as Int)
}
