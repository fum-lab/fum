// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MetalFX
@MainActor func часть10701(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetalFX.MTLFXSpatialScalerColorProcessingMode.hdr()", { MTLFXSpatialScalerColorProcessingMode.hdr } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode)
    } else {
        try обработать("MetalFX.MTLFXSpatialScalerColorProcessingMode.hdr()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetalFX.MTLFXSpatialScalerColorProcessingMode.rawValue(MTLFXSpatialScalerColorProcessingMode)", { $0.rawValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int)
    } else {
        try обработать("MetalFX.MTLFXSpatialScalerColorProcessingMode.rawValue(MTLFXSpatialScalerColorProcessingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть10704(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetalFX.MTLFXSpatialScalerColorProcessingMode.init(rawValue:Int)", { MTLFXSpatialScalerColorProcessingMode(rawValue: $0) } as @Sendable (Int) -> MTLFXSpatialScalerColorProcessingMode?)
    } else {
        try обработать("MetalFX.MTLFXSpatialScalerColorProcessingMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetalFX.MTLFXSpatialScalerColorProcessingMode.rawValue(MTLFXSpatialScalerColorProcessingMode)", { $0.rawValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int)
    } else {
        try обработать("MetalFX.MTLFXSpatialScalerColorProcessingMode.rawValue(MTLFXSpatialScalerColorProcessingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
