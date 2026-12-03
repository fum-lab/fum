// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import hvf

@MainActor func примерhvf(_ числа: inout [String: String]) {
    числа["hvf.AxisExtremum.init(rawValue:Int)"] = String(AxisExtremum.maximum.rawValue as Int)
    числа["hvf.PointCoordinate.init(rawValue:Int)"] = String(PointCoordinate.xOrParallel.rawValue as Int)
    числа["hvf.SegmentBlendType.init(rawValue:UInt8)"] = String(SegmentBlendType.corner.rawValue as UInt8)
    числа["hvf.SegmentPoint.init(rawValue:Int)"] = String(SegmentPoint.off.rawValue as Int)
}
