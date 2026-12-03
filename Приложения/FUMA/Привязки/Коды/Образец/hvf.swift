// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import hvf

@MainActor func примерhvf(_ значения: inout [String: String]) {
    значения["hvf.AxisExtremum.init(rawValue:Int)"] = String(AxisExtremum.maximum.rawValue as Int)
    значения["hvf.PointCoordinate.init(rawValue:Int)"] = String(PointCoordinate.xOrParallel.rawValue as Int)
    значения["hvf.SegmentBlendType.init(rawValue:UInt8)"] = String(SegmentBlendType.corner.rawValue as UInt8)
    значения["hvf.SegmentPoint.init(rawValue:Int)"] = String(SegmentPoint.off.rawValue as Int)
}
