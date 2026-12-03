// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Compression
import Foundation
@MainActor func часть4125(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_algorithm.init(rawValue:UInt32)", { compression_algorithm(rawValue: $0) } as @Sendable (UInt32) -> compression_algorithm)
    } else {
        try обработать("Compression.compression_algorithm.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_algorithm.rawValue(compression_algorithm)", { $0.rawValue } as @Sendable (compression_algorithm) -> UInt32)
    } else {
        try обработать("Compression.compression_algorithm.rawValue(compression_algorithm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4128(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_status.init(rawValue:Int32)", { compression_status(rawValue: $0) } as @Sendable (Int32) -> compression_status)
    } else {
        try обработать("Compression.compression_status.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_status.rawValue(compression_status)", { $0.rawValue } as @Sendable (compression_status) -> Int32)
    } else {
        try обработать("Compression.compression_status.rawValue(compression_status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4131(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_stream_flags.init(rawValue:UInt32)", { compression_stream_flags(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_flags)
    } else {
        try обработать("Compression.compression_stream_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_stream_flags.rawValue(compression_stream_flags)", { $0.rawValue } as @Sendable (compression_stream_flags) -> UInt32)
    } else {
        try обработать("Compression.compression_stream_flags.rawValue(compression_stream_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4134(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_stream_operation.init(rawValue:UInt32)", { compression_stream_operation(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_operation)
    } else {
        try обработать("Compression.compression_stream_operation.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Compression.compression_stream_operation.rawValue(compression_stream_operation)", { $0.rawValue } as @Sendable (compression_stream_operation) -> UInt32)
    } else {
        try обработать("Compression.compression_stream_operation.rawValue(compression_stream_operation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
