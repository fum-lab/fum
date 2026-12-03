// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Accelerate
import Foundation
@MainActor func часть702(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.II()", { vDSP_DCT_Type.II } as @Sendable () -> vDSP_DCT_Type)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.II()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)", { $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть705(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.init(rawValue:Int32)", { vDSP_DCT_Type(rawValue: $0) } as @Sendable (Int32) -> vDSP_DCT_Type?)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)", { $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть708(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.FORWARD()", { vDSP_DFT_Direction.FORWARD } as @Sendable () -> vDSP_DFT_Direction)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.FORWARD()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)", { $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть711(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.init(rawValue:Int32)", { vDSP_DFT_Direction(rawValue: $0) } as @Sendable (Int32) -> vDSP_DFT_Direction?)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)", { $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
