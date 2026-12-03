// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf0d8efad9c40faf1219c63f9_4() {
        часть0()
        часть48()
        часть96()
    }

    private mutating func часть0() {
        добавить("simd.simd_make_char16_undef(simd_char4)", "simd_char16", "simd.simd_make_char16_undef as @Sendable (simd_char4) -> simd_char16", simd.simd_make_char16_undef as @Sendable (simd_char4) -> simd_char16)
        добавить("simd.simd_make_char16_undef(simd_char8)", "simd_char16", "simd.simd_make_char16_undef as @Sendable (simd_char8) -> simd_char16", simd.simd_make_char16_undef as @Sendable (simd_char8) -> simd_char16)
        добавить("simd.simd_make_char2_undef(CChar)", "simd_char2", "simd.simd_make_char2_undef as @Sendable (CChar) -> simd_char2", simd.simd_make_char2_undef as @Sendable (CChar) -> simd_char2)
        добавить("simd.simd_make_char32_undef(CChar)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (CChar) -> simd_char32", simd.simd_make_char32_undef as @Sendable (CChar) -> simd_char32)
        добавить("simd.simd_make_char32_undef(simd_char16)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (simd_char16) -> simd_char32", simd.simd_make_char32_undef as @Sendable (simd_char16) -> simd_char32)
        добавить("simd.simd_make_char32_undef(simd_char2)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (simd_char2) -> simd_char32", simd.simd_make_char32_undef as @Sendable (simd_char2) -> simd_char32)
        добавить("simd.simd_make_char32_undef(simd_char3)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (simd_char3) -> simd_char32", simd.simd_make_char32_undef as @Sendable (simd_char3) -> simd_char32)
        добавить("simd.simd_make_char32_undef(simd_char4)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (simd_char4) -> simd_char32", simd.simd_make_char32_undef as @Sendable (simd_char4) -> simd_char32)
        добавить("simd.simd_make_char32_undef(simd_char8)", "simd_char32", "simd.simd_make_char32_undef as @Sendable (simd_char8) -> simd_char32", simd.simd_make_char32_undef as @Sendable (simd_char8) -> simd_char32)
        добавить("simd.simd_make_char3_undef(CChar)", "simd_char3", "simd.simd_make_char3_undef as @Sendable (CChar) -> simd_char3", simd.simd_make_char3_undef as @Sendable (CChar) -> simd_char3)
        добавить("simd.simd_make_char3_undef(simd_char2)", "simd_char3", "simd.simd_make_char3_undef as @Sendable (simd_char2) -> simd_char3", simd.simd_make_char3_undef as @Sendable (simd_char2) -> simd_char3)
        добавить("simd.simd_make_char4_undef(CChar)", "simd_char4", "simd.simd_make_char4_undef as @Sendable (CChar) -> simd_char4", simd.simd_make_char4_undef as @Sendable (CChar) -> simd_char4)
        добавить("simd.simd_make_char4_undef(simd_char2)", "simd_char4", "simd.simd_make_char4_undef as @Sendable (simd_char2) -> simd_char4", simd.simd_make_char4_undef as @Sendable (simd_char2) -> simd_char4)
        добавить("simd.simd_make_char4_undef(simd_char3)", "simd_char4", "simd.simd_make_char4_undef as @Sendable (simd_char3) -> simd_char4", simd.simd_make_char4_undef as @Sendable (simd_char3) -> simd_char4)
        добавить("simd.simd_make_char64_undef(CChar)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (CChar) -> simd_char64", simd.simd_make_char64_undef as @Sendable (CChar) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char16)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char16) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char16) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char2)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char2) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char2) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char3)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char3) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char3) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char32)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char32) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char32) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char4)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char4) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char4) -> simd_char64)
        добавить("simd.simd_make_char64_undef(simd_char8)", "simd_char64", "simd.simd_make_char64_undef as @Sendable (simd_char8) -> simd_char64", simd.simd_make_char64_undef as @Sendable (simd_char8) -> simd_char64)
        добавить("simd.simd_make_char8_undef(CChar)", "simd_char8", "simd.simd_make_char8_undef as @Sendable (CChar) -> simd_char8", simd.simd_make_char8_undef as @Sendable (CChar) -> simd_char8)
        добавить("simd.simd_make_char8_undef(simd_char2)", "simd_char8", "simd.simd_make_char8_undef as @Sendable (simd_char2) -> simd_char8", simd.simd_make_char8_undef as @Sendable (simd_char2) -> simd_char8)
        добавить("simd.simd_make_char8_undef(simd_char3)", "simd_char8", "simd.simd_make_char8_undef as @Sendable (simd_char3) -> simd_char8", simd.simd_make_char8_undef as @Sendable (simd_char3) -> simd_char8)
        добавить("simd.simd_make_char8_undef(simd_char4)", "simd_char8", "simd.simd_make_char8_undef as @Sendable (simd_char4) -> simd_char8", simd.simd_make_char8_undef as @Sendable (simd_char4) -> simd_char8)
        добавить("simd.simd_make_double2_undef(Double)", "simd_double2", "simd.simd_make_double2_undef as @Sendable (Double) -> simd_double2", simd.simd_make_double2_undef as @Sendable (Double) -> simd_double2)
        добавить("simd.simd_make_double3_undef(Double)", "simd_double3", "simd.simd_make_double3_undef as @Sendable (Double) -> simd_double3", simd.simd_make_double3_undef as @Sendable (Double) -> simd_double3)
        добавить("simd.simd_make_double3_undef(simd_double2)", "simd_double3", "simd.simd_make_double3_undef as @Sendable (simd_double2) -> simd_double3", simd.simd_make_double3_undef as @Sendable (simd_double2) -> simd_double3)
        добавить("simd.simd_make_double4_undef(Double)", "simd_double4", "simd.simd_make_double4_undef as @Sendable (Double) -> simd_double4", simd.simd_make_double4_undef as @Sendable (Double) -> simd_double4)
        добавить("simd.simd_make_double4_undef(simd_double2)", "simd_double4", "simd.simd_make_double4_undef as @Sendable (simd_double2) -> simd_double4", simd.simd_make_double4_undef as @Sendable (simd_double2) -> simd_double4)
        добавить("simd.simd_make_double4_undef(simd_double3)", "simd_double4", "simd.simd_make_double4_undef as @Sendable (simd_double3) -> simd_double4", simd.simd_make_double4_undef as @Sendable (simd_double3) -> simd_double4)
        добавить("simd.simd_make_double8_undef(Double)", "simd_double8", "simd.simd_make_double8_undef as @Sendable (Double) -> simd_double8", simd.simd_make_double8_undef as @Sendable (Double) -> simd_double8)
        добавить("simd.simd_make_double8_undef(simd_double2)", "simd_double8", "simd.simd_make_double8_undef as @Sendable (simd_double2) -> simd_double8", simd.simd_make_double8_undef as @Sendable (simd_double2) -> simd_double8)
        добавить("simd.simd_make_double8_undef(simd_double3)", "simd_double8", "simd.simd_make_double8_undef as @Sendable (simd_double3) -> simd_double8", simd.simd_make_double8_undef as @Sendable (simd_double3) -> simd_double8)
        добавить("simd.simd_make_double8_undef(simd_double4)", "simd_double8", "simd.simd_make_double8_undef as @Sendable (simd_double4) -> simd_double8", simd.simd_make_double8_undef as @Sendable (simd_double4) -> simd_double8)
        добавить("simd.simd_make_float16_undef(Float)", "simd_float16", "simd.simd_make_float16_undef as @Sendable (Float) -> simd_float16", simd.simd_make_float16_undef as @Sendable (Float) -> simd_float16)
        добавить("simd.simd_make_float16_undef(simd_float2)", "simd_float16", "simd.simd_make_float16_undef as @Sendable (simd_float2) -> simd_float16", simd.simd_make_float16_undef as @Sendable (simd_float2) -> simd_float16)
        добавить("simd.simd_make_float16_undef(simd_float3)", "simd_float16", "simd.simd_make_float16_undef as @Sendable (simd_float3) -> simd_float16", simd.simd_make_float16_undef as @Sendable (simd_float3) -> simd_float16)
        добавить("simd.simd_make_float16_undef(simd_float4)", "simd_float16", "simd.simd_make_float16_undef as @Sendable (simd_float4) -> simd_float16", simd.simd_make_float16_undef as @Sendable (simd_float4) -> simd_float16)
        добавить("simd.simd_make_float16_undef(simd_float8)", "simd_float16", "simd.simd_make_float16_undef as @Sendable (simd_float8) -> simd_float16", simd.simd_make_float16_undef as @Sendable (simd_float8) -> simd_float16)
        добавить("simd.simd_make_float2_undef(Float)", "simd_float2", "simd.simd_make_float2_undef as @Sendable (Float) -> simd_float2", simd.simd_make_float2_undef as @Sendable (Float) -> simd_float2)
        добавить("simd.simd_make_float3_undef(Float)", "simd_float3", "simd.simd_make_float3_undef as @Sendable (Float) -> simd_float3", simd.simd_make_float3_undef as @Sendable (Float) -> simd_float3)
        добавить("simd.simd_make_float3_undef(simd_float2)", "simd_float3", "simd.simd_make_float3_undef as @Sendable (simd_float2) -> simd_float3", simd.simd_make_float3_undef as @Sendable (simd_float2) -> simd_float3)
        добавить("simd.simd_make_float4_undef(Float)", "simd_float4", "simd.simd_make_float4_undef as @Sendable (Float) -> simd_float4", simd.simd_make_float4_undef as @Sendable (Float) -> simd_float4)
        добавить("simd.simd_make_float4_undef(simd_float2)", "simd_float4", "simd.simd_make_float4_undef as @Sendable (simd_float2) -> simd_float4", simd.simd_make_float4_undef as @Sendable (simd_float2) -> simd_float4)
        добавить("simd.simd_make_float4_undef(simd_float3)", "simd_float4", "simd.simd_make_float4_undef as @Sendable (simd_float3) -> simd_float4", simd.simd_make_float4_undef as @Sendable (simd_float3) -> simd_float4)
        добавить("simd.simd_make_float8_undef(Float)", "simd_float8", "simd.simd_make_float8_undef as @Sendable (Float) -> simd_float8", simd.simd_make_float8_undef as @Sendable (Float) -> simd_float8)
        добавить("simd.simd_make_float8_undef(simd_float2)", "simd_float8", "simd.simd_make_float8_undef as @Sendable (simd_float2) -> simd_float8", simd.simd_make_float8_undef as @Sendable (simd_float2) -> simd_float8)
    }

    private mutating func часть48() {
        добавить("simd.simd_make_float8_undef(simd_float3)", "simd_float8", "simd.simd_make_float8_undef as @Sendable (simd_float3) -> simd_float8", simd.simd_make_float8_undef as @Sendable (simd_float3) -> simd_float8)
        добавить("simd.simd_make_float8_undef(simd_float4)", "simd_float8", "simd.simd_make_float8_undef as @Sendable (simd_float4) -> simd_float8", simd.simd_make_float8_undef as @Sendable (simd_float4) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_make_half16_undef(Float16)", "simd_half16", "simd.simd_make_half16_undef as @Sendable (Float16) -> simd_half16", simd.simd_make_half16_undef as @Sendable (Float16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16_undef(simd_half2)", "simd_half16", "simd.simd_make_half16_undef as @Sendable (simd_half2) -> simd_half16", simd.simd_make_half16_undef as @Sendable (simd_half2) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16_undef(simd_half3)", "simd_half16", "simd.simd_make_half16_undef as @Sendable (simd_half3) -> simd_half16", simd.simd_make_half16_undef as @Sendable (simd_half3) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16_undef(simd_half4)", "simd_half16", "simd.simd_make_half16_undef as @Sendable (simd_half4) -> simd_half16", simd.simd_make_half16_undef as @Sendable (simd_half4) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16_undef(simd_half8)", "simd_half16", "simd.simd_make_half16_undef as @Sendable (simd_half8) -> simd_half16", simd.simd_make_half16_undef as @Sendable (simd_half8) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2_undef(Float16)", "simd_half2", "simd.simd_make_half2_undef as @Sendable (Float16) -> simd_half2", simd.simd_make_half2_undef as @Sendable (Float16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(Float16)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (Float16) -> simd_half32", simd.simd_make_half32_undef as @Sendable (Float16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(simd_half16)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (simd_half16) -> simd_half32", simd.simd_make_half32_undef as @Sendable (simd_half16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(simd_half2)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (simd_half2) -> simd_half32", simd.simd_make_half32_undef as @Sendable (simd_half2) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(simd_half3)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (simd_half3) -> simd_half32", simd.simd_make_half32_undef as @Sendable (simd_half3) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(simd_half4)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (simd_half4) -> simd_half32", simd.simd_make_half32_undef as @Sendable (simd_half4) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32_undef(simd_half8)", "simd_half32", "simd.simd_make_half32_undef as @Sendable (simd_half8) -> simd_half32", simd.simd_make_half32_undef as @Sendable (simd_half8) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3_undef(Float16)", "simd_half3", "simd.simd_make_half3_undef as @Sendable (Float16) -> simd_half3", simd.simd_make_half3_undef as @Sendable (Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3_undef(simd_half2)", "simd_half3", "simd.simd_make_half3_undef as @Sendable (simd_half2) -> simd_half3", simd.simd_make_half3_undef as @Sendable (simd_half2) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4_undef(Float16)", "simd_half4", "simd.simd_make_half4_undef as @Sendable (Float16) -> simd_half4", simd.simd_make_half4_undef as @Sendable (Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4_undef(simd_half2)", "simd_half4", "simd.simd_make_half4_undef as @Sendable (simd_half2) -> simd_half4", simd.simd_make_half4_undef as @Sendable (simd_half2) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4_undef(simd_half3)", "simd_half4", "simd.simd_make_half4_undef as @Sendable (simd_half3) -> simd_half4", simd.simd_make_half4_undef as @Sendable (simd_half3) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8_undef(Float16)", "simd_half8", "simd.simd_make_half8_undef as @Sendable (Float16) -> simd_half8", simd.simd_make_half8_undef as @Sendable (Float16) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8_undef(simd_half2)", "simd_half8", "simd.simd_make_half8_undef as @Sendable (simd_half2) -> simd_half8", simd.simd_make_half8_undef as @Sendable (simd_half2) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8_undef(simd_half3)", "simd_half8", "simd.simd_make_half8_undef as @Sendable (simd_half3) -> simd_half8", simd.simd_make_half8_undef as @Sendable (simd_half3) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8_undef(simd_half4)", "simd_half8", "simd.simd_make_half8_undef as @Sendable (simd_half4) -> simd_half8", simd.simd_make_half8_undef as @Sendable (simd_half4) -> simd_half8)
        #endif
        добавить("simd.simd_make_int16_undef(Int32)", "simd_int16", "simd.simd_make_int16_undef as @Sendable (Int32) -> simd_int16", simd.simd_make_int16_undef as @Sendable (Int32) -> simd_int16)
        добавить("simd.simd_make_int16_undef(simd_int2)", "simd_int16", "simd.simd_make_int16_undef as @Sendable (simd_int2) -> simd_int16", simd.simd_make_int16_undef as @Sendable (simd_int2) -> simd_int16)
        добавить("simd.simd_make_int16_undef(simd_int3)", "simd_int16", "simd.simd_make_int16_undef as @Sendable (simd_int3) -> simd_int16", simd.simd_make_int16_undef as @Sendable (simd_int3) -> simd_int16)
        добавить("simd.simd_make_int16_undef(simd_int4)", "simd_int16", "simd.simd_make_int16_undef as @Sendable (simd_int4) -> simd_int16", simd.simd_make_int16_undef as @Sendable (simd_int4) -> simd_int16)
        добавить("simd.simd_make_int16_undef(simd_int8)", "simd_int16", "simd.simd_make_int16_undef as @Sendable (simd_int8) -> simd_int16", simd.simd_make_int16_undef as @Sendable (simd_int8) -> simd_int16)
        добавить("simd.simd_make_int2_undef(Int32)", "simd_int2", "simd.simd_make_int2_undef as @Sendable (Int32) -> simd_int2", simd.simd_make_int2_undef as @Sendable (Int32) -> simd_int2)
        добавить("simd.simd_make_int3_undef(Int32)", "simd_int3", "simd.simd_make_int3_undef as @Sendable (Int32) -> simd_int3", simd.simd_make_int3_undef as @Sendable (Int32) -> simd_int3)
        добавить("simd.simd_make_int3_undef(simd_int2)", "simd_int3", "simd.simd_make_int3_undef as @Sendable (simd_int2) -> simd_int3", simd.simd_make_int3_undef as @Sendable (simd_int2) -> simd_int3)
        добавить("simd.simd_make_int4_undef(Int32)", "simd_int4", "simd.simd_make_int4_undef as @Sendable (Int32) -> simd_int4", simd.simd_make_int4_undef as @Sendable (Int32) -> simd_int4)
        добавить("simd.simd_make_int4_undef(simd_int2)", "simd_int4", "simd.simd_make_int4_undef as @Sendable (simd_int2) -> simd_int4", simd.simd_make_int4_undef as @Sendable (simd_int2) -> simd_int4)
        добавить("simd.simd_make_int4_undef(simd_int3)", "simd_int4", "simd.simd_make_int4_undef as @Sendable (simd_int3) -> simd_int4", simd.simd_make_int4_undef as @Sendable (simd_int3) -> simd_int4)
        добавить("simd.simd_make_int8_undef(Int32)", "simd_int8", "simd.simd_make_int8_undef as @Sendable (Int32) -> simd_int8", simd.simd_make_int8_undef as @Sendable (Int32) -> simd_int8)
        добавить("simd.simd_make_int8_undef(simd_int2)", "simd_int8", "simd.simd_make_int8_undef as @Sendable (simd_int2) -> simd_int8", simd.simd_make_int8_undef as @Sendable (simd_int2) -> simd_int8)
        добавить("simd.simd_make_int8_undef(simd_int3)", "simd_int8", "simd.simd_make_int8_undef as @Sendable (simd_int3) -> simd_int8", simd.simd_make_int8_undef as @Sendable (simd_int3) -> simd_int8)
        добавить("simd.simd_make_int8_undef(simd_int4)", "simd_int8", "simd.simd_make_int8_undef as @Sendable (simd_int4) -> simd_int8", simd.simd_make_int8_undef as @Sendable (simd_int4) -> simd_int8)
        добавить("simd.simd_make_long2_undef(simd_long1)", "simd_long2", "simd.simd_make_long2_undef as @Sendable (simd_long1) -> simd_long2", simd.simd_make_long2_undef as @Sendable (simd_long1) -> simd_long2)
        добавить("simd.simd_make_long3_undef(simd_long1)", "simd_long3", "simd.simd_make_long3_undef as @Sendable (simd_long1) -> simd_long3", simd.simd_make_long3_undef as @Sendable (simd_long1) -> simd_long3)
        добавить("simd.simd_make_long3_undef(simd_long2)", "simd_long3", "simd.simd_make_long3_undef as @Sendable (simd_long2) -> simd_long3", simd.simd_make_long3_undef as @Sendable (simd_long2) -> simd_long3)
        добавить("simd.simd_make_long4_undef(simd_long1)", "simd_long4", "simd.simd_make_long4_undef as @Sendable (simd_long1) -> simd_long4", simd.simd_make_long4_undef as @Sendable (simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4_undef(simd_long2)", "simd_long4", "simd.simd_make_long4_undef as @Sendable (simd_long2) -> simd_long4", simd.simd_make_long4_undef as @Sendable (simd_long2) -> simd_long4)
        добавить("simd.simd_make_long4_undef(simd_long3)", "simd_long4", "simd.simd_make_long4_undef as @Sendable (simd_long3) -> simd_long4", simd.simd_make_long4_undef as @Sendable (simd_long3) -> simd_long4)
        добавить("simd.simd_make_long8_undef(simd_long1)", "simd_long8", "simd.simd_make_long8_undef as @Sendable (simd_long1) -> simd_long8", simd.simd_make_long8_undef as @Sendable (simd_long1) -> simd_long8)
        добавить("simd.simd_make_long8_undef(simd_long2)", "simd_long8", "simd.simd_make_long8_undef as @Sendable (simd_long2) -> simd_long8", simd.simd_make_long8_undef as @Sendable (simd_long2) -> simd_long8)
        добавить("simd.simd_make_long8_undef(simd_long3)", "simd_long8", "simd.simd_make_long8_undef as @Sendable (simd_long3) -> simd_long8", simd.simd_make_long8_undef as @Sendable (simd_long3) -> simd_long8)
        добавить("simd.simd_make_long8_undef(simd_long4)", "simd_long8", "simd.simd_make_long8_undef as @Sendable (simd_long4) -> simd_long8", simd.simd_make_long8_undef as @Sendable (simd_long4) -> simd_long8)
    }

    private mutating func часть96() {
        добавить("simd.simd_make_short16_undef(Int16)", "simd_short16", "simd.simd_make_short16_undef as @Sendable (Int16) -> simd_short16", simd.simd_make_short16_undef as @Sendable (Int16) -> simd_short16)
        добавить("simd.simd_make_short16_undef(simd_short2)", "simd_short16", "simd.simd_make_short16_undef as @Sendable (simd_short2) -> simd_short16", simd.simd_make_short16_undef as @Sendable (simd_short2) -> simd_short16)
        добавить("simd.simd_make_short16_undef(simd_short3)", "simd_short16", "simd.simd_make_short16_undef as @Sendable (simd_short3) -> simd_short16", simd.simd_make_short16_undef as @Sendable (simd_short3) -> simd_short16)
        добавить("simd.simd_make_short16_undef(simd_short4)", "simd_short16", "simd.simd_make_short16_undef as @Sendable (simd_short4) -> simd_short16", simd.simd_make_short16_undef as @Sendable (simd_short4) -> simd_short16)
        добавить("simd.simd_make_short16_undef(simd_short8)", "simd_short16", "simd.simd_make_short16_undef as @Sendable (simd_short8) -> simd_short16", simd.simd_make_short16_undef as @Sendable (simd_short8) -> simd_short16)
        добавить("simd.simd_make_short2_undef(Int16)", "simd_short2", "simd.simd_make_short2_undef as @Sendable (Int16) -> simd_short2", simd.simd_make_short2_undef as @Sendable (Int16) -> simd_short2)
        добавить("simd.simd_make_short32_undef(Int16)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (Int16) -> simd_short32", simd.simd_make_short32_undef as @Sendable (Int16) -> simd_short32)
        добавить("simd.simd_make_short32_undef(simd_short16)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (simd_short16) -> simd_short32", simd.simd_make_short32_undef as @Sendable (simd_short16) -> simd_short32)
        добавить("simd.simd_make_short32_undef(simd_short2)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (simd_short2) -> simd_short32", simd.simd_make_short32_undef as @Sendable (simd_short2) -> simd_short32)
        добавить("simd.simd_make_short32_undef(simd_short3)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (simd_short3) -> simd_short32", simd.simd_make_short32_undef as @Sendable (simd_short3) -> simd_short32)
        добавить("simd.simd_make_short32_undef(simd_short4)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (simd_short4) -> simd_short32", simd.simd_make_short32_undef as @Sendable (simd_short4) -> simd_short32)
        добавить("simd.simd_make_short32_undef(simd_short8)", "simd_short32", "simd.simd_make_short32_undef as @Sendable (simd_short8) -> simd_short32", simd.simd_make_short32_undef as @Sendable (simd_short8) -> simd_short32)
        добавить("simd.simd_make_short3_undef(Int16)", "simd_short3", "simd.simd_make_short3_undef as @Sendable (Int16) -> simd_short3", simd.simd_make_short3_undef as @Sendable (Int16) -> simd_short3)
        добавить("simd.simd_make_short3_undef(simd_short2)", "simd_short3", "simd.simd_make_short3_undef as @Sendable (simd_short2) -> simd_short3", simd.simd_make_short3_undef as @Sendable (simd_short2) -> simd_short3)
        добавить("simd.simd_make_short4_undef(Int16)", "simd_short4", "simd.simd_make_short4_undef as @Sendable (Int16) -> simd_short4", simd.simd_make_short4_undef as @Sendable (Int16) -> simd_short4)
        добавить("simd.simd_make_short4_undef(simd_short2)", "simd_short4", "simd.simd_make_short4_undef as @Sendable (simd_short2) -> simd_short4", simd.simd_make_short4_undef as @Sendable (simd_short2) -> simd_short4)
        добавить("simd.simd_make_short4_undef(simd_short3)", "simd_short4", "simd.simd_make_short4_undef as @Sendable (simd_short3) -> simd_short4", simd.simd_make_short4_undef as @Sendable (simd_short3) -> simd_short4)
        добавить("simd.simd_make_short8_undef(Int16)", "simd_short8", "simd.simd_make_short8_undef as @Sendable (Int16) -> simd_short8", simd.simd_make_short8_undef as @Sendable (Int16) -> simd_short8)
        добавить("simd.simd_make_short8_undef(simd_short2)", "simd_short8", "simd.simd_make_short8_undef as @Sendable (simd_short2) -> simd_short8", simd.simd_make_short8_undef as @Sendable (simd_short2) -> simd_short8)
        добавить("simd.simd_make_short8_undef(simd_short3)", "simd_short8", "simd.simd_make_short8_undef as @Sendable (simd_short3) -> simd_short8", simd.simd_make_short8_undef as @Sendable (simd_short3) -> simd_short8)
        добавить("simd.simd_make_short8_undef(simd_short4)", "simd_short8", "simd.simd_make_short8_undef as @Sendable (simd_short4) -> simd_short8", simd.simd_make_short8_undef as @Sendable (simd_short4) -> simd_short8)
        добавить("simd.simd_make_uchar16_undef(UInt8)", "simd_uchar16", "simd.simd_make_uchar16_undef as @Sendable (UInt8) -> simd_uchar16", simd.simd_make_uchar16_undef as @Sendable (UInt8) -> simd_uchar16)
        добавить("simd.simd_make_uchar16_undef(simd_uchar2)", "simd_uchar16", "simd.simd_make_uchar16_undef as @Sendable (simd_uchar2) -> simd_uchar16", simd.simd_make_uchar16_undef as @Sendable (simd_uchar2) -> simd_uchar16)
        добавить("simd.simd_make_uchar16_undef(simd_uchar3)", "simd_uchar16", "simd.simd_make_uchar16_undef as @Sendable (simd_uchar3) -> simd_uchar16", simd.simd_make_uchar16_undef as @Sendable (simd_uchar3) -> simd_uchar16)
        добавить("simd.simd_make_uchar16_undef(simd_uchar4)", "simd_uchar16", "simd.simd_make_uchar16_undef as @Sendable (simd_uchar4) -> simd_uchar16", simd.simd_make_uchar16_undef as @Sendable (simd_uchar4) -> simd_uchar16)
        добавить("simd.simd_make_uchar16_undef(simd_uchar8)", "simd_uchar16", "simd.simd_make_uchar16_undef as @Sendable (simd_uchar8) -> simd_uchar16", simd.simd_make_uchar16_undef as @Sendable (simd_uchar8) -> simd_uchar16)
        добавить("simd.simd_make_uchar2_undef(UInt8)", "simd_uchar2", "simd.simd_make_uchar2_undef as @Sendable (UInt8) -> simd_uchar2", simd.simd_make_uchar2_undef as @Sendable (UInt8) -> simd_uchar2)
        добавить("simd.simd_make_uchar32_undef(UInt8)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (UInt8) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (UInt8) -> simd_uchar32)
        добавить("simd.simd_make_uchar32_undef(simd_uchar16)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (simd_uchar16) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (simd_uchar16) -> simd_uchar32)
        добавить("simd.simd_make_uchar32_undef(simd_uchar2)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (simd_uchar2) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (simd_uchar2) -> simd_uchar32)
        добавить("simd.simd_make_uchar32_undef(simd_uchar3)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (simd_uchar3) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (simd_uchar3) -> simd_uchar32)
        добавить("simd.simd_make_uchar32_undef(simd_uchar4)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (simd_uchar4) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (simd_uchar4) -> simd_uchar32)
        добавить("simd.simd_make_uchar32_undef(simd_uchar8)", "simd_uchar32", "simd.simd_make_uchar32_undef as @Sendable (simd_uchar8) -> simd_uchar32", simd.simd_make_uchar32_undef as @Sendable (simd_uchar8) -> simd_uchar32)
        добавить("simd.simd_make_uchar3_undef(UInt8)", "simd_uchar3", "simd.simd_make_uchar3_undef as @Sendable (UInt8) -> simd_uchar3", simd.simd_make_uchar3_undef as @Sendable (UInt8) -> simd_uchar3)
    }
}
#endif
