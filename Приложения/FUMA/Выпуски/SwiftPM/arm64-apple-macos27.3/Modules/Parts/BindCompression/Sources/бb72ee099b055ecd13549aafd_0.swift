// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Compression
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb72ee099b055ecd13549aafd_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("Compression.Algorithm.!=(Algorithm,Algorithm)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (Algorithm, Algorithm) -> Bool", { $0 != $1 } as @MainActor @Sendable (Algorithm, Algorithm) -> Bool, главныйАктор: true)
        добавить("Compression.Algorithm.allCases()", "[Algorithm]", "{ Algorithm.allCases } as @MainActor @Sendable () -> [Algorithm]", { Algorithm.allCases } as @MainActor @Sendable () -> [Algorithm], главныйАктор: true)
        добавить("Compression.Algorithm.brotli()", "Algorithm", "{ Algorithm.brotli } as @MainActor @Sendable () -> Algorithm", { Algorithm.brotli } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.hashValue(Algorithm)", "Int", "{ $0.hashValue } as @MainActor @Sendable (Algorithm) -> Int", { $0.hashValue } as @MainActor @Sendable (Algorithm) -> Int, главныйАктор: true)
        добавить("Compression.Algorithm.init(rawValue:compression_algorithm)", "Algorithm?", "{ Algorithm(rawValue: $0) } as @MainActor @Sendable (compression_algorithm) -> Algorithm?", { Algorithm(rawValue: $0) } as @MainActor @Sendable (compression_algorithm) -> Algorithm?, главныйАктор: true)
        добавить("Compression.Algorithm.lz4()", "Algorithm", "{ Algorithm.lz4 } as @MainActor @Sendable () -> Algorithm", { Algorithm.lz4 } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.lzbitmap()", "Algorithm", "{ Algorithm.lzbitmap } as @MainActor @Sendable () -> Algorithm", { Algorithm.lzbitmap } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.lzfse()", "Algorithm", "{ Algorithm.lzfse } as @MainActor @Sendable () -> Algorithm", { Algorithm.lzfse } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.lzma()", "Algorithm", "{ Algorithm.lzma } as @MainActor @Sendable () -> Algorithm", { Algorithm.lzma } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.rawValue(Algorithm)", "compression_algorithm", "{ $0.rawValue } as @MainActor @Sendable (Algorithm) -> compression_algorithm", { $0.rawValue } as @MainActor @Sendable (Algorithm) -> compression_algorithm, главныйАктор: true)
        добавить("Compression.Algorithm.zlib()", "Algorithm", "{ Algorithm.zlib } as @MainActor @Sendable () -> Algorithm", { Algorithm.zlib } as @MainActor @Sendable () -> Algorithm, главныйАктор: true)
        добавить("Compression.COMPRESSION_BROTLI() get", "compression_algorithm", "{ Compression.COMPRESSION_BROTLI } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_BROTLI } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZ4() get", "compression_algorithm", "{ Compression.COMPRESSION_LZ4 } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZ4 } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZ4_RAW() get", "compression_algorithm", "{ Compression.COMPRESSION_LZ4_RAW } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZ4_RAW } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZBITMAP() get", "compression_algorithm", "{ Compression.COMPRESSION_LZBITMAP } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZBITMAP } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZFSE() get", "compression_algorithm", "{ Compression.COMPRESSION_LZFSE } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZFSE } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZMA() get", "compression_algorithm", "{ Compression.COMPRESSION_LZMA } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZMA } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZMESH() get", "compression_algorithm", "{ Compression.COMPRESSION_LZMESH } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZMESH } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_LZRAVEN() get", "compression_algorithm", "{ Compression.COMPRESSION_LZRAVEN } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_LZRAVEN } as @Sendable () -> compression_algorithm)
        добавить("Compression.COMPRESSION_STATUS_END() get", "compression_status", "{ Compression.COMPRESSION_STATUS_END } as @Sendable () -> compression_status", { Compression.COMPRESSION_STATUS_END } as @Sendable () -> compression_status)
        добавить("Compression.COMPRESSION_STATUS_ERROR() get", "compression_status", "{ Compression.COMPRESSION_STATUS_ERROR } as @Sendable () -> compression_status", { Compression.COMPRESSION_STATUS_ERROR } as @Sendable () -> compression_status)
        добавить("Compression.COMPRESSION_STATUS_OK() get", "compression_status", "{ Compression.COMPRESSION_STATUS_OK } as @Sendable () -> compression_status", { Compression.COMPRESSION_STATUS_OK } as @Sendable () -> compression_status)
        добавить("Compression.COMPRESSION_STREAM_DECODE() get", "compression_stream_operation", "{ Compression.COMPRESSION_STREAM_DECODE } as @Sendable () -> compression_stream_operation", { Compression.COMPRESSION_STREAM_DECODE } as @Sendable () -> compression_stream_operation)
        добавить("Compression.COMPRESSION_STREAM_ENCODE() get", "compression_stream_operation", "{ Compression.COMPRESSION_STREAM_ENCODE } as @Sendable () -> compression_stream_operation", { Compression.COMPRESSION_STREAM_ENCODE } as @Sendable () -> compression_stream_operation)
        добавить("Compression.COMPRESSION_STREAM_FINALIZE() get", "compression_stream_flags", "{ Compression.COMPRESSION_STREAM_FINALIZE } as @Sendable () -> compression_stream_flags", { Compression.COMPRESSION_STREAM_FINALIZE } as @Sendable () -> compression_stream_flags)
        добавить("Compression.COMPRESSION_ZLIB() get", "compression_algorithm", "{ Compression.COMPRESSION_ZLIB } as @Sendable () -> compression_algorithm", { Compression.COMPRESSION_ZLIB } as @Sendable () -> compression_algorithm)
        добавить("Compression.FilterError.!=(FilterError,FilterError)", "Bool", "{ $0 != $1 } as @Sendable (FilterError, FilterError) -> Bool", { $0 != $1 } as @Sendable (FilterError, FilterError) -> Bool)
        добавить("Compression.FilterError.==(FilterError,FilterError)", "Bool", "{ $0 == $1 } as @Sendable (FilterError, FilterError) -> Bool", { $0 == $1 } as @Sendable (FilterError, FilterError) -> Bool)
        добавить("Compression.FilterError.hashValue(FilterError)", "Int", "{ $0.hashValue } as @Sendable (FilterError) -> Int", { $0.hashValue } as @Sendable (FilterError) -> Int)
        добавить("Compression.FilterError.invalidData()", "FilterError", "{ FilterError.invalidData } as @Sendable () -> FilterError", { FilterError.invalidData } as @Sendable () -> FilterError)
        добавить("Compression.FilterError.invalidState()", "FilterError", "{ FilterError.invalidState } as @Sendable () -> FilterError", { FilterError.invalidState } as @Sendable () -> FilterError)
        добавить("Compression.FilterError.localizedDescription(FilterError)", "String", "{ $0.localizedDescription } as @Sendable (FilterError) -> String", { $0.localizedDescription } as @Sendable (FilterError) -> String)
        добавить("Compression.FilterOperation.!=(FilterOperation,FilterOperation)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (FilterOperation, FilterOperation) -> Bool", { $0 != $1 } as @MainActor @Sendable (FilterOperation, FilterOperation) -> Bool, главныйАктор: true)
        добавить("Compression.FilterOperation.compress()", "FilterOperation", "{ FilterOperation.compress } as @MainActor @Sendable () -> FilterOperation", { FilterOperation.compress } as @MainActor @Sendable () -> FilterOperation, главныйАктор: true)
        добавить("Compression.FilterOperation.decompress()", "FilterOperation", "{ FilterOperation.decompress } as @MainActor @Sendable () -> FilterOperation", { FilterOperation.decompress } as @MainActor @Sendable () -> FilterOperation, главныйАктор: true)
        добавить("Compression.FilterOperation.hashValue(FilterOperation)", "Int", "{ $0.hashValue } as @MainActor @Sendable (FilterOperation) -> Int", { $0.hashValue } as @MainActor @Sendable (FilterOperation) -> Int, главныйАктор: true)
        добавить("Compression.FilterOperation.init(rawValue:compression_stream_operation)", "FilterOperation?", "{ FilterOperation(rawValue: $0) } as @MainActor @Sendable (compression_stream_operation) -> FilterOperation?", { FilterOperation(rawValue: $0) } as @MainActor @Sendable (compression_stream_operation) -> FilterOperation?, главныйАктор: true)
        добавить("Compression.FilterOperation.rawValue(FilterOperation)", "compression_stream_operation", "{ $0.rawValue } as @MainActor @Sendable (FilterOperation) -> compression_stream_operation", { $0.rawValue } as @MainActor @Sendable (FilterOperation) -> compression_stream_operation, главныйАктор: true)
        добавить("Compression.OutputFilter.finalize(OutputFilter) throws", "Void", "{ try $0.finalize() } as @MainActor @Sendable (OutputFilter) throws -> Void", { try $0.finalize() } as @MainActor @Sendable (OutputFilter) throws -> Void, главныйАктор: true)
        добавить("Compression.compression_algorithm.!=(compression_algorithm,compression_algorithm)", "Bool", "{ $0 != $1 } as @Sendable (compression_algorithm, compression_algorithm) -> Bool", { $0 != $1 } as @Sendable (compression_algorithm, compression_algorithm) -> Bool)
        добавить("Compression.compression_algorithm.hashValue(compression_algorithm)", "Int", "{ $0.hashValue } as @Sendable (compression_algorithm) -> Int", { $0.hashValue } as @Sendable (compression_algorithm) -> Int)
        добавить("Compression.compression_algorithm.init(UInt32)", "compression_algorithm", "{ compression_algorithm($0) } as @Sendable (UInt32) -> compression_algorithm", { compression_algorithm($0) } as @Sendable (UInt32) -> compression_algorithm)
        добавить("Compression.compression_algorithm.init(rawValue:UInt32)", "compression_algorithm", "{ compression_algorithm(rawValue: $0) } as @Sendable (UInt32) -> compression_algorithm", { compression_algorithm(rawValue: $0) } as @Sendable (UInt32) -> compression_algorithm)
        добавить("Compression.compression_algorithm.rawValue(compression_algorithm)", "UInt32", "{ $0.rawValue } as @Sendable (compression_algorithm) -> UInt32", { $0.rawValue } as @Sendable (compression_algorithm) -> UInt32)
        добавить("Compression.compression_decode_scratch_buffer_size(compression_algorithm)", "Int", "Compression.compression_decode_scratch_buffer_size as @Sendable (compression_algorithm) -> Int", Compression.compression_decode_scratch_buffer_size as @Sendable (compression_algorithm) -> Int)
        добавить("Compression.compression_encode_scratch_buffer_size(compression_algorithm)", "Int", "Compression.compression_encode_scratch_buffer_size as @Sendable (compression_algorithm) -> Int", Compression.compression_encode_scratch_buffer_size as @Sendable (compression_algorithm) -> Int)
        добавить("Compression.compression_status.!=(compression_status,compression_status)", "Bool", "{ $0 != $1 } as @Sendable (compression_status, compression_status) -> Bool", { $0 != $1 } as @Sendable (compression_status, compression_status) -> Bool)
        добавить("Compression.compression_status.hashValue(compression_status)", "Int", "{ $0.hashValue } as @Sendable (compression_status) -> Int", { $0.hashValue } as @Sendable (compression_status) -> Int)
    }

    private mutating func часть48() {
        добавить("Compression.compression_status.init(Int32)", "compression_status", "{ compression_status($0) } as @Sendable (Int32) -> compression_status", { compression_status($0) } as @Sendable (Int32) -> compression_status)
        добавить("Compression.compression_status.init(rawValue:Int32)", "compression_status", "{ compression_status(rawValue: $0) } as @Sendable (Int32) -> compression_status", { compression_status(rawValue: $0) } as @Sendable (Int32) -> compression_status)
        добавить("Compression.compression_status.rawValue(compression_status)", "Int32", "{ $0.rawValue } as @Sendable (compression_status) -> Int32", { $0.rawValue } as @Sendable (compression_status) -> Int32)
        добавить("Compression.compression_stream.dst_size(compression_stream)", "Int", "{ $0.dst_size } as @MainActor @Sendable (compression_stream) -> Int", { $0.dst_size } as @MainActor @Sendable (compression_stream) -> Int, главныйАктор: true)
        добавить("Compression.compression_stream.src_size(compression_stream)", "Int", "{ $0.src_size } as @MainActor @Sendable (compression_stream) -> Int", { $0.src_size } as @MainActor @Sendable (compression_stream) -> Int, главныйАктор: true)
        добавить("Compression.compression_stream_flags.!=(compression_stream_flags,compression_stream_flags)", "Bool", "{ $0 != $1 } as @Sendable (compression_stream_flags, compression_stream_flags) -> Bool", { $0 != $1 } as @Sendable (compression_stream_flags, compression_stream_flags) -> Bool)
        добавить("Compression.compression_stream_flags.hashValue(compression_stream_flags)", "Int", "{ $0.hashValue } as @Sendable (compression_stream_flags) -> Int", { $0.hashValue } as @Sendable (compression_stream_flags) -> Int)
        добавить("Compression.compression_stream_flags.init(UInt32)", "compression_stream_flags", "{ compression_stream_flags($0) } as @Sendable (UInt32) -> compression_stream_flags", { compression_stream_flags($0) } as @Sendable (UInt32) -> compression_stream_flags)
        добавить("Compression.compression_stream_flags.init(rawValue:UInt32)", "compression_stream_flags", "{ compression_stream_flags(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_flags", { compression_stream_flags(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_flags)
        добавить("Compression.compression_stream_flags.rawValue(compression_stream_flags)", "UInt32", "{ $0.rawValue } as @Sendable (compression_stream_flags) -> UInt32", { $0.rawValue } as @Sendable (compression_stream_flags) -> UInt32)
        добавить("Compression.compression_stream_operation.!=(compression_stream_operation,compression_stream_operation)", "Bool", "{ $0 != $1 } as @Sendable (compression_stream_operation, compression_stream_operation) -> Bool", { $0 != $1 } as @Sendable (compression_stream_operation, compression_stream_operation) -> Bool)
        добавить("Compression.compression_stream_operation.hashValue(compression_stream_operation)", "Int", "{ $0.hashValue } as @Sendable (compression_stream_operation) -> Int", { $0.hashValue } as @Sendable (compression_stream_operation) -> Int)
        добавить("Compression.compression_stream_operation.init(UInt32)", "compression_stream_operation", "{ compression_stream_operation($0) } as @Sendable (UInt32) -> compression_stream_operation", { compression_stream_operation($0) } as @Sendable (UInt32) -> compression_stream_operation)
        добавить("Compression.compression_stream_operation.init(rawValue:UInt32)", "compression_stream_operation", "{ compression_stream_operation(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_operation", { compression_stream_operation(rawValue: $0) } as @Sendable (UInt32) -> compression_stream_operation)
        добавить("Compression.compression_stream_operation.rawValue(compression_stream_operation)", "UInt32", "{ $0.rawValue } as @Sendable (compression_stream_operation) -> UInt32", { $0.rawValue } as @Sendable (compression_stream_operation) -> UInt32)
    }
}
#endif
