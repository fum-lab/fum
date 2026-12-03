// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Spatial
@MainActor func часть17958(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Axis3D.x()", { Axis3D.x } as @Sendable () -> Axis3D)
    } else {
        try обработать("Spatial.Axis3D.x()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Axis3D.rawValue(Axis3D)", { $0.rawValue } as @Sendable (Axis3D) -> UInt32)
    } else {
        try обработать("Spatial.Axis3D.rawValue(Axis3D)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17961(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Axis3D.init(rawValue:UInt32)", { Axis3D(rawValue: $0) } as @Sendable (UInt32) -> Axis3D)
    } else {
        try обработать("Spatial.Axis3D.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Axis3D.rawValue(Axis3D)", { $0.rawValue } as @Sendable (Axis3D) -> UInt32)
    } else {
        try обработать("Spatial.Axis3D.rawValue(Axis3D)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17964(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Dimension3DSet.all()", { Dimension3DSet.all } as @MainActor @Sendable () -> Dimension3DSet)
    } else {
        try обработать("Spatial.Dimension3DSet.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Dimension3DSet.rawValue(Dimension3DSet)", { $0.rawValue } as @MainActor @Sendable (Dimension3DSet) -> Int)
    } else {
        try обработать("Spatial.Dimension3DSet.rawValue(Dimension3DSet)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17967(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Dimension3DSet.init(rawValue:Int)", { Dimension3DSet(rawValue: $0) } as @MainActor @Sendable (Int) -> Dimension3DSet)
    } else {
        try обработать("Spatial.Dimension3DSet.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.Dimension3DSet.rawValue(Dimension3DSet)", { $0.rawValue } as @MainActor @Sendable (Dimension3DSet) -> Int)
    } else {
        try обработать("Spatial.Dimension3DSet.rawValue(Dimension3DSet)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17970(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.EulerAngles.Order.init(rawValue:UInt32)", { EulerAngles.Order(rawValue: $0) } as @Sendable (UInt32) -> EulerAngles.Order)
    } else {
        try обработать("Spatial.EulerAngles.Order.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Spatial.EulerAngles.Order.rawValue(EulerAngles.Order)", { $0.rawValue } as @Sendable (EulerAngles.Order) -> UInt32)
    } else {
        try обработать("Spatial.EulerAngles.Order.rawValue(EulerAngles.Order)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
