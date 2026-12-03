// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import OpenCL
@MainActor func часть15873(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "OpenCL.clk_sampler_type.init(rawValue:UInt32)", { clk_sampler_type(rawValue: $0) } as @Sendable (UInt32) -> clk_sampler_type)
    } else {
        try обработать("OpenCL.clk_sampler_type.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "OpenCL.clk_sampler_type.rawValue(clk_sampler_type)", { $0.rawValue } as @Sendable (clk_sampler_type) -> UInt32)
    } else {
        try обработать("OpenCL.clk_sampler_type.rawValue(clk_sampler_type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
