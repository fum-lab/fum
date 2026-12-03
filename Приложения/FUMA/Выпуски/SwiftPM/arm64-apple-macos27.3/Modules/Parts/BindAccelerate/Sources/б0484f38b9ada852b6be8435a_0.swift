// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Accelerate
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0484f38b9ada852b6be8435a_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("Accelerate.vA128Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vA128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vA128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vA64Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vA64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vA64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vA64Shift2(vUInt32,vUInt8)", "vUInt32", "Accelerate.vA64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vA64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vL128Rotate(vUInt32,vUInt8)", "vUInt32", "Accelerate.vL128Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vL128Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vL64Rotate(vUInt32,vUInt8)", "vUInt32", "Accelerate.vL64Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vL64Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vL64Rotate2(vUInt32,vUInt8)", "vUInt32", "Accelerate.vL64Rotate2 as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vL64Rotate2 as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLL128Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLL128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLL128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLL64Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLL64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLL64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLL64Shift2(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLL64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLL64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLR128Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLR128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLR128Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLR64Shift(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLR64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLR64Shift as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vLR64Shift2(vUInt32,vUInt8)", "vUInt32", "Accelerate.vLR64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vLR64Shift2 as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vR128Rotate(vUInt32,vUInt8)", "vUInt32", "Accelerate.vR128Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vR128Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vR64Rotate(vUInt32,vUInt8)", "vUInt32", "Accelerate.vR64Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vR64Rotate as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vR64Rotate2(vUInt32,vUInt8)", "vUInt32", "Accelerate.vR64Rotate2 as @Sendable (vUInt32, vUInt8) -> vUInt32", Accelerate.vR64Rotate2 as @Sendable (vUInt32, vUInt8) -> vUInt32)
        добавить("Accelerate.vS1024.init()", "vS1024", "{ vS1024() } as @Sendable () -> vS1024", { vS1024() } as @Sendable () -> vS1024)
        добавить("Accelerate.vS128.init()", "vS128", "{ vS128() } as @Sendable () -> vS128", { vS128() } as @Sendable () -> vS128)
        добавить("Accelerate.vS128.init(v:vUInt32)", "vS128", "{ vS128(v: $0) } as @Sendable (vUInt32) -> vS128", { vS128(v: $0) } as @Sendable (vUInt32) -> vS128)
        добавить("Accelerate.vS128.v(vS128)", "vUInt32", "{ $0.v } as @Sendable (vS128) -> vUInt32", { $0.v } as @Sendable (vS128) -> vUInt32)
        добавитьИзменение("Accelerate.vS128.v(vS128,vUInt32) set", "Void", "{ $0.v = $1 } as @Sendable (inout vS128, vUInt32) -> Void", { $0.v = $1 } as @Sendable (inout vS128, vUInt32) -> Void)
        добавить("Accelerate.vS128Add(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS128Add as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS128Add as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS128AddS(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS128AddS as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS128AddS as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS128HalfMultiply(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS128HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS128HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS128Neg(vSInt32)", "vSInt32", "Accelerate.vS128Neg as @Sendable (vSInt32) -> vSInt32", Accelerate.vS128Neg as @Sendable (vSInt32) -> vSInt32)
        добавить("Accelerate.vS128Sub(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS128Sub as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS128Sub as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS128SubS(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS128SubS as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS128SubS as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS256.init()", "vS256", "{ vS256() } as @Sendable () -> vS256", { vS256() } as @Sendable () -> vS256)
        добавить("Accelerate.vS32FullMulEven(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS32FullMulEven as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS32FullMulEven as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS32FullMulOdd(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS32FullMulOdd as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS32FullMulOdd as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS32HalfMultiply(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS32HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS32HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS512.init()", "vS512", "{ vS512() } as @Sendable () -> vS512", { vS512() } as @Sendable () -> vS512)
        добавить("Accelerate.vS64AddS(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS64AddS as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS64AddS as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS64FullMulEven(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS64FullMulEven as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS64FullMulEven as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS64FullMulOdd(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS64FullMulOdd as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS64FullMulOdd as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS64HalfMultiply(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS64HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS64HalfMultiply as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS64Neg(vSInt32)", "vSInt32", "Accelerate.vS64Neg as @Sendable (vSInt32) -> vSInt32", Accelerate.vS64Neg as @Sendable (vSInt32) -> vSInt32)
        добавить("Accelerate.vS64SubS(vSInt32,vSInt32)", "vSInt32", "Accelerate.vS64SubS as @Sendable (vSInt32, vSInt32) -> vSInt32", Accelerate.vS64SubS as @Sendable (vSInt32, vSInt32) -> vSInt32)
        добавить("Accelerate.vS8HalfMultiply(vSInt8,vSInt8)", "vSInt8", "Accelerate.vS8HalfMultiply as @Sendable (vSInt8, vSInt8) -> vSInt8", Accelerate.vS8HalfMultiply as @Sendable (vSInt8, vSInt8) -> vSInt8)
        добавить("Accelerate.vU1024.init()", "vU1024", "{ vU1024() } as @Sendable () -> vU1024", { vU1024() } as @Sendable () -> vU1024)
        добавить("Accelerate.vU128.init()", "vU128", "{ vU128() } as @Sendable () -> vU128", { vU128() } as @Sendable () -> vU128)
        добавить("Accelerate.vU128.init(v:vUInt32)", "vU128", "{ vU128(v: $0) } as @Sendable (vUInt32) -> vU128", { vU128(v: $0) } as @Sendable (vUInt32) -> vU128)
        добавить("Accelerate.vU128.v(vU128)", "vUInt32", "{ $0.v } as @Sendable (vU128) -> vUInt32", { $0.v } as @Sendable (vU128) -> vUInt32)
        добавитьИзменение("Accelerate.vU128.v(vU128,vUInt32) set", "Void", "{ $0.v = $1 } as @Sendable (inout vU128, vUInt32) -> Void", { $0.v = $1 } as @Sendable (inout vU128, vUInt32) -> Void)
        добавить("Accelerate.vU128Add(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU128Add as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU128Add as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU128AddS(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU128AddS as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU128AddS as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU128HalfMultiply(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU128HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU128HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU128Neg(vUInt32)", "vUInt32", "Accelerate.vU128Neg as @Sendable (vUInt32) -> vUInt32", Accelerate.vU128Neg as @Sendable (vUInt32) -> vUInt32)
        добавить("Accelerate.vU128Sub(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU128Sub as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU128Sub as @Sendable (vUInt32, vUInt32) -> vUInt32)
    }

    private mutating func часть48() {
        добавить("Accelerate.vU128SubS(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU128SubS as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU128SubS as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU256.init()", "vU256", "{ vU256() } as @Sendable () -> vU256", { vU256() } as @Sendable () -> vU256)
        добавить("Accelerate.vU32FullMulEven(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU32FullMulEven as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU32FullMulEven as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU32FullMulOdd(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU32FullMulOdd as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU32FullMulOdd as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU32HalfMultiply(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU32HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU32HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU512.init()", "vU512", "{ vU512() } as @Sendable () -> vU512", { vU512() } as @Sendable () -> vU512)
        добавить("Accelerate.vU64AddS(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU64AddS as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU64AddS as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU64FullMulEven(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU64FullMulEven as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU64FullMulEven as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU64FullMulOdd(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU64FullMulOdd as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU64FullMulOdd as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU64HalfMultiply(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU64HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU64HalfMultiply as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU64Neg(vUInt32)", "vUInt32", "Accelerate.vU64Neg as @Sendable (vUInt32) -> vUInt32", Accelerate.vU64Neg as @Sendable (vUInt32) -> vUInt32)
        добавить("Accelerate.vU64SubS(vUInt32,vUInt32)", "vUInt32", "Accelerate.vU64SubS as @Sendable (vUInt32, vUInt32) -> vUInt32", Accelerate.vU64SubS as @Sendable (vUInt32, vUInt32) -> vUInt32)
        добавить("Accelerate.vU8HalfMultiply(vUInt8,vUInt8)", "vUInt8", "Accelerate.vU8HalfMultiply as @Sendable (vUInt8, vUInt8) -> vUInt8", Accelerate.vU8HalfMultiply as @Sendable (vUInt8, vUInt8) -> vUInt8)
    }
}
#endif
