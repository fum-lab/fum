// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import FFI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б895c2abab302686a8d64ed1c_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("FFI.FFI_64_BIT_MAX() get", "Int", "{ FFI.FFI_64_BIT_MAX } as @Sendable () -> Int", { FFI.FFI_64_BIT_MAX } as @Sendable () -> Int)
        добавить("FFI.FFI_BAD_ABI() get", "ffi_status", "{ FFI.FFI_BAD_ABI } as @Sendable () -> ffi_status", { FFI.FFI_BAD_ABI } as @Sendable () -> ffi_status)
        добавить("FFI.FFI_BAD_ARGTYPE() get", "ffi_status", "{ FFI.FFI_BAD_ARGTYPE } as @Sendable () -> ffi_status", { FFI.FFI_BAD_ARGTYPE } as @Sendable () -> ffi_status)
        добавить("FFI.FFI_BAD_TYPEDEF() get", "ffi_status", "{ FFI.FFI_BAD_TYPEDEF } as @Sendable () -> ffi_status", { FFI.FFI_BAD_TYPEDEF } as @Sendable () -> ffi_status)
        добавить("FFI.FFI_CLOSURES() get", "Int32", "{ FFI.FFI_CLOSURES } as @Sendable () -> Int32", { FFI.FFI_CLOSURES } as @Sendable () -> Int32)
        добавить("FFI.FFI_DEFAULT_ABI() get", "ffi_abi", "{ FFI.FFI_DEFAULT_ABI } as @Sendable () -> ffi_abi", { FFI.FFI_DEFAULT_ABI } as @Sendable () -> ffi_abi)
        добавить("FFI.FFI_FIRST_ABI() get", "ffi_abi", "{ FFI.FFI_FIRST_ABI } as @Sendable () -> ffi_abi", { FFI.FFI_FIRST_ABI } as @Sendable () -> ffi_abi)
        добавить("FFI.FFI_LAST_ABI() get", "ffi_abi", "{ FFI.FFI_LAST_ABI } as @Sendable () -> ffi_abi", { FFI.FFI_LAST_ABI } as @Sendable () -> ffi_abi)
        добавить("FFI.FFI_LEGACY_CLOSURE_API() get", "Int32", "{ FFI.FFI_LEGACY_CLOSURE_API } as @Sendable () -> Int32", { FFI.FFI_LEGACY_CLOSURE_API } as @Sendable () -> Int32)
        добавить("FFI.FFI_LONG_LONG_MAX() get", "Int64", "{ FFI.FFI_LONG_LONG_MAX } as @Sendable () -> Int64", { FFI.FFI_LONG_LONG_MAX } as @Sendable () -> Int64)
        добавить("FFI.FFI_NATIVE_RAW_API() get", "Int32", "{ FFI.FFI_NATIVE_RAW_API } as @Sendable () -> Int32", { FFI.FFI_NATIVE_RAW_API } as @Sendable () -> Int32)
        добавить("FFI.FFI_OK() get", "ffi_status", "{ FFI.FFI_OK } as @Sendable () -> ffi_status", { FFI.FFI_OK } as @Sendable () -> ffi_status)
        добавить("FFI.FFI_SIZEOF_ARG() get", "Int32", "{ FFI.FFI_SIZEOF_ARG } as @Sendable () -> Int32", { FFI.FFI_SIZEOF_ARG } as @Sendable () -> Int32)
        добавить("FFI.FFI_SIZEOF_JAVA_RAW() get", "Int32", "{ FFI.FFI_SIZEOF_JAVA_RAW } as @Sendable () -> Int32", { FFI.FFI_SIZEOF_JAVA_RAW } as @Sendable () -> Int32)
        добавить("FFI.FFI_SYSV() get", "ffi_abi", "{ FFI.FFI_SYSV } as @Sendable () -> ffi_abi", { FFI.FFI_SYSV } as @Sendable () -> ffi_abi)
        добавить("FFI.FFI_TRAMPOLINE_CLOSURE_OFFSET() get", "Int32", "{ FFI.FFI_TRAMPOLINE_CLOSURE_OFFSET } as @Sendable () -> Int32", { FFI.FFI_TRAMPOLINE_CLOSURE_OFFSET } as @Sendable () -> Int32)
        добавить("FFI.FFI_TRAMPOLINE_SIZE() get", "Int32", "{ FFI.FFI_TRAMPOLINE_SIZE } as @Sendable () -> Int32", { FFI.FFI_TRAMPOLINE_SIZE } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_COMPLEX() get", "Int32", "{ FFI.FFI_TYPE_COMPLEX } as @Sendable () -> Int32", { FFI.FFI_TYPE_COMPLEX } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_DOUBLE() get", "Int32", "{ FFI.FFI_TYPE_DOUBLE } as @Sendable () -> Int32", { FFI.FFI_TYPE_DOUBLE } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_FLOAT() get", "Int32", "{ FFI.FFI_TYPE_FLOAT } as @Sendable () -> Int32", { FFI.FFI_TYPE_FLOAT } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_INT() get", "Int32", "{ FFI.FFI_TYPE_INT } as @Sendable () -> Int32", { FFI.FFI_TYPE_INT } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_LAST() get", "Int32", "{ FFI.FFI_TYPE_LAST } as @Sendable () -> Int32", { FFI.FFI_TYPE_LAST } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_LONGDOUBLE() get", "Int32", "{ FFI.FFI_TYPE_LONGDOUBLE } as @Sendable () -> Int32", { FFI.FFI_TYPE_LONGDOUBLE } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_POINTER() get", "Int32", "{ FFI.FFI_TYPE_POINTER } as @Sendable () -> Int32", { FFI.FFI_TYPE_POINTER } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_SINT16() get", "Int32", "{ FFI.FFI_TYPE_SINT16 } as @Sendable () -> Int32", { FFI.FFI_TYPE_SINT16 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_SINT32() get", "Int32", "{ FFI.FFI_TYPE_SINT32 } as @Sendable () -> Int32", { FFI.FFI_TYPE_SINT32 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_SINT64() get", "Int32", "{ FFI.FFI_TYPE_SINT64 } as @Sendable () -> Int32", { FFI.FFI_TYPE_SINT64 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_SINT8() get", "Int32", "{ FFI.FFI_TYPE_SINT8 } as @Sendable () -> Int32", { FFI.FFI_TYPE_SINT8 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_STRUCT() get", "Int32", "{ FFI.FFI_TYPE_STRUCT } as @Sendable () -> Int32", { FFI.FFI_TYPE_STRUCT } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_UINT16() get", "Int32", "{ FFI.FFI_TYPE_UINT16 } as @Sendable () -> Int32", { FFI.FFI_TYPE_UINT16 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_UINT32() get", "Int32", "{ FFI.FFI_TYPE_UINT32 } as @Sendable () -> Int32", { FFI.FFI_TYPE_UINT32 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_UINT64() get", "Int32", "{ FFI.FFI_TYPE_UINT64 } as @Sendable () -> Int32", { FFI.FFI_TYPE_UINT64 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_UINT8() get", "Int32", "{ FFI.FFI_TYPE_UINT8 } as @Sendable () -> Int32", { FFI.FFI_TYPE_UINT8 } as @Sendable () -> Int32)
        добавить("FFI.FFI_TYPE_VOID() get", "Int32", "{ FFI.FFI_TYPE_VOID } as @Sendable () -> Int32", { FFI.FFI_TYPE_VOID } as @Sendable () -> Int32)
        добавить("FFI.FFI_WIN64() get", "ffi_abi", "{ FFI.FFI_WIN64 } as @Sendable () -> ffi_abi", { FFI.FFI_WIN64 } as @Sendable () -> ffi_abi)
        добавить("FFI.ffi_abi.!=(ffi_abi,ffi_abi)", "Bool", "{ $0 != $1 } as @Sendable (ffi_abi, ffi_abi) -> Bool", { $0 != $1 } as @Sendable (ffi_abi, ffi_abi) -> Bool)
        добавить("FFI.ffi_abi.hashValue(ffi_abi)", "Int", "{ $0.hashValue } as @Sendable (ffi_abi) -> Int", { $0.hashValue } as @Sendable (ffi_abi) -> Int)
        добавить("FFI.ffi_abi.init(UInt32)", "ffi_abi", "{ ffi_abi($0) } as @Sendable (UInt32) -> ffi_abi", { ffi_abi($0) } as @Sendable (UInt32) -> ffi_abi)
        добавить("FFI.ffi_abi.init(rawValue:UInt32)", "ffi_abi", "{ ffi_abi(rawValue: $0) } as @Sendable (UInt32) -> ffi_abi", { ffi_abi(rawValue: $0) } as @Sendable (UInt32) -> ffi_abi)
        добавить("FFI.ffi_abi.rawValue(ffi_abi)", "UInt32", "{ $0.rawValue } as @Sendable (ffi_abi) -> UInt32", { $0.rawValue } as @Sendable (ffi_abi) -> UInt32)
        добавить("FFI.ffi_cif.aarch64_nfixedargs(ffi_cif)", "UInt32", "{ $0.aarch64_nfixedargs } as @MainActor @Sendable (ffi_cif) -> UInt32", { $0.aarch64_nfixedargs } as @MainActor @Sendable (ffi_cif) -> UInt32, главныйАктор: true)
        добавить("FFI.ffi_cif.abi(ffi_cif)", "ffi_abi", "{ $0.abi } as @MainActor @Sendable (ffi_cif) -> ffi_abi", { $0.abi } as @MainActor @Sendable (ffi_cif) -> ffi_abi, главныйАктор: true)
        добавить("FFI.ffi_cif.bytes(ffi_cif)", "UInt32", "{ $0.bytes } as @MainActor @Sendable (ffi_cif) -> UInt32", { $0.bytes } as @MainActor @Sendable (ffi_cif) -> UInt32, главныйАктор: true)
        добавить("FFI.ffi_cif.flags(ffi_cif)", "UInt32", "{ $0.flags } as @MainActor @Sendable (ffi_cif) -> UInt32", { $0.flags } as @MainActor @Sendable (ffi_cif) -> UInt32, главныйАктор: true)
        добавить("FFI.ffi_cif.init()", "ffi_cif", "{ ffi_cif() } as @MainActor @Sendable () -> ffi_cif", { ffi_cif() } as @MainActor @Sendable () -> ffi_cif, главныйАктор: true)
        добавить("FFI.ffi_cif.nargs(ffi_cif)", "UInt32", "{ $0.nargs } as @MainActor @Sendable (ffi_cif) -> UInt32", { $0.nargs } as @MainActor @Sendable (ffi_cif) -> UInt32, главныйАктор: true)
        добавить("FFI.ffi_closure.init()", "ffi_closure", "{ ffi_closure() } as @MainActor @Sendable () -> ffi_closure", { ffi_closure() } as @MainActor @Sendable () -> ffi_closure, главныйАктор: true)
        добавить("FFI.ffi_java_raw_closure.init()", "ffi_java_raw_closure", "{ ffi_java_raw_closure() } as @MainActor @Sendable () -> ffi_java_raw_closure", { ffi_java_raw_closure() } as @MainActor @Sendable () -> ffi_java_raw_closure, главныйАктор: true)
    }

    private mutating func часть48() {
        добавить("FFI.ffi_raw.flt(ffi_raw)", "Float", "{ $0.flt } as @Sendable (ffi_raw) -> Float", { $0.flt } as @Sendable (ffi_raw) -> Float)
        добавитьИзменение("FFI.ffi_raw.flt(ffi_raw,Float) set", "Void", "{ $0.flt = $1 } as @Sendable (inout ffi_raw, Float) -> Void", { $0.flt = $1 } as @Sendable (inout ffi_raw, Float) -> Void)
        добавить("FFI.ffi_raw.init()", "ffi_raw", "{ ffi_raw() } as @Sendable () -> ffi_raw", { ffi_raw() } as @Sendable () -> ffi_raw)
        добавить("FFI.ffi_raw.init(flt:Float)", "ffi_raw", "{ ffi_raw(flt: $0) } as @Sendable (Float) -> ffi_raw", { ffi_raw(flt: $0) } as @Sendable (Float) -> ffi_raw)
        добавить("FFI.ffi_raw.init(sint:ffi_sarg)", "ffi_raw", "{ ffi_raw(sint: $0) } as @Sendable (ffi_sarg) -> ffi_raw", { ffi_raw(sint: $0) } as @Sendable (ffi_sarg) -> ffi_raw)
        добавить("FFI.ffi_raw.init(uint:ffi_arg)", "ffi_raw", "{ ffi_raw(uint: $0) } as @Sendable (ffi_arg) -> ffi_raw", { ffi_raw(uint: $0) } as @Sendable (ffi_arg) -> ffi_raw)
        добавить("FFI.ffi_raw.sint(ffi_raw)", "ffi_sarg", "{ $0.sint } as @Sendable (ffi_raw) -> ffi_sarg", { $0.sint } as @Sendable (ffi_raw) -> ffi_sarg)
        добавитьИзменение("FFI.ffi_raw.sint(ffi_raw,ffi_sarg) set", "Void", "{ $0.sint = $1 } as @Sendable (inout ffi_raw, ffi_sarg) -> Void", { $0.sint = $1 } as @Sendable (inout ffi_raw, ffi_sarg) -> Void)
        добавить("FFI.ffi_raw.uint(ffi_raw)", "ffi_arg", "{ $0.uint } as @Sendable (ffi_raw) -> ffi_arg", { $0.uint } as @Sendable (ffi_raw) -> ffi_arg)
        добавитьИзменение("FFI.ffi_raw.uint(ffi_raw,ffi_arg) set", "Void", "{ $0.uint = $1 } as @Sendable (inout ffi_raw, ffi_arg) -> Void", { $0.uint = $1 } as @Sendable (inout ffi_raw, ffi_arg) -> Void)
        добавить("FFI.ffi_raw_closure.init()", "ffi_raw_closure", "{ ffi_raw_closure() } as @MainActor @Sendable () -> ffi_raw_closure", { ffi_raw_closure() } as @MainActor @Sendable () -> ffi_raw_closure, главныйАктор: true)
        добавить("FFI.ffi_status.!=(ffi_status,ffi_status)", "Bool", "{ $0 != $1 } as @Sendable (ffi_status, ffi_status) -> Bool", { $0 != $1 } as @Sendable (ffi_status, ffi_status) -> Bool)
        добавить("FFI.ffi_status.hashValue(ffi_status)", "Int", "{ $0.hashValue } as @Sendable (ffi_status) -> Int", { $0.hashValue } as @Sendable (ffi_status) -> Int)
        добавить("FFI.ffi_status.init(UInt32)", "ffi_status", "{ ffi_status($0) } as @Sendable (UInt32) -> ffi_status", { ffi_status($0) } as @Sendable (UInt32) -> ffi_status)
        добавить("FFI.ffi_status.init(rawValue:UInt32)", "ffi_status", "{ ffi_status(rawValue: $0) } as @Sendable (UInt32) -> ffi_status", { ffi_status(rawValue: $0) } as @Sendable (UInt32) -> ffi_status)
        добавить("FFI.ffi_status.rawValue(ffi_status)", "UInt32", "{ $0.rawValue } as @Sendable (ffi_status) -> UInt32", { $0.rawValue } as @Sendable (ffi_status) -> UInt32)
        добавить("FFI.ffi_tramp_is_supported()", "Int32", "FFI.ffi_tramp_is_supported as @Sendable () -> Int32", FFI.ffi_tramp_is_supported as @Sendable () -> Int32)
    }
}
#endif
