// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import QuartzCore

@MainActor func примерQuartzCore(_ числа: inout [String: String]) {
    числа["QuartzCore.CAAutoresizingMask.init(rawValue:UInt32)"] = String(CAAutoresizingMask.layerHeightSizable.rawValue as UInt32)
    числа["QuartzCore.CAConstraintAttribute.init(rawValue:Int32)"] = String(CAConstraintAttribute.height.rawValue as Int32)
    числа["QuartzCore.CACornerMask.init(rawValue:UInt)"] = String(CACornerMask.layerMaxXMaxYCorner.rawValue as UInt)
    числа["QuartzCore.CAEdgeAntialiasingMask.init(rawValue:UInt32)"] = String(CAEdgeAntialiasingMask.layerBottomEdge.rawValue as UInt32)
}
