// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Spatial

@MainActor func примерSpatial(_ числа: inout [String: String]) {
    числа["Spatial.Axis3D.init(rawValue:UInt32)"] = String(Axis3D.x.rawValue as UInt32)
    числа["Spatial.Dimension3DSet.init(rawValue:Int)"] = String(Dimension3DSet.all.rawValue as Int)
    числа["Spatial.EulerAngles.Order.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in EulerAngles.Order(rawValue: n).rawValue }
}
