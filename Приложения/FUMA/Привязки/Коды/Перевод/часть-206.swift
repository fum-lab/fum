// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import hvf
@MainActor func часть19437(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.AxisExtremum.maximum()", { AxisExtremum.maximum } as @MainActor @Sendable () -> AxisExtremum)
    } else {
        try обработать("hvf.AxisExtremum.maximum()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.AxisExtremum.rawValue(AxisExtremum)", { $0.rawValue } as @MainActor @Sendable (AxisExtremum) -> Int)
    } else {
        try обработать("hvf.AxisExtremum.rawValue(AxisExtremum)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.AxisExtremum.init(rawValue:Int)", { AxisExtremum(rawValue: $0) } as @MainActor @Sendable (Int) -> AxisExtremum?)
    } else {
        try обработать("hvf.AxisExtremum.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.AxisExtremum.rawValue(AxisExtremum)", { $0.rawValue } as @MainActor @Sendable (AxisExtremum) -> Int)
    } else {
        try обработать("hvf.AxisExtremum.rawValue(AxisExtremum)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19443(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.PointCoordinate.xOrParallel()", { PointCoordinate.xOrParallel } as @MainActor @Sendable () -> PointCoordinate)
    } else {
        try обработать("hvf.PointCoordinate.xOrParallel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.PointCoordinate.rawValue(PointCoordinate)", { $0.rawValue } as @MainActor @Sendable (PointCoordinate) -> Int)
    } else {
        try обработать("hvf.PointCoordinate.rawValue(PointCoordinate)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19446(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.PointCoordinate.init(rawValue:Int)", { PointCoordinate(rawValue: $0) } as @MainActor @Sendable (Int) -> PointCoordinate?)
    } else {
        try обработать("hvf.PointCoordinate.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.PointCoordinate.rawValue(PointCoordinate)", { $0.rawValue } as @MainActor @Sendable (PointCoordinate) -> Int)
    } else {
        try обработать("hvf.PointCoordinate.rawValue(PointCoordinate)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19449(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentBlendType.corner()", { SegmentBlendType.corner } as @MainActor @Sendable () -> SegmentBlendType)
    } else {
        try обработать("hvf.SegmentBlendType.corner()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentBlendType.rawValue(SegmentBlendType)", { $0.rawValue } as @MainActor @Sendable (SegmentBlendType) -> UInt8)
    } else {
        try обработать("hvf.SegmentBlendType.rawValue(SegmentBlendType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19452(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentBlendType.init(rawValue:UInt8)", { SegmentBlendType(rawValue: $0) } as @MainActor @Sendable (UInt8) -> SegmentBlendType?)
    } else {
        try обработать("hvf.SegmentBlendType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentBlendType.rawValue(SegmentBlendType)", { $0.rawValue } as @MainActor @Sendable (SegmentBlendType) -> UInt8)
    } else {
        try обработать("hvf.SegmentBlendType.rawValue(SegmentBlendType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19455(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentPoint.off()", { SegmentPoint.off } as @MainActor @Sendable () -> SegmentPoint)
    } else {
        try обработать("hvf.SegmentPoint.off()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentPoint.rawValue(SegmentPoint)", { $0.rawValue } as @MainActor @Sendable (SegmentPoint) -> Int)
    } else {
        try обработать("hvf.SegmentPoint.rawValue(SegmentPoint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19458(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentPoint.init(rawValue:Int)", { SegmentPoint(rawValue: $0) } as @MainActor @Sendable (Int) -> SegmentPoint?)
    } else {
        try обработать("hvf.SegmentPoint.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "hvf.SegmentPoint.rawValue(SegmentPoint)", { $0.rawValue } as @MainActor @Sendable (SegmentPoint) -> Int)
    } else {
        try обработать("hvf.SegmentPoint.rawValue(SegmentPoint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
