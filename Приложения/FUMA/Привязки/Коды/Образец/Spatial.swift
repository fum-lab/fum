// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Spatial

@MainActor func примерSpatial(_ значения: inout [String: String]) {
    значения["Spatial.Axis3D.init(rawValue:UInt32)"] = String(Axis3D.x.rawValue as UInt32)
    значения["Spatial.Dimension3DSet.init(rawValue:Int)"] = String(Dimension3DSet.all.rawValue as Int)
    значения["Spatial.EulerAngles.Order.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in EulerAngles.Order(rawValue: n).rawValue }
}
