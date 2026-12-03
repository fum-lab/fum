// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf0d8efad9c40faf1219c63f9_6() {
        часть0()
        часть48()
        часть96()
    }

    private mutating func часть0() {
        добавить("simd.simd_negate(simd_quatd)", "simd_quatd", "simd.simd_negate as @Sendable (simd_quatd) -> simd_quatd", simd.simd_negate as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_negate(simd_quatf)", "simd_quatf", "simd.simd_negate as @Sendable (simd_quatf) -> simd_quatf", simd.simd_negate as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_negate(simd_quath)", "simd_quath", "simd.simd_negate as @Sendable (simd_quath) -> simd_quath", simd.simd_negate as @Sendable (simd_quath) -> simd_quath)
        добавить("simd.simd_normalize(simd_quatd)", "simd_quatd", "simd.simd_normalize as @Sendable (simd_quatd) -> simd_quatd", simd.simd_normalize as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_normalize(simd_quatf)", "simd_quatf", "simd.simd_normalize as @Sendable (simd_quatf) -> simd_quatf", simd.simd_normalize as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_normalize(simd_quath)", "simd_quath", "simd.simd_normalize as @Sendable (simd_quath) -> simd_quath", simd.simd_normalize as @Sendable (simd_quath) -> simd_quath)
        добавить("simd.simd_quatd.!=(simd_quatd,simd_quatd)", "Bool", "{ $0 != $1 } as @Sendable (simd_quatd, simd_quatd) -> Bool", { $0 != $1 } as @Sendable (simd_quatd, simd_quatd) -> Bool)
        добавить("simd.simd_quatd.*(Double,simd_quatd)", "simd_quatd", "{ $0 * $1 } as @Sendable (Double, simd_quatd) -> simd_quatd", { $0 * $1 } as @Sendable (Double, simd_quatd) -> simd_quatd)
        добавить("simd.simd_quatd.*(simd_quatd,Double)", "simd_quatd", "{ $0 * $1 } as @Sendable (simd_quatd, Double) -> simd_quatd", { $0 * $1 } as @Sendable (simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_quatd.*(simd_quatd,simd_quatd)", "simd_quatd", "{ $0 * $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", { $0 * $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавитьИзменение("simd.simd_quatd.*=(simd_quatd,Double) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout simd_quatd, Double) -> Void", { $0 *= $1 } as @Sendable (inout simd_quatd, Double) -> Void)
        добавитьИзменение("simd.simd_quatd.*=(simd_quatd,simd_quatd) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void", { $0 *= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void)
        добавить("simd.simd_quatd.+(simd_quatd,simd_quatd)", "simd_quatd", "{ $0 + $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", { $0 + $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавитьИзменение("simd.simd_quatd.+=(simd_quatd,simd_quatd) mutating", "Void", "{ $0 += $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void", { $0 += $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void)
        добавить("simd.simd_quatd.-(simd_quatd)", "simd_quatd", "{ -$0 } as @Sendable (simd_quatd) -> simd_quatd", { -$0 } as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_quatd.-(simd_quatd,simd_quatd)", "simd_quatd", "{ $0 - $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", { $0 - $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавитьИзменение("simd.simd_quatd.-=(simd_quatd,simd_quatd) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void", { $0 -= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void)
        добавить("simd.simd_quatd./(simd_quatd,Double)", "simd_quatd", "{ $0 / $1 } as @Sendable (simd_quatd, Double) -> simd_quatd", { $0 / $1 } as @Sendable (simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_quatd./(simd_quatd,simd_quatd)", "simd_quatd", "{ $0 / $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", { $0 / $1 } as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавитьИзменение("simd.simd_quatd./=(simd_quatd,Double) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout simd_quatd, Double) -> Void", { $0 /= $1 } as @Sendable (inout simd_quatd, Double) -> Void)
        добавитьИзменение("simd.simd_quatd./=(simd_quatd,simd_quatd) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void", { $0 /= $1 } as @Sendable (inout simd_quatd, simd_quatd) -> Void)
        добавить("simd.simd_quatd.==(simd_quatd,simd_quatd)", "Bool", "{ $0 == $1 } as @Sendable (simd_quatd, simd_quatd) -> Bool", { $0 == $1 } as @Sendable (simd_quatd, simd_quatd) -> Bool)
        добавить("simd.simd_quatd.act(simd_quatd,SIMD3<Double>)", "SIMD3<Double>", "{ $0.act($1) } as @Sendable (simd_quatd, SIMD3<Double>) -> SIMD3<Double>", { $0.act($1) } as @Sendable (simd_quatd, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.simd_quatd.angle(simd_quatd)", "Double", "{ $0.angle } as @Sendable (simd_quatd) -> Double", { $0.angle } as @Sendable (simd_quatd) -> Double)
        добавить("simd.simd_quatd.axis(simd_quatd)", "SIMD3<Double>", "{ $0.axis } as @Sendable (simd_quatd) -> SIMD3<Double>", { $0.axis } as @Sendable (simd_quatd) -> SIMD3<Double>)
        добавить("simd.simd_quatd.conjugate(simd_quatd)", "simd_quatd", "{ $0.conjugate } as @Sendable (simd_quatd) -> simd_quatd", { $0.conjugate } as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_quatd.debugDescription(simd_quatd)", "String", "{ $0.debugDescription } as @Sendable (simd_quatd) -> String", { $0.debugDescription } as @Sendable (simd_quatd) -> String)
        добавить("simd.simd_quatd.hashValue(simd_quatd)", "Int", "{ $0.hashValue } as @Sendable (simd_quatd) -> Int", { $0.hashValue } as @Sendable (simd_quatd) -> Int)
        добавить("simd.simd_quatd.imag(simd_quatd)", "SIMD3<Double>", "{ $0.imag } as @Sendable (simd_quatd) -> SIMD3<Double>", { $0.imag } as @Sendable (simd_quatd) -> SIMD3<Double>)
        добавитьИзменение("simd.simd_quatd.imag(simd_quatd,SIMD3<Double>) set", "Void", "{ $0.imag = $1 } as @Sendable (inout simd_quatd, SIMD3<Double>) -> Void", { $0.imag = $1 } as @Sendable (inout simd_quatd, SIMD3<Double>) -> Void)
        добавить("simd.simd_quatd.init()", "simd_quatd", "{ simd_quatd() } as @Sendable () -> simd_quatd", { simd_quatd() } as @Sendable () -> simd_quatd)
        добавить("simd.simd_quatd.init(angle:Double,axis:SIMD3<Double>)", "simd_quatd", "{ simd_quatd(angle: $0, axis: $1) } as @Sendable (Double, SIMD3<Double>) -> simd_quatd", { simd_quatd(angle: $0, axis: $1) } as @Sendable (Double, SIMD3<Double>) -> simd_quatd)
        добавить("simd.simd_quatd.init(from:SIMD3<Double>,to:SIMD3<Double>)", "simd_quatd", "{ simd_quatd(from: $0, to: $1) } as @Sendable (SIMD3<Double>, SIMD3<Double>) -> simd_quatd", { simd_quatd(from: $0, to: $1) } as @Sendable (SIMD3<Double>, SIMD3<Double>) -> simd_quatd)
        добавить("simd.simd_quatd.init(ix:Double,iy:Double,iz:Double,r:Double)", "simd_quatd", "{ simd_quatd(ix: $0, iy: $1, iz: $2, r: $3) } as @Sendable (Double, Double, Double, Double) -> simd_quatd", { simd_quatd(ix: $0, iy: $1, iz: $2, r: $3) } as @Sendable (Double, Double, Double, Double) -> simd_quatd)
        добавить("simd.simd_quatd.init(real:Double,imag:SIMD3<Double>)", "simd_quatd", "{ simd_quatd(real: $0, imag: $1) } as @Sendable (Double, SIMD3<Double>) -> simd_quatd", { simd_quatd(real: $0, imag: $1) } as @Sendable (Double, SIMD3<Double>) -> simd_quatd)
        добавить("simd.simd_quatd.init(simd_double3x3)", "simd_quatd", "{ simd_quatd($0) } as @Sendable (simd_double3x3) -> simd_quatd", { simd_quatd($0) } as @Sendable (simd_double3x3) -> simd_quatd)
        добавить("simd.simd_quatd.init(simd_double4x4)", "simd_quatd", "{ simd_quatd($0) } as @Sendable (simd_double4x4) -> simd_quatd", { simd_quatd($0) } as @Sendable (simd_double4x4) -> simd_quatd)
        добавить("simd.simd_quatd.init(vector:simd_double4)", "simd_quatd", "{ simd_quatd(vector: $0) } as @Sendable (simd_double4) -> simd_quatd", { simd_quatd(vector: $0) } as @Sendable (simd_double4) -> simd_quatd)
        добавить("simd.simd_quatd.inverse(simd_quatd)", "simd_quatd", "{ $0.inverse } as @Sendable (simd_quatd) -> simd_quatd", { $0.inverse } as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_quatd.length(simd_quatd)", "Double", "{ $0.length } as @Sendable (simd_quatd) -> Double", { $0.length } as @Sendable (simd_quatd) -> Double)
        добавить("simd.simd_quatd.normalized(simd_quatd)", "simd_quatd", "{ $0.normalized } as @Sendable (simd_quatd) -> simd_quatd", { $0.normalized } as @Sendable (simd_quatd) -> simd_quatd)
        добавить("simd.simd_quatd.real(simd_quatd)", "Double", "{ $0.real } as @Sendable (simd_quatd) -> Double", { $0.real } as @Sendable (simd_quatd) -> Double)
        добавитьИзменение("simd.simd_quatd.real(simd_quatd,Double) set", "Void", "{ $0.real = $1 } as @Sendable (inout simd_quatd, Double) -> Void", { $0.real = $1 } as @Sendable (inout simd_quatd, Double) -> Void)
        добавить("simd.simd_quatd.vector(simd_quatd)", "simd_double4", "{ $0.vector } as @Sendable (simd_quatd) -> simd_double4", { $0.vector } as @Sendable (simd_quatd) -> simd_double4)
        добавить("simd.simd_quaternion(Double,Double,Double,Double)", "simd_quatd", "simd.simd_quaternion as @Sendable (Double, Double, Double, Double) -> simd_quatd", simd.simd_quaternion as @Sendable (Double, Double, Double, Double) -> simd_quatd)
        добавить("simd.simd_quaternion(Double,simd_double3)", "simd_quatd", "simd.simd_quaternion as @Sendable (Double, simd_double3) -> simd_quatd", simd.simd_quaternion as @Sendable (Double, simd_double3) -> simd_quatd)
        добавить("simd.simd_quaternion(Float,Float,Float,Float)", "simd_quatf", "simd.simd_quaternion as @Sendable (Float, Float, Float, Float) -> simd_quatf", simd.simd_quaternion as @Sendable (Float, Float, Float, Float) -> simd_quatf)
        добавить("simd.simd_quaternion(Float,simd_float3)", "simd_quatf", "simd.simd_quaternion as @Sendable (Float, simd_float3) -> simd_quatf", simd.simd_quaternion as @Sendable (Float, simd_float3) -> simd_quatf)
    }

    private mutating func часть48() {
        #if arch(arm64)
        добавить("simd.simd_quaternion(Float16,Float16,Float16,Float16)", "simd_quath", "simd.simd_quaternion as @Sendable (Float16, Float16, Float16, Float16) -> simd_quath", simd.simd_quaternion as @Sendable (Float16, Float16, Float16, Float16) -> simd_quath)
        #endif
        #if arch(arm64)
        добавить("simd.simd_quaternion(Float16,simd_half3)", "simd_quath", "simd.simd_quaternion as @Sendable (Float16, simd_half3) -> simd_quath", simd.simd_quaternion as @Sendable (Float16, simd_half3) -> simd_quath)
        #endif
        добавить("simd.simd_quaternion(simd_double3,simd_double3)", "simd_quatd", "simd.simd_quaternion as @Sendable (simd_double3, simd_double3) -> simd_quatd", simd.simd_quaternion as @Sendable (simd_double3, simd_double3) -> simd_quatd)
        добавить("simd.simd_quaternion(simd_double3x3)", "simd_quatd", "simd.simd_quaternion as @Sendable (simd_double3x3) -> simd_quatd", simd.simd_quaternion as @Sendable (simd_double3x3) -> simd_quatd)
        добавить("simd.simd_quaternion(simd_double4)", "simd_quatd", "simd.simd_quaternion as @Sendable (simd_double4) -> simd_quatd", simd.simd_quaternion as @Sendable (simd_double4) -> simd_quatd)
        добавить("simd.simd_quaternion(simd_double4x4)", "simd_quatd", "simd.simd_quaternion as @Sendable (simd_double4x4) -> simd_quatd", simd.simd_quaternion as @Sendable (simd_double4x4) -> simd_quatd)
        добавить("simd.simd_quaternion(simd_float3,simd_float3)", "simd_quatf", "simd.simd_quaternion as @Sendable (simd_float3, simd_float3) -> simd_quatf", simd.simd_quaternion as @Sendable (simd_float3, simd_float3) -> simd_quatf)
        добавить("simd.simd_quaternion(simd_float3x3)", "simd_quatf", "simd.simd_quaternion as @Sendable (simd_float3x3) -> simd_quatf", simd.simd_quaternion as @Sendable (simd_float3x3) -> simd_quatf)
        добавить("simd.simd_quaternion(simd_float4)", "simd_quatf", "simd.simd_quaternion as @Sendable (simd_float4) -> simd_quatf", simd.simd_quaternion as @Sendable (simd_float4) -> simd_quatf)
        добавить("simd.simd_quaternion(simd_float4x4)", "simd_quatf", "simd.simd_quaternion as @Sendable (simd_float4x4) -> simd_quatf", simd.simd_quaternion as @Sendable (simd_float4x4) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.simd_quaternion(simd_half3,simd_half3)", "simd_quath", "simd.simd_quaternion as @Sendable (simd_half3, simd_half3) -> simd_quath", simd.simd_quaternion as @Sendable (simd_half3, simd_half3) -> simd_quath)
        #endif
        #if arch(arm64)
        добавить("simd.simd_quaternion(simd_half3x3)", "simd_quath", "simd.simd_quaternion as @Sendable (simd_half3x3) -> simd_quath", simd.simd_quaternion as @Sendable (simd_half3x3) -> simd_quath)
        #endif
        #if arch(arm64)
        добавить("simd.simd_quaternion(simd_half4)", "simd_quath", "simd.simd_quaternion as @Sendable (simd_half4) -> simd_quath", simd.simd_quaternion as @Sendable (simd_half4) -> simd_quath)
        #endif
        #if arch(arm64)
        добавить("simd.simd_quaternion(simd_half4x4)", "simd_quath", "simd.simd_quaternion as @Sendable (simd_half4x4) -> simd_quath", simd.simd_quaternion as @Sendable (simd_half4x4) -> simd_quath)
        #endif
        добавить("simd.simd_quatf.!=(simd_quatf,simd_quatf)", "Bool", "{ $0 != $1 } as @Sendable (simd_quatf, simd_quatf) -> Bool", { $0 != $1 } as @Sendable (simd_quatf, simd_quatf) -> Bool)
        добавить("simd.simd_quatf.*(Float,simd_quatf)", "simd_quatf", "{ $0 * $1 } as @Sendable (Float, simd_quatf) -> simd_quatf", { $0 * $1 } as @Sendable (Float, simd_quatf) -> simd_quatf)
        добавить("simd.simd_quatf.*(simd_quatf,Float)", "simd_quatf", "{ $0 * $1 } as @Sendable (simd_quatf, Float) -> simd_quatf", { $0 * $1 } as @Sendable (simd_quatf, Float) -> simd_quatf)
        добавить("simd.simd_quatf.*(simd_quatf,simd_quatf)", "simd_quatf", "{ $0 * $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", { $0 * $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавитьИзменение("simd.simd_quatf.*=(simd_quatf,Float) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout simd_quatf, Float) -> Void", { $0 *= $1 } as @Sendable (inout simd_quatf, Float) -> Void)
        добавитьИзменение("simd.simd_quatf.*=(simd_quatf,simd_quatf) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void", { $0 *= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void)
        добавить("simd.simd_quatf.+(simd_quatf,simd_quatf)", "simd_quatf", "{ $0 + $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", { $0 + $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавитьИзменение("simd.simd_quatf.+=(simd_quatf,simd_quatf) mutating", "Void", "{ $0 += $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void", { $0 += $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void)
        добавить("simd.simd_quatf.-(simd_quatf)", "simd_quatf", "{ -$0 } as @Sendable (simd_quatf) -> simd_quatf", { -$0 } as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_quatf.-(simd_quatf,simd_quatf)", "simd_quatf", "{ $0 - $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", { $0 - $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавитьИзменение("simd.simd_quatf.-=(simd_quatf,simd_quatf) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void", { $0 -= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void)
        добавить("simd.simd_quatf./(simd_quatf,Float)", "simd_quatf", "{ $0 / $1 } as @Sendable (simd_quatf, Float) -> simd_quatf", { $0 / $1 } as @Sendable (simd_quatf, Float) -> simd_quatf)
        добавить("simd.simd_quatf./(simd_quatf,simd_quatf)", "simd_quatf", "{ $0 / $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", { $0 / $1 } as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавитьИзменение("simd.simd_quatf./=(simd_quatf,Float) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout simd_quatf, Float) -> Void", { $0 /= $1 } as @Sendable (inout simd_quatf, Float) -> Void)
        добавитьИзменение("simd.simd_quatf./=(simd_quatf,simd_quatf) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void", { $0 /= $1 } as @Sendable (inout simd_quatf, simd_quatf) -> Void)
        добавить("simd.simd_quatf.==(simd_quatf,simd_quatf)", "Bool", "{ $0 == $1 } as @Sendable (simd_quatf, simd_quatf) -> Bool", { $0 == $1 } as @Sendable (simd_quatf, simd_quatf) -> Bool)
        добавить("simd.simd_quatf.act(simd_quatf,SIMD3<Float>)", "SIMD3<Float>", "{ $0.act($1) } as @Sendable (simd_quatf, SIMD3<Float>) -> SIMD3<Float>", { $0.act($1) } as @Sendable (simd_quatf, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.simd_quatf.angle(simd_quatf)", "Float", "{ $0.angle } as @Sendable (simd_quatf) -> Float", { $0.angle } as @Sendable (simd_quatf) -> Float)
        добавить("simd.simd_quatf.axis(simd_quatf)", "SIMD3<Float>", "{ $0.axis } as @Sendable (simd_quatf) -> SIMD3<Float>", { $0.axis } as @Sendable (simd_quatf) -> SIMD3<Float>)
        добавить("simd.simd_quatf.conjugate(simd_quatf)", "simd_quatf", "{ $0.conjugate } as @Sendable (simd_quatf) -> simd_quatf", { $0.conjugate } as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_quatf.debugDescription(simd_quatf)", "String", "{ $0.debugDescription } as @Sendable (simd_quatf) -> String", { $0.debugDescription } as @Sendable (simd_quatf) -> String)
        добавить("simd.simd_quatf.hashValue(simd_quatf)", "Int", "{ $0.hashValue } as @Sendable (simd_quatf) -> Int", { $0.hashValue } as @Sendable (simd_quatf) -> Int)
        добавить("simd.simd_quatf.imag(simd_quatf)", "SIMD3<Float>", "{ $0.imag } as @Sendable (simd_quatf) -> SIMD3<Float>", { $0.imag } as @Sendable (simd_quatf) -> SIMD3<Float>)
        добавитьИзменение("simd.simd_quatf.imag(simd_quatf,SIMD3<Float>) set", "Void", "{ $0.imag = $1 } as @Sendable (inout simd_quatf, SIMD3<Float>) -> Void", { $0.imag = $1 } as @Sendable (inout simd_quatf, SIMD3<Float>) -> Void)
        добавить("simd.simd_quatf.init()", "simd_quatf", "{ simd_quatf() } as @Sendable () -> simd_quatf", { simd_quatf() } as @Sendable () -> simd_quatf)
        добавить("simd.simd_quatf.init(angle:Float,axis:SIMD3<Float>)", "simd_quatf", "{ simd_quatf(angle: $0, axis: $1) } as @Sendable (Float, SIMD3<Float>) -> simd_quatf", { simd_quatf(angle: $0, axis: $1) } as @Sendable (Float, SIMD3<Float>) -> simd_quatf)
        добавить("simd.simd_quatf.init(from:SIMD3<Float>,to:SIMD3<Float>)", "simd_quatf", "{ simd_quatf(from: $0, to: $1) } as @Sendable (SIMD3<Float>, SIMD3<Float>) -> simd_quatf", { simd_quatf(from: $0, to: $1) } as @Sendable (SIMD3<Float>, SIMD3<Float>) -> simd_quatf)
        добавить("simd.simd_quatf.init(ix:Float,iy:Float,iz:Float,r:Float)", "simd_quatf", "{ simd_quatf(ix: $0, iy: $1, iz: $2, r: $3) } as @Sendable (Float, Float, Float, Float) -> simd_quatf", { simd_quatf(ix: $0, iy: $1, iz: $2, r: $3) } as @Sendable (Float, Float, Float, Float) -> simd_quatf)
        добавить("simd.simd_quatf.init(real:Float,imag:SIMD3<Float>)", "simd_quatf", "{ simd_quatf(real: $0, imag: $1) } as @Sendable (Float, SIMD3<Float>) -> simd_quatf", { simd_quatf(real: $0, imag: $1) } as @Sendable (Float, SIMD3<Float>) -> simd_quatf)
        добавить("simd.simd_quatf.init(simd_float3x3)", "simd_quatf", "{ simd_quatf($0) } as @Sendable (simd_float3x3) -> simd_quatf", { simd_quatf($0) } as @Sendable (simd_float3x3) -> simd_quatf)
        добавить("simd.simd_quatf.init(simd_float4x4)", "simd_quatf", "{ simd_quatf($0) } as @Sendable (simd_float4x4) -> simd_quatf", { simd_quatf($0) } as @Sendable (simd_float4x4) -> simd_quatf)
        добавить("simd.simd_quatf.init(vector:simd_float4)", "simd_quatf", "{ simd_quatf(vector: $0) } as @Sendable (simd_float4) -> simd_quatf", { simd_quatf(vector: $0) } as @Sendable (simd_float4) -> simd_quatf)
        добавить("simd.simd_quatf.inverse(simd_quatf)", "simd_quatf", "{ $0.inverse } as @Sendable (simd_quatf) -> simd_quatf", { $0.inverse } as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_quatf.length(simd_quatf)", "Float", "{ $0.length } as @Sendable (simd_quatf) -> Float", { $0.length } as @Sendable (simd_quatf) -> Float)
    }

    private mutating func часть96() {
        добавить("simd.simd_quatf.normalized(simd_quatf)", "simd_quatf", "{ $0.normalized } as @Sendable (simd_quatf) -> simd_quatf", { $0.normalized } as @Sendable (simd_quatf) -> simd_quatf)
        добавить("simd.simd_quatf.real(simd_quatf)", "Float", "{ $0.real } as @Sendable (simd_quatf) -> Float", { $0.real } as @Sendable (simd_quatf) -> Float)
        добавитьИзменение("simd.simd_quatf.real(simd_quatf,Float) set", "Void", "{ $0.real = $1 } as @Sendable (inout simd_quatf, Float) -> Void", { $0.real = $1 } as @Sendable (inout simd_quatf, Float) -> Void)
        добавить("simd.simd_quatf.vector(simd_quatf)", "simd_float4", "{ $0.vector } as @Sendable (simd_quatf) -> simd_float4", { $0.vector } as @Sendable (simd_quatf) -> simd_float4)
        добавить("simd.simd_quath.init()", "simd_quath", "{ simd_quath() } as @Sendable () -> simd_quath", { simd_quath() } as @Sendable () -> simd_quath)
        #if arch(arm64)
        добавить("simd.simd_quath.init(vector:simd_half4)", "simd_quath", "{ simd_quath(vector: $0) } as @Sendable (simd_half4) -> simd_quath", { simd_quath(vector: $0) } as @Sendable (simd_half4) -> simd_quath)
        #endif
        #if arch(arm64)
        добавить("simd.simd_quath.vector(simd_quath)", "simd_half4", "{ $0.vector } as @Sendable (simd_quath) -> simd_half4", { $0.vector } as @Sendable (simd_quath) -> simd_half4)
        #endif
        добавить("simd.simd_real(simd_quatd)", "Double", "simd.simd_real as @Sendable (simd_quatd) -> Double", simd.simd_real as @Sendable (simd_quatd) -> Double)
        добавить("simd.simd_real(simd_quatf)", "Float", "simd.simd_real as @Sendable (simd_quatf) -> Float", simd.simd_real as @Sendable (simd_quatf) -> Float)
        #if arch(arm64)
        добавить("simd.simd_real(simd_quath)", "Float16", "simd.simd_real as @Sendable (simd_quath) -> Float16", simd.simd_real as @Sendable (simd_quath) -> Float16)
        #endif
        добавить("simd.simd_slerp(simd_quatd,simd_quatd,Double)", "simd_quatd", "simd.simd_slerp as @Sendable (simd_quatd, simd_quatd, Double) -> simd_quatd", simd.simd_slerp as @Sendable (simd_quatd, simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_slerp(simd_quatf,simd_quatf,Float)", "simd_quatf", "simd.simd_slerp as @Sendable (simd_quatf, simd_quatf, Float) -> simd_quatf", simd.simd_slerp as @Sendable (simd_quatf, simd_quatf, Float) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.simd_slerp(simd_quath,simd_quath,Float16)", "simd_quath", "simd.simd_slerp as @Sendable (simd_quath, simd_quath, Float16) -> simd_quath", simd.simd_slerp as @Sendable (simd_quath, simd_quath, Float16) -> simd_quath)
        #endif
        добавить("simd.simd_slerp_longest(simd_quatd,simd_quatd,Double)", "simd_quatd", "simd.simd_slerp_longest as @Sendable (simd_quatd, simd_quatd, Double) -> simd_quatd", simd.simd_slerp_longest as @Sendable (simd_quatd, simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_slerp_longest(simd_quatf,simd_quatf,Float)", "simd_quatf", "simd.simd_slerp_longest as @Sendable (simd_quatf, simd_quatf, Float) -> simd_quatf", simd.simd_slerp_longest as @Sendable (simd_quatf, simd_quatf, Float) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.simd_slerp_longest(simd_quath,simd_quath,Float16)", "simd_quath", "simd.simd_slerp_longest as @Sendable (simd_quath, simd_quath, Float16) -> simd_quath", simd.simd_slerp_longest as @Sendable (simd_quath, simd_quath, Float16) -> simd_quath)
        #endif
        добавить("simd.simd_spline(simd_quatd,simd_quatd,simd_quatd,simd_quatd,Double)", "simd_quatd", "simd.simd_spline as @Sendable (simd_quatd, simd_quatd, simd_quatd, simd_quatd, Double) -> simd_quatd", simd.simd_spline as @Sendable (simd_quatd, simd_quatd, simd_quatd, simd_quatd, Double) -> simd_quatd)
        добавить("simd.simd_spline(simd_quatf,simd_quatf,simd_quatf,simd_quatf,Float)", "simd_quatf", "simd.simd_spline as @Sendable (simd_quatf, simd_quatf, simd_quatf, simd_quatf, Float) -> simd_quatf", simd.simd_spline as @Sendable (simd_quatf, simd_quatf, simd_quatf, simd_quatf, Float) -> simd_quatf)
        #if arch(arm64)
        добавить("simd.simd_spline(simd_quath,simd_quath,simd_quath,simd_quath,Float16)", "simd_quath", "simd.simd_spline as @Sendable (simd_quath, simd_quath, simd_quath, simd_quath, Float16) -> simd_quath", simd.simd_spline as @Sendable (simd_quath, simd_quath, simd_quath, simd_quath, Float16) -> simd_quath)
        #endif
        добавить("simd.simd_sub(simd_quatd,simd_quatd)", "simd_quatd", "simd.simd_sub as @Sendable (simd_quatd, simd_quatd) -> simd_quatd", simd.simd_sub as @Sendable (simd_quatd, simd_quatd) -> simd_quatd)
        добавить("simd.simd_sub(simd_quatf,simd_quatf)", "simd_quatf", "simd.simd_sub as @Sendable (simd_quatf, simd_quatf) -> simd_quatf", simd.simd_sub as @Sendable (simd_quatf, simd_quatf) -> simd_quatf)
        добавить("simd.simd_sub(simd_quath,simd_quath)", "simd_quath", "simd.simd_sub as @Sendable (simd_quath, simd_quath) -> simd_quath", simd.simd_sub as @Sendable (simd_quath, simd_quath) -> simd_quath)
        #if arch(arm64)
        добавить("simd.sqrt(simd_half16)", "simd_half16", "simd.sqrt as @Sendable (simd_half16) -> simd_half16", simd.sqrt as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.sqrt(simd_half2)", "simd_half2", "simd.sqrt as @Sendable (simd_half2) -> simd_half2", simd.sqrt as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.sqrt(simd_half3)", "simd_half3", "simd.sqrt as @Sendable (simd_half3) -> simd_half3", simd.sqrt as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.sqrt(simd_half32)", "simd_half32", "simd.sqrt as @Sendable (simd_half32) -> simd_half32", simd.sqrt as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.sqrt(simd_half4)", "simd_half4", "simd.sqrt as @Sendable (simd_half4) -> simd_half4", simd.sqrt as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.sqrt(simd_half8)", "simd_half8", "simd.sqrt as @Sendable (simd_half8) -> simd_half8", simd.sqrt as @Sendable (simd_half8) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half16)", "simd_half16", "simd.trunc as @Sendable (simd_half16) -> simd_half16", simd.trunc as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half2)", "simd_half2", "simd.trunc as @Sendable (simd_half2) -> simd_half2", simd.trunc as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half3)", "simd_half3", "simd.trunc as @Sendable (simd_half3) -> simd_half3", simd.trunc as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half32)", "simd_half32", "simd.trunc as @Sendable (simd_half32) -> simd_half32", simd.trunc as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half4)", "simd_half4", "simd.trunc as @Sendable (simd_half4) -> simd_half4", simd.trunc as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.trunc(simd_half8)", "simd_half8", "simd.trunc as @Sendable (simd_half8) -> simd_half8", simd.trunc as @Sendable (simd_half8) -> simd_half8)
        #endif
    }
}
#endif
