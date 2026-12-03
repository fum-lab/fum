// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import zlib

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfd5b116bc062751c2abdf8d6_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("zlib.MAX_MEM_LEVEL() get", "Int32", "{ zlib.MAX_MEM_LEVEL } as @Sendable () -> Int32", { zlib.MAX_MEM_LEVEL } as @Sendable () -> Int32)
        добавить("zlib.MAX_WBITS() get", "Int32", "{ zlib.MAX_WBITS } as @Sendable () -> Int32", { zlib.MAX_WBITS } as @Sendable () -> Int32)
        добавить("zlib.ZLIB_VERNUM() get", "Int32", "{ zlib.ZLIB_VERNUM } as @Sendable () -> Int32", { zlib.ZLIB_VERNUM } as @Sendable () -> Int32)
        добавить("zlib.ZLIB_VERSION() get", "String", "{ zlib.ZLIB_VERSION } as @Sendable () -> String", { zlib.ZLIB_VERSION } as @Sendable () -> String)
        добавить("zlib.ZLIB_VER_MAJOR() get", "Int32", "{ zlib.ZLIB_VER_MAJOR } as @Sendable () -> Int32", { zlib.ZLIB_VER_MAJOR } as @Sendable () -> Int32)
        добавить("zlib.ZLIB_VER_MINOR() get", "Int32", "{ zlib.ZLIB_VER_MINOR } as @Sendable () -> Int32", { zlib.ZLIB_VER_MINOR } as @Sendable () -> Int32)
        добавить("zlib.ZLIB_VER_REVISION() get", "Int32", "{ zlib.ZLIB_VER_REVISION } as @Sendable () -> Int32", { zlib.ZLIB_VER_REVISION } as @Sendable () -> Int32)
        добавить("zlib.ZLIB_VER_SUBREVISION() get", "Int32", "{ zlib.ZLIB_VER_SUBREVISION } as @Sendable () -> Int32", { zlib.ZLIB_VER_SUBREVISION } as @Sendable () -> Int32)
        добавить("zlib.Z_ASCII() get", "Int32", "{ zlib.Z_ASCII } as @Sendable () -> Int32", { zlib.Z_ASCII } as @Sendable () -> Int32)
        добавить("zlib.Z_BEST_COMPRESSION() get", "Int32", "{ zlib.Z_BEST_COMPRESSION } as @Sendable () -> Int32", { zlib.Z_BEST_COMPRESSION } as @Sendable () -> Int32)
        добавить("zlib.Z_BEST_SPEED() get", "Int32", "{ zlib.Z_BEST_SPEED } as @Sendable () -> Int32", { zlib.Z_BEST_SPEED } as @Sendable () -> Int32)
        добавить("zlib.Z_BINARY() get", "Int32", "{ zlib.Z_BINARY } as @Sendable () -> Int32", { zlib.Z_BINARY } as @Sendable () -> Int32)
        добавить("zlib.Z_BLOCK() get", "Int32", "{ zlib.Z_BLOCK } as @Sendable () -> Int32", { zlib.Z_BLOCK } as @Sendable () -> Int32)
        добавить("zlib.Z_BUF_ERROR() get", "Int32", "{ zlib.Z_BUF_ERROR } as @Sendable () -> Int32", { zlib.Z_BUF_ERROR } as @Sendable () -> Int32)
        добавить("zlib.Z_DATA_ERROR() get", "Int32", "{ zlib.Z_DATA_ERROR } as @Sendable () -> Int32", { zlib.Z_DATA_ERROR } as @Sendable () -> Int32)
        добавить("zlib.Z_DEFAULT_COMPRESSION() get", "Int32", "{ zlib.Z_DEFAULT_COMPRESSION } as @Sendable () -> Int32", { zlib.Z_DEFAULT_COMPRESSION } as @Sendable () -> Int32)
        добавить("zlib.Z_DEFAULT_STRATEGY() get", "Int32", "{ zlib.Z_DEFAULT_STRATEGY } as @Sendable () -> Int32", { zlib.Z_DEFAULT_STRATEGY } as @Sendable () -> Int32)
        добавить("zlib.Z_DEFLATED() get", "Int32", "{ zlib.Z_DEFLATED } as @Sendable () -> Int32", { zlib.Z_DEFLATED } as @Sendable () -> Int32)
        добавить("zlib.Z_ERRNO() get", "Int32", "{ zlib.Z_ERRNO } as @Sendable () -> Int32", { zlib.Z_ERRNO } as @Sendable () -> Int32)
        добавить("zlib.Z_FILTERED() get", "Int32", "{ zlib.Z_FILTERED } as @Sendable () -> Int32", { zlib.Z_FILTERED } as @Sendable () -> Int32)
        добавить("zlib.Z_FINISH() get", "Int32", "{ zlib.Z_FINISH } as @Sendable () -> Int32", { zlib.Z_FINISH } as @Sendable () -> Int32)
        добавить("zlib.Z_FIXED() get", "Int32", "{ zlib.Z_FIXED } as @Sendable () -> Int32", { zlib.Z_FIXED } as @Sendable () -> Int32)
        добавить("zlib.Z_FULL_FLUSH() get", "Int32", "{ zlib.Z_FULL_FLUSH } as @Sendable () -> Int32", { zlib.Z_FULL_FLUSH } as @Sendable () -> Int32)
        добавить("zlib.Z_HUFFMAN_ONLY() get", "Int32", "{ zlib.Z_HUFFMAN_ONLY } as @Sendable () -> Int32", { zlib.Z_HUFFMAN_ONLY } as @Sendable () -> Int32)
        добавить("zlib.Z_MEM_ERROR() get", "Int32", "{ zlib.Z_MEM_ERROR } as @Sendable () -> Int32", { zlib.Z_MEM_ERROR } as @Sendable () -> Int32)
        добавить("zlib.Z_NEED_DICT() get", "Int32", "{ zlib.Z_NEED_DICT } as @Sendable () -> Int32", { zlib.Z_NEED_DICT } as @Sendable () -> Int32)
        добавить("zlib.Z_NO_COMPRESSION() get", "Int32", "{ zlib.Z_NO_COMPRESSION } as @Sendable () -> Int32", { zlib.Z_NO_COMPRESSION } as @Sendable () -> Int32)
        добавить("zlib.Z_NO_FLUSH() get", "Int32", "{ zlib.Z_NO_FLUSH } as @Sendable () -> Int32", { zlib.Z_NO_FLUSH } as @Sendable () -> Int32)
        добавить("zlib.Z_NULL() get", "Int32", "{ zlib.Z_NULL } as @Sendable () -> Int32", { zlib.Z_NULL } as @Sendable () -> Int32)
        добавить("zlib.Z_OK() get", "Int32", "{ zlib.Z_OK } as @Sendable () -> Int32", { zlib.Z_OK } as @Sendable () -> Int32)
        добавить("zlib.Z_PARTIAL_FLUSH() get", "Int32", "{ zlib.Z_PARTIAL_FLUSH } as @Sendable () -> Int32", { zlib.Z_PARTIAL_FLUSH } as @Sendable () -> Int32)
        добавить("zlib.Z_RLE() get", "Int32", "{ zlib.Z_RLE } as @Sendable () -> Int32", { zlib.Z_RLE } as @Sendable () -> Int32)
        добавить("zlib.Z_STREAM_END() get", "Int32", "{ zlib.Z_STREAM_END } as @Sendable () -> Int32", { zlib.Z_STREAM_END } as @Sendable () -> Int32)
        добавить("zlib.Z_STREAM_ERROR() get", "Int32", "{ zlib.Z_STREAM_ERROR } as @Sendable () -> Int32", { zlib.Z_STREAM_ERROR } as @Sendable () -> Int32)
        добавить("zlib.Z_SYNC_FLUSH() get", "Int32", "{ zlib.Z_SYNC_FLUSH } as @Sendable () -> Int32", { zlib.Z_SYNC_FLUSH } as @Sendable () -> Int32)
        добавить("zlib.Z_TEXT() get", "Int32", "{ zlib.Z_TEXT } as @Sendable () -> Int32", { zlib.Z_TEXT } as @Sendable () -> Int32)
        добавить("zlib.Z_TREES() get", "Int32", "{ zlib.Z_TREES } as @Sendable () -> Int32", { zlib.Z_TREES } as @Sendable () -> Int32)
        добавить("zlib.Z_UNKNOWN() get", "Int32", "{ zlib.Z_UNKNOWN } as @Sendable () -> Int32", { zlib.Z_UNKNOWN } as @Sendable () -> Int32)
        добавить("zlib.Z_VERSION_ERROR() get", "Int32", "{ zlib.Z_VERSION_ERROR } as @Sendable () -> Int32", { zlib.Z_VERSION_ERROR } as @Sendable () -> Int32)
        добавить("zlib.adler32_combine(uLong,uLong,Int)", "uLong", "zlib.adler32_combine as @Sendable (uLong, uLong, Int) -> uLong", zlib.adler32_combine as @Sendable (uLong, uLong, Int) -> uLong)
        добавить("zlib.compressBound(uLong)", "uLong", "zlib.compressBound as @Sendable (uLong) -> uLong", zlib.compressBound as @Sendable (uLong) -> uLong)
        добавить("zlib.crc32_combine(uLong,uLong,Int)", "uLong", "zlib.crc32_combine as @Sendable (uLong, uLong, Int) -> uLong", zlib.crc32_combine as @Sendable (uLong, uLong, Int) -> uLong)
        добавить("zlib.crc32_combine_gen(Int)", "uLong", "zlib.crc32_combine_gen as @Sendable (Int) -> uLong", zlib.crc32_combine_gen as @Sendable (Int) -> uLong)
        добавить("zlib.crc32_combine_op(uLong,uLong,uLong)", "uLong", "zlib.crc32_combine_op as @Sendable (uLong, uLong, uLong) -> uLong", zlib.crc32_combine_op as @Sendable (uLong, uLong, uLong) -> uLong)
        добавить("zlib.gzFile_s.have(gzFile_s)", "UInt32", "{ $0.have } as @MainActor @Sendable (gzFile_s) -> UInt32", { $0.have } as @MainActor @Sendable (gzFile_s) -> UInt32, главныйАктор: true)
        добавить("zlib.gzFile_s.init()", "gzFile_s", "{ gzFile_s() } as @MainActor @Sendable () -> gzFile_s", { gzFile_s() } as @MainActor @Sendable () -> gzFile_s, главныйАктор: true)
        добавить("zlib.gz_header_s.comm_max(gz_header_s)", "uInt", "{ $0.comm_max } as @MainActor @Sendable (gz_header_s) -> uInt", { $0.comm_max } as @MainActor @Sendable (gz_header_s) -> uInt, главныйАктор: true)
        добавить("zlib.gz_header_s.done(gz_header_s)", "Int32", "{ $0.done } as @MainActor @Sendable (gz_header_s) -> Int32", { $0.done } as @MainActor @Sendable (gz_header_s) -> Int32, главныйАктор: true)
    }

    private mutating func часть48() {
        добавить("zlib.gz_header_s.extra_len(gz_header_s)", "uInt", "{ $0.extra_len } as @MainActor @Sendable (gz_header_s) -> uInt", { $0.extra_len } as @MainActor @Sendable (gz_header_s) -> uInt, главныйАктор: true)
        добавить("zlib.gz_header_s.extra_max(gz_header_s)", "uInt", "{ $0.extra_max } as @MainActor @Sendable (gz_header_s) -> uInt", { $0.extra_max } as @MainActor @Sendable (gz_header_s) -> uInt, главныйАктор: true)
        добавить("zlib.gz_header_s.hcrc(gz_header_s)", "Int32", "{ $0.hcrc } as @MainActor @Sendable (gz_header_s) -> Int32", { $0.hcrc } as @MainActor @Sendable (gz_header_s) -> Int32, главныйАктор: true)
        добавить("zlib.gz_header_s.init()", "gz_header_s", "{ gz_header_s() } as @MainActor @Sendable () -> gz_header_s", { gz_header_s() } as @MainActor @Sendable () -> gz_header_s, главныйАктор: true)
        добавить("zlib.gz_header_s.name_max(gz_header_s)", "uInt", "{ $0.name_max } as @MainActor @Sendable (gz_header_s) -> uInt", { $0.name_max } as @MainActor @Sendable (gz_header_s) -> uInt, главныйАктор: true)
        добавить("zlib.gz_header_s.os(gz_header_s)", "Int32", "{ $0.os } as @MainActor @Sendable (gz_header_s) -> Int32", { $0.os } as @MainActor @Sendable (gz_header_s) -> Int32, главныйАктор: true)
        добавить("zlib.gz_header_s.text(gz_header_s)", "Int32", "{ $0.text } as @MainActor @Sendable (gz_header_s) -> Int32", { $0.text } as @MainActor @Sendable (gz_header_s) -> Int32, главныйАктор: true)
        добавить("zlib.gz_header_s.time(gz_header_s)", "uLong", "{ $0.time } as @MainActor @Sendable (gz_header_s) -> uLong", { $0.time } as @MainActor @Sendable (gz_header_s) -> uLong, главныйАктор: true)
        добавить("zlib.gz_header_s.xflags(gz_header_s)", "Int32", "{ $0.xflags } as @MainActor @Sendable (gz_header_s) -> Int32", { $0.xflags } as @MainActor @Sendable (gz_header_s) -> Int32, главныйАктор: true)
        добавить("zlib.z_stream_s.adler(z_stream_s)", "uLong", "{ $0.adler } as @MainActor @Sendable (z_stream_s) -> uLong", { $0.adler } as @MainActor @Sendable (z_stream_s) -> uLong, главныйАктор: true)
        добавить("zlib.z_stream_s.avail_in(z_stream_s)", "uInt", "{ $0.avail_in } as @MainActor @Sendable (z_stream_s) -> uInt", { $0.avail_in } as @MainActor @Sendable (z_stream_s) -> uInt, главныйАктор: true)
        добавить("zlib.z_stream_s.avail_out(z_stream_s)", "uInt", "{ $0.avail_out } as @MainActor @Sendable (z_stream_s) -> uInt", { $0.avail_out } as @MainActor @Sendable (z_stream_s) -> uInt, главныйАктор: true)
        добавить("zlib.z_stream_s.data_type(z_stream_s)", "Int32", "{ $0.data_type } as @MainActor @Sendable (z_stream_s) -> Int32", { $0.data_type } as @MainActor @Sendable (z_stream_s) -> Int32, главныйАктор: true)
        добавить("zlib.z_stream_s.init()", "z_stream_s", "{ z_stream_s() } as @MainActor @Sendable () -> z_stream_s", { z_stream_s() } as @MainActor @Sendable () -> z_stream_s, главныйАктор: true)
        добавить("zlib.z_stream_s.reserved(z_stream_s)", "uLong", "{ $0.reserved } as @MainActor @Sendable (z_stream_s) -> uLong", { $0.reserved } as @MainActor @Sendable (z_stream_s) -> uLong, главныйАктор: true)
        добавить("zlib.z_stream_s.total_in(z_stream_s)", "uLong", "{ $0.total_in } as @MainActor @Sendable (z_stream_s) -> uLong", { $0.total_in } as @MainActor @Sendable (z_stream_s) -> uLong, главныйАктор: true)
        добавить("zlib.z_stream_s.total_out(z_stream_s)", "uLong", "{ $0.total_out } as @MainActor @Sendable (z_stream_s) -> uLong", { $0.total_out } as @MainActor @Sendable (z_stream_s) -> uLong, главныйАктор: true)
        добавить("zlib.zlibCompileFlags()", "uLong", "zlib.zlibCompileFlags as @Sendable () -> uLong", zlib.zlibCompileFlags as @Sendable () -> uLong)
    }
}
#endif
