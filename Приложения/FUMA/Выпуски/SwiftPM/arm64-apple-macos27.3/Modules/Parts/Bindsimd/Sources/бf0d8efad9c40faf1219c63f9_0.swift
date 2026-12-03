// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf0d8efad9c40faf1219c63f9_0() {
        часть0()
        часть48()
        часть96()
    }

    private mutating func часть0() {
        добавить("simd.SIMD_COMPILER_HAS_REQUIRED_FEATURES() get", "Int32", "{ simd.SIMD_COMPILER_HAS_REQUIRED_FEATURES } as @Sendable () -> Int32", { simd.SIMD_COMPILER_HAS_REQUIRED_FEATURES } as @Sendable () -> Int32)
        добавить("simd.SIMD_CURRENT_LIBRARY_VERSION() get", "Int32", "{ simd.SIMD_CURRENT_LIBRARY_VERSION } as @Sendable () -> Int32", { simd.SIMD_CURRENT_LIBRARY_VERSION } as @Sendable () -> Int32)
        добавить("simd.SIMD_LIBRARY_VERSION() get", "Int32", "{ simd.SIMD_LIBRARY_VERSION } as @Sendable () -> Int32", { simd.SIMD_LIBRARY_VERSION } as @Sendable () -> Int32)
        #if arch(arm64)
        добавить("simd.abs(simd_half16)", "simd_half16", "simd.abs as @Sendable (simd_half16) -> simd_half16", simd.abs as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.abs(simd_half2)", "simd_half2", "simd.abs as @Sendable (simd_half2) -> simd_half2", simd.abs as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.abs(simd_half3)", "simd_half3", "simd.abs as @Sendable (simd_half3) -> simd_half3", simd.abs as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.abs(simd_half32)", "simd_half32", "simd.abs as @Sendable (simd_half32) -> simd_half32", simd.abs as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.abs(simd_half4)", "simd_half4", "simd.abs as @Sendable (simd_half4) -> simd_half4", simd.abs as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.abs(simd_half8)", "simd_half8", "simd.abs as @Sendable (simd_half8) -> simd_half8", simd.abs as @Sendable (simd_half8) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half16)", "simd_half16", "simd.ceil as @Sendable (simd_half16) -> simd_half16", simd.ceil as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half2)", "simd_half2", "simd.ceil as @Sendable (simd_half2) -> simd_half2", simd.ceil as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half3)", "simd_half3", "simd.ceil as @Sendable (simd_half3) -> simd_half3", simd.ceil as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half32)", "simd_half32", "simd.ceil as @Sendable (simd_half32) -> simd_half32", simd.ceil as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half4)", "simd_half4", "simd.ceil as @Sendable (simd_half4) -> simd_half4", simd.ceil as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.ceil(simd_half8)", "simd_half8", "simd.ceil as @Sendable (simd_half8) -> simd_half8", simd.ceil as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.dot(simd_quatd,simd_quatd)", "Double", "simd.dot as @Sendable (simd_quatd, simd_quatd) -> Double", simd.dot as @Sendable (simd_quatd, simd_quatd) -> Double)
        добавить("simd.dot(simd_quatf,simd_quatf)", "Float", "simd.dot as @Sendable (simd_quatf, simd_quatf) -> Float", simd.dot as @Sendable (simd_quatf, simd_quatf) -> Float)
        добавить("simd.exp(simd_quatd)", "simd_quatd", "simd.exp as @Sendable (simd_quatd) -> simd_quatd", simd.exp as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.exp(simd_quatf)", "simd_quatf", "simd.exp as @Sendable (simd_quatf) -> simd_quatf", simd.exp as @Sendable (simd_quatf) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.floor(simd_half16)", "simd_half16", "simd.floor as @Sendable (simd_half16) -> simd_half16", simd.floor as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.floor(simd_half2)", "simd_half2", "simd.floor as @Sendable (simd_half2) -> simd_half2", simd.floor as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.floor(simd_half3)", "simd_half3", "simd.floor as @Sendable (simd_half3) -> simd_half3", simd.floor as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.floor(simd_half32)", "simd_half32", "simd.floor as @Sendable (simd_half32) -> simd_half32", simd.floor as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.floor(simd_half4)", "simd_half4", "simd.floor as @Sendable (simd_half4) -> simd_half4", simd.floor as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.floor(simd_half8)", "simd_half8", "simd.floor as @Sendable (simd_half8) -> simd_half8", simd.floor as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.log(simd_quatd)", "simd_quatd", "simd.log as @Sendable (simd_quatd) -> simd_quatd", simd.log as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.log(simd_quatf)", "simd_quatf", "simd.log as @Sendable (simd_quatf) -> simd_quatf", simd.log as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.matrix_from_rows(SIMD2<Double>,SIMD2<Double>)", "simd_double2x2", "simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>) -> simd_double2x2", simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>) -> simd_double2x2)
        добавить("simd.matrix_from_rows(SIMD2<Double>,SIMD2<Double>,SIMD2<Double>)", "simd_double2x3", "simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> simd_double2x3", simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> simd_double2x3)
        добавить("simd.matrix_from_rows(SIMD2<Double>,SIMD2<Double>,SIMD2<Double>,SIMD2<Double>)", "simd_double2x4", "simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> simd_double2x4", simd.matrix_from_rows as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> simd_double2x4)
        добавить("simd.matrix_from_rows(SIMD2<Float>,SIMD2<Float>)", "simd_float2x2", "simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>) -> simd_float2x2", simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>) -> simd_float2x2)
        добавить("simd.matrix_from_rows(SIMD2<Float>,SIMD2<Float>,SIMD2<Float>)", "simd_float2x3", "simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> simd_float2x3", simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> simd_float2x3)
        добавить("simd.matrix_from_rows(SIMD2<Float>,SIMD2<Float>,SIMD2<Float>,SIMD2<Float>)", "simd_float2x4", "simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> simd_float2x4", simd.matrix_from_rows as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> simd_float2x4)
        добавить("simd.matrix_from_rows(SIMD3<Double>,SIMD3<Double>)", "simd_double3x2", "simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>) -> simd_double3x2", simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>) -> simd_double3x2)
        добавить("simd.matrix_from_rows(SIMD3<Double>,SIMD3<Double>,SIMD3<Double>)", "simd_double3x3", "simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> simd_double3x3", simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> simd_double3x3)
        добавить("simd.matrix_from_rows(SIMD3<Double>,SIMD3<Double>,SIMD3<Double>,SIMD3<Double>)", "simd_double3x4", "simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> simd_double3x4", simd.matrix_from_rows as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> simd_double3x4)
        добавить("simd.matrix_from_rows(SIMD3<Float>,SIMD3<Float>)", "simd_float3x2", "simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>) -> simd_float3x2", simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>) -> simd_float3x2)
        добавить("simd.matrix_from_rows(SIMD3<Float>,SIMD3<Float>,SIMD3<Float>)", "simd_float3x3", "simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> simd_float3x3", simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> simd_float3x3)
        добавить("simd.matrix_from_rows(SIMD3<Float>,SIMD3<Float>,SIMD3<Float>,SIMD3<Float>)", "simd_float3x4", "simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> simd_float3x4", simd.matrix_from_rows as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> simd_float3x4)
        добавить("simd.matrix_from_rows(SIMD4<Double>,SIMD4<Double>)", "simd_double4x2", "simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>) -> simd_double4x2", simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>) -> simd_double4x2)
        добавить("simd.matrix_from_rows(SIMD4<Double>,SIMD4<Double>,SIMD4<Double>)", "simd_double4x3", "simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> simd_double4x3", simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> simd_double4x3)
        добавить("simd.matrix_from_rows(SIMD4<Double>,SIMD4<Double>,SIMD4<Double>,SIMD4<Double>)", "simd_double4x4", "simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> simd_double4x4", simd.matrix_from_rows as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> simd_double4x4)
        добавить("simd.matrix_from_rows(SIMD4<Float>,SIMD4<Float>)", "simd_float4x2", "simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>) -> simd_float4x2", simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>) -> simd_float4x2)
        добавить("simd.matrix_from_rows(SIMD4<Float>,SIMD4<Float>,SIMD4<Float>)", "simd_float4x3", "simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> simd_float4x3", simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> simd_float4x3)
        добавить("simd.matrix_from_rows(SIMD4<Float>,SIMD4<Float>,SIMD4<Float>,SIMD4<Float>)", "simd_float4x4", "simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> simd_float4x4", simd.matrix_from_rows as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> simd_float4x4)
        добавить("simd.matrix_identity_double2x2() get", "simd_double2x2", "{ simd.matrix_identity_double2x2 } as @Sendable () -> simd_double2x2", { simd.matrix_identity_double2x2 } as @Sendable () -> simd_double2x2)
        добавить("simd.matrix_identity_double3x3() get", "simd_double3x3", "{ simd.matrix_identity_double3x3 } as @Sendable () -> simd_double3x3", { simd.matrix_identity_double3x3 } as @Sendable () -> simd_double3x3)
        добавить("simd.matrix_identity_double4x4() get", "simd_double4x4", "{ simd.matrix_identity_double4x4 } as @Sendable () -> simd_double4x4", { simd.matrix_identity_double4x4 } as @Sendable () -> simd_double4x4)
    }

    private mutating func часть48() {
        добавить("simd.matrix_identity_float2x2() get", "simd_float2x2", "{ simd.matrix_identity_float2x2 } as @Sendable () -> simd_float2x2", { simd.matrix_identity_float2x2 } as @Sendable () -> simd_float2x2)
        добавить("simd.matrix_identity_float3x3() get", "simd_float3x3", "{ simd.matrix_identity_float3x3 } as @Sendable () -> simd_float3x3", { simd.matrix_identity_float3x3 } as @Sendable () -> simd_float3x3)
        добавить("simd.matrix_identity_float4x4() get", "simd_float4x4", "{ simd.matrix_identity_float4x4 } as @Sendable () -> simd_float4x4", { simd.matrix_identity_float4x4 } as @Sendable () -> simd_float4x4)
        #if arch(arm64)
        добавить("simd.matrix_identity_half2x2() get", "simd_half2x2", "{ simd.matrix_identity_half2x2 } as @Sendable () -> simd_half2x2", { simd.matrix_identity_half2x2 } as @Sendable () -> simd_half2x2)
        #endif
        #if arch(arm64)
        добавить("simd.matrix_identity_half3x3() get", "simd_half3x3", "{ simd.matrix_identity_half3x3 } as @Sendable () -> simd_half3x3", { simd.matrix_identity_half3x3 } as @Sendable () -> simd_half3x3)
        #endif
        #if arch(arm64)
        добавить("simd.matrix_identity_half4x4() get", "simd_half4x4", "{ simd.matrix_identity_half4x4 } as @Sendable () -> simd_half4x4", { simd.matrix_identity_half4x4 } as @Sendable () -> simd_half4x4)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half16,Float16)", "simd_half16", "simd.max as @Sendable (simd_half16, Float16) -> simd_half16", simd.max as @Sendable (simd_half16, Float16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half16,simd_half16)", "simd_half16", "simd.max as @Sendable (simd_half16, simd_half16) -> simd_half16", simd.max as @Sendable (simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half2,Float16)", "simd_half2", "simd.max as @Sendable (simd_half2, Float16) -> simd_half2", simd.max as @Sendable (simd_half2, Float16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half2,simd_half2)", "simd_half2", "simd.max as @Sendable (simd_half2, simd_half2) -> simd_half2", simd.max as @Sendable (simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half3,Float16)", "simd_half3", "simd.max as @Sendable (simd_half3, Float16) -> simd_half3", simd.max as @Sendable (simd_half3, Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half3,simd_half3)", "simd_half3", "simd.max as @Sendable (simd_half3, simd_half3) -> simd_half3", simd.max as @Sendable (simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half32,Float16)", "simd_half32", "simd.max as @Sendable (simd_half32, Float16) -> simd_half32", simd.max as @Sendable (simd_half32, Float16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half32,simd_half32)", "simd_half32", "simd.max as @Sendable (simd_half32, simd_half32) -> simd_half32", simd.max as @Sendable (simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half4,Float16)", "simd_half4", "simd.max as @Sendable (simd_half4, Float16) -> simd_half4", simd.max as @Sendable (simd_half4, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half4,simd_half4)", "simd_half4", "simd.max as @Sendable (simd_half4, simd_half4) -> simd_half4", simd.max as @Sendable (simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half8,Float16)", "simd_half8", "simd.max as @Sendable (simd_half8, Float16) -> simd_half8", simd.max as @Sendable (simd_half8, Float16) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.max(simd_half8,simd_half8)", "simd_half8", "simd.max as @Sendable (simd_half8, simd_half8) -> simd_half8", simd.max as @Sendable (simd_half8, simd_half8) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half16,Float16)", "simd_half16", "simd.min as @Sendable (simd_half16, Float16) -> simd_half16", simd.min as @Sendable (simd_half16, Float16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half16,simd_half16)", "simd_half16", "simd.min as @Sendable (simd_half16, simd_half16) -> simd_half16", simd.min as @Sendable (simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half2,Float16)", "simd_half2", "simd.min as @Sendable (simd_half2, Float16) -> simd_half2", simd.min as @Sendable (simd_half2, Float16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half2,simd_half2)", "simd_half2", "simd.min as @Sendable (simd_half2, simd_half2) -> simd_half2", simd.min as @Sendable (simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half3,Float16)", "simd_half3", "simd.min as @Sendable (simd_half3, Float16) -> simd_half3", simd.min as @Sendable (simd_half3, Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half3,simd_half3)", "simd_half3", "simd.min as @Sendable (simd_half3, simd_half3) -> simd_half3", simd.min as @Sendable (simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half32,Float16)", "simd_half32", "simd.min as @Sendable (simd_half32, Float16) -> simd_half32", simd.min as @Sendable (simd_half32, Float16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half32,simd_half32)", "simd_half32", "simd.min as @Sendable (simd_half32, simd_half32) -> simd_half32", simd.min as @Sendable (simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half4,Float16)", "simd_half4", "simd.min as @Sendable (simd_half4, Float16) -> simd_half4", simd.min as @Sendable (simd_half4, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half4,simd_half4)", "simd_half4", "simd.min as @Sendable (simd_half4, simd_half4) -> simd_half4", simd.min as @Sendable (simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half8,Float16)", "simd_half8", "simd.min as @Sendable (simd_half8, Float16) -> simd_half8", simd.min as @Sendable (simd_half8, Float16) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.min(simd_half8,simd_half8)", "simd_half8", "simd.min as @Sendable (simd_half8, simd_half8) -> simd_half8", simd.min as @Sendable (simd_half8, simd_half8) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half16)", "simd_half16", "simd.rint as @Sendable (simd_half16) -> simd_half16", simd.rint as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half2)", "simd_half2", "simd.rint as @Sendable (simd_half2) -> simd_half2", simd.rint as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half3)", "simd_half3", "simd.rint as @Sendable (simd_half3) -> simd_half3", simd.rint as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half32)", "simd_half32", "simd.rint as @Sendable (simd_half32) -> simd_half32", simd.rint as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half4)", "simd_half4", "simd.rint as @Sendable (simd_half4) -> simd_half4", simd.rint as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.rint(simd_half8)", "simd_half8", "simd.rint as @Sendable (simd_half8) -> simd_half8", simd.rint as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_act(simd_quatd,simd_double3)", "simd_double3", "simd.simd_act as @Sendable (simd_quatd, simd_double3) -> simd_double3", simd.simd_act as @Sendable (simd_quatd, simd_double3) -> simd_double3)
        добавить("simd.simd_act(simd_quatf,simd_float3)", "simd_float3", "simd.simd_act as @Sendable (simd_quatf, simd_float3) -> simd_float3", simd.simd_act as @Sendable (simd_quatf, simd_float3) -> simd_float3)
        #if arch(arm64)
        добавить("simd.simd_act(simd_quath,simd_half3)", "simd_half3", "simd.simd_act as @Sendable (simd_quath, simd_half3) -> simd_half3", simd.simd_act as @Sendable (simd_quath, simd_half3) -> simd_half3)
        #endif
        добавить("simd.simd_add(simd_quatd,simd_quatd)", "simd_quatd", "simd.simd_add as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", simd.simd_add as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавить("simd.simd_add(simd_quatf,simd_quatf)", "simd_quatf", "simd.simd_add as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", simd.simd_add as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавить("simd.simd_add(simd_quath,simd_quath)", "simd_quath", "simd.simd_add as @Sendable (simd_quath, simd_quath) -> simd_quath", simd.simd_add as @Sendable (simd_quath, simd_quath) -> simd_quath)
        добавить("simd.simd_angle(simd_quatd)", "Double", "simd.simd_angle as @Sendable (simd_quatd) -> Double", simd.simd_angle as @Sendable (simd_quatd) -> Double)
        добавить("simd.simd_angle(simd_quatf)", "Float", "simd.simd_angle as @Sendable (simd_quatf) -> Float", simd.simd_angle as @Sendable (simd_quatf) -> Float)
        #if arch(arm64)
        добавить("simd.simd_angle(simd_quath)", "Float16", "simd.simd_angle as @Sendable (simd_quath) -> Float16", simd.simd_angle as @Sendable (simd_quath) -> Float16)
        #endif
        добавить("simd.simd_axis(simd_quatd)", "simd_double3", "simd.simd_axis as @Sendable (simd_quatd) -> simd_double3", simd.simd_axis as @Sendable (simd_quatd) -> simd_double3)
        добавить("simd.simd_axis(simd_quatf)", "simd_float3", "simd.simd_axis as @Sendable (simd_quatf) -> simd_float3", simd.simd_axis as @Sendable (simd_quatf) -> simd_float3)
        #if arch(arm64)
        добавить("simd.simd_axis(simd_quath)", "simd_half3", "simd.simd_axis as @Sendable (simd_quath) -> simd_half3", simd.simd_axis as @Sendable (simd_quath) -> simd_half3)
        #endif
    }

    private mutating func часть96() {
        добавить("simd.simd_bezier(simd_quatd,simd_quatd,simd_quatd,simd_quatd,Double)", "simd_quatd", "simd.simd_bezier as @Sendable (simd_quatd, simd_quatd, simd_quatd, simd_quatd, Double) -> simd_quatd", simd.simd_bezier as @Sendable (simd_quatd, simd_quatd, simd_quatd, simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_bezier(simd_quatf,simd_quatf,simd_quatf,simd_quatf,Float)", "simd_quatf", "simd.simd_bezier as @Sendable (simd_quatf, simd_quatf, simd_quatf, simd_quatf, Float) -> simd_quatf", simd.simd_bezier as @Sendable (simd_quatf, simd_quatf, simd_quatf, simd_quatf, Float) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.simd_bezier(simd_quath,simd_quath,simd_quath,simd_quath,Float16)", "simd_quath", "simd.simd_bezier as @Sendable (simd_quath, simd_quath, simd_quath, simd_quath, Float16) -> simd_quath", simd.simd_bezier as @Sendable (simd_quath, simd_quath, simd_quath, simd_quath, Float16) -> simd_quath)
        #endif
        добавить("simd.simd_conjugate(simd_quatd)", "simd_quatd", "simd.simd_conjugate as @Sendable (simd_quatd) -> simd_quatd", simd.simd_conjugate as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_conjugate(simd_quatf)", "simd_quatf", "simd.simd_conjugate as @Sendable (simd_quatf) -> simd_quatf", simd.simd_conjugate as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_conjugate(simd_quath)", "simd_quath", "simd.simd_conjugate as @Sendable (simd_quath) -> simd_quath", simd.simd_conjugate as @Sendable (simd_quath) -> simd_quath)
        добавить("simd.simd_dot(simd_quatd,simd_quatd)", "Double", "simd.simd_dot as @Sendable (simd_quatd, simd_quatd) -> Double", simd.simd_dot as @Sendable (simd_quatd, simd_quatd) -> Double)
        добавить("simd.simd_dot(simd_quatf,simd_quatf)", "Float", "simd.simd_dot as @Sendable (simd_quatf, simd_quatf) -> Float", simd.simd_dot as @Sendable (simd_quatf, simd_quatf) -> Float)
        #if arch(arm64)
        добавить("simd.simd_dot(simd_quath,simd_quath)", "Float16", "simd.simd_dot as @Sendable (simd_quath, simd_quath) -> Float16", simd.simd_dot as @Sendable (simd_quath, simd_quath) -> Float16)
        #endif
        добавить("simd.simd_double2x2.!=(simd_double2x2,simd_double2x2)", "Bool", "{ $0 != $1 } as @Sendable (simd_double2x2, simd_double2x2) -> Bool", { $0 != $1 } as @Sendable (simd_double2x2, simd_double2x2) -> Bool)
        добавить("simd.simd_double2x2.*(Double,simd_double2x2)", "simd_double2x2", "{ $0 * $1 } as @Sendable (Double, simd_double2x2) -> simd_double2x2", { $0 * $1 } as @Sendable (Double, simd_double2x2) -> simd_double2x2)
        добавить("simd.simd_double2x2.*(SIMD2<Double>,simd_double2x2)", "SIMD2<Double>", "{ $0 * $1 } as @Sendable (SIMD2<Double>, simd_double2x2) -> SIMD2<Double>", { $0 * $1 } as @Sendable (SIMD2<Double>, simd_double2x2) -> SIMD2<Double>)
        добавить("simd.simd_double2x2.*(simd_double2x2,Double)", "simd_double2x2", "{ $0 * $1 } as @Sendable (simd_double2x2, Double) -> simd_double2x2", { $0 * $1 } as @Sendable (simd_double2x2, Double) -> simd_double2x2)
        добавить("simd.simd_double2x2.*(simd_double2x2,SIMD2<Double>)", "SIMD2<Double>", "{ $0 * $1 } as @Sendable (simd_double2x2, SIMD2<Double>) -> SIMD2<Double>", { $0 * $1 } as @Sendable (simd_double2x2, SIMD2<Double>) -> SIMD2<Double>)
        добавитьИзменение("simd.simd_double2x2.*=(simd_double2x2,Double) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout simd_double2x2, Double) -> Void", { $0 *= $1 } as @Sendable (inout simd_double2x2, Double) -> Void)
        добавить("simd.simd_double2x2.+(simd_double2x2,simd_double2x2)", "simd_double2x2", "{ $0 + $1 } as @Sendable (simd_double2x2, simd_double2x2) -> simd_double2x2", { $0 + $1 } as @Sendable (simd_double2x2, simd_double2x2) -> simd_double2x2)
        добавитьИзменение("simd.simd_double2x2.+=(simd_double2x2,simd_double2x2) mutating", "Void", "{ $0 += $1 } as @Sendable (inout simd_double2x2, simd_double2x2) -> Void", { $0 += $1 } as @Sendable (inout simd_double2x2, simd_double2x2) -> Void)
        добавить("simd.simd_double2x2.-(simd_double2x2)", "simd_double2x2", "{ -$0 } as @Sendable (simd_double2x2) -> simd_double2x2", { -$0 } as @Sendable (simd_double2x2) -> simd_double2x2)
        добавить("simd.simd_double2x2.-(simd_double2x2,simd_double2x2)", "simd_double2x2", "{ $0 - $1 } as @Sendable (simd_double2x2, simd_double2x2) -> simd_double2x2", { $0 - $1 } as @Sendable (simd_double2x2, simd_double2x2) -> simd_double2x2)
        добавитьИзменение("simd.simd_double2x2.-=(simd_double2x2,simd_double2x2) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout simd_double2x2, simd_double2x2) -> Void", { $0 -= $1 } as @Sendable (inout simd_double2x2, simd_double2x2) -> Void)
        добавить("simd.simd_double2x2.==(simd_double2x2,simd_double2x2)", "Bool", "{ $0 == $1 } as @Sendable (simd_double2x2, simd_double2x2) -> Bool", { $0 == $1 } as @Sendable (simd_double2x2, simd_double2x2) -> Bool)
        добавить("simd.simd_double2x2.debugDescription(simd_double2x2)", "String", "{ $0.debugDescription } as @Sendable (simd_double2x2) -> String", { $0.debugDescription } as @Sendable (simd_double2x2) -> String)
        добавить("simd.simd_double2x2.determinant(simd_double2x2)", "Double", "{ $0.determinant } as @Sendable (simd_double2x2) -> Double", { $0.determinant } as @Sendable (simd_double2x2) -> Double)
        добавить("simd.simd_double2x2.init()", "simd_double2x2", "{ simd_double2x2() } as @Sendable () -> simd_double2x2", { simd_double2x2() } as @Sendable () -> simd_double2x2)
        добавить("simd.simd_double2x2.init(Double)", "simd_double2x2", "{ simd_double2x2($0) } as @Sendable (Double) -> simd_double2x2", { simd_double2x2($0) } as @Sendable (Double) -> simd_double2x2)
        добавить("simd.simd_double2x2.init(SIMD2<Double>,SIMD2<Double>)", "simd_double2x2", "{ simd_double2x2($0, $1) } as @Sendable (SIMD2<Double>, SIMD2<Double>) -> simd_double2x2", { simd_double2x2($0, $1) } as @Sendable (SIMD2<Double>, SIMD2<Double>) -> simd_double2x2)
        добавить("simd.simd_double2x2.init([SIMD2<Double>])", "simd_double2x2", "{ simd_double2x2($0) } as @Sendable ([SIMD2<Double>]) -> simd_double2x2", { simd_double2x2($0) } as @Sendable ([SIMD2<Double>]) -> simd_double2x2)
        добавить("simd.simd_double2x2.init(diagonal:SIMD2<Double>)", "simd_double2x2", "{ simd_double2x2(diagonal: $0) } as @Sendable (SIMD2<Double>) -> simd_double2x2", { simd_double2x2(diagonal: $0) } as @Sendable (SIMD2<Double>) -> simd_double2x2)
        добавить("simd.simd_double2x2.init(rows:[SIMD2<Double>])", "simd_double2x2", "{ simd_double2x2(rows: $0) } as @Sendable ([SIMD2<Double>]) -> simd_double2x2", { simd_double2x2(rows: $0) } as @Sendable ([SIMD2<Double>]) -> simd_double2x2)
        добавить("simd.simd_double2x2.inverse(simd_double2x2)", "simd_double2x2", "{ $0.inverse } as @Sendable (simd_double2x2) -> simd_double2x2", { $0.inverse } as @Sendable (simd_double2x2) -> simd_double2x2)
        добавить("simd.simd_double2x2.subscript(simd_double2x2,Int)", "SIMD2<Double>", "{ $0[$1] } as @Sendable (simd_double2x2, Int) -> SIMD2<Double>", { $0[$1] } as @Sendable (simd_double2x2, Int) -> SIMD2<Double>)
        добавить("simd.simd_double2x2.subscript(simd_double2x2,Int,Int)", "Double", "{ $0[$1, $2] } as @Sendable (simd_double2x2, Int, Int) -> Double", { $0[$1, $2] } as @Sendable (simd_double2x2, Int, Int) -> Double)
        добавить("simd.simd_double2x3.!=(simd_double2x3,simd_double2x3)", "Bool", "{ $0 != $1 } as @Sendable (simd_double2x3, simd_double2x3) -> Bool", { $0 != $1 } as @Sendable (simd_double2x3, simd_double2x3) -> Bool)
        добавить("simd.simd_double2x3.*(Double,simd_double2x3)", "simd_double2x3", "{ $0 * $1 } as @Sendable (Double, simd_double2x3) -> simd_double2x3", { $0 * $1 } as @Sendable (Double, simd_double2x3) -> simd_double2x3)
    }
}
#endif
