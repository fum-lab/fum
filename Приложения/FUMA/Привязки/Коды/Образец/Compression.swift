// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Compression
import Foundation

@MainActor func примерCompression(_ значения: inout [String: String]) {
    значения["Compression.compression_algorithm.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in compression_algorithm(rawValue: n).rawValue }
    значения["Compression.compression_status.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in compression_status(rawValue: n).rawValue }
    значения["Compression.compression_stream_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in compression_stream_flags(rawValue: n).rawValue }
    значения["Compression.compression_stream_operation.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in compression_stream_operation(rawValue: n).rawValue }
}
