// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Swift

extension КаталогAPI {
    mutating func `подключитьОбычныеСдвиги`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Swift.Int.<<(Int,Int)", "Int", "{ $0 << $1 } as @Sendable (Int, Int) -> Int", { $0 << $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.<<=(Int,Int) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int, Int) -> Void", { $0 <<= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.>>(Int,Int)", "Int", "{ $0 >> $1 } as @Sendable (Int, Int) -> Int", { $0 >> $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.>>=(Int,Int) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int, Int) -> Void", { $0 >>= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int128.<<(Int128,Int128)", "Int128", "{ $0 << $1 } as @Sendable (Int128, Int128) -> Int128", { $0 << $1 } as @Sendable (Int128, Int128) -> Int128)
        добавитьИзменение("Swift.Int128.<<=(Int128,Int128) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int128, Int128) -> Void", { $0 <<= $1 } as @Sendable (inout Int128, Int128) -> Void)
        добавить("Swift.Int128.>>(Int128,Int128)", "Int128", "{ $0 >> $1 } as @Sendable (Int128, Int128) -> Int128", { $0 >> $1 } as @Sendable (Int128, Int128) -> Int128)
        добавитьИзменение("Swift.Int128.>>=(Int128,Int128) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int128, Int128) -> Void", { $0 >>= $1 } as @Sendable (inout Int128, Int128) -> Void)
        добавить("Swift.Int16.<<(Int16,Int16)", "Int16", "{ $0 << $1 } as @Sendable (Int16, Int16) -> Int16", { $0 << $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.<<=(Int16,Int16) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 <<= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.>>(Int16,Int16)", "Int16", "{ $0 >> $1 } as @Sendable (Int16, Int16) -> Int16", { $0 >> $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.>>=(Int16,Int16) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 >>= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int32.<<(Int32,Int32)", "Int32", "{ $0 << $1 } as @Sendable (Int32, Int32) -> Int32", { $0 << $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.<<=(Int32,Int32) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 <<= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.>>(Int32,Int32)", "Int32", "{ $0 >> $1 } as @Sendable (Int32, Int32) -> Int32", { $0 >> $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.>>=(Int32,Int32) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 >>= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int64.<<(Int64,Int64)", "Int64", "{ $0 << $1 } as @Sendable (Int64, Int64) -> Int64", { $0 << $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.<<=(Int64,Int64) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 <<= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.>>(Int64,Int64)", "Int64", "{ $0 >> $1 } as @Sendable (Int64, Int64) -> Int64", { $0 >> $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.>>=(Int64,Int64) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 >>= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int8.<<(Int8,Int8)", "Int8", "{ $0 << $1 } as @Sendable (Int8, Int8) -> Int8", { $0 << $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.<<=(Int8,Int8) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 <<= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.>>(Int8,Int8)", "Int8", "{ $0 >> $1 } as @Sendable (Int8, Int8) -> Int8", { $0 >> $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.>>=(Int8,Int8) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 >>= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.UInt.<<(UInt,UInt)", "UInt", "{ $0 << $1 } as @Sendable (UInt, UInt) -> UInt", { $0 << $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.<<=(UInt,UInt) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 <<= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.>>(UInt,UInt)", "UInt", "{ $0 >> $1 } as @Sendable (UInt, UInt) -> UInt", { $0 >> $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.>>=(UInt,UInt) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 >>= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt128.<<(UInt128,UInt128)", "UInt128", "{ $0 << $1 } as @Sendable (UInt128, UInt128) -> UInt128", { $0 << $1 } as @Sendable (UInt128, UInt128) -> UInt128)
        добавитьИзменение("Swift.UInt128.<<=(UInt128,UInt128) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt128, UInt128) -> Void", { $0 <<= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
        добавить("Swift.UInt128.>>(UInt128,UInt128)", "UInt128", "{ $0 >> $1 } as @Sendable (UInt128, UInt128) -> UInt128", { $0 >> $1 } as @Sendable (UInt128, UInt128) -> UInt128)
        добавитьИзменение("Swift.UInt128.>>=(UInt128,UInt128) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt128, UInt128) -> Void", { $0 >>= $1 } as @Sendable (inout UInt128, UInt128) -> Void)
        добавить("Swift.UInt16.<<(UInt16,UInt16)", "UInt16", "{ $0 << $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 << $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.<<=(UInt16,UInt16) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 <<= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.>>(UInt16,UInt16)", "UInt16", "{ $0 >> $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 >> $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.>>=(UInt16,UInt16) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 >>= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt32.<<(UInt32,UInt32)", "UInt32", "{ $0 << $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 << $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.<<=(UInt32,UInt32) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 <<= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.>>(UInt32,UInt32)", "UInt32", "{ $0 >> $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 >> $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.>>=(UInt32,UInt32) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 >>= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt64.<<(UInt64,UInt64)", "UInt64", "{ $0 << $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 << $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.<<=(UInt64,UInt64) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 <<= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.>>(UInt64,UInt64)", "UInt64", "{ $0 >> $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 >> $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.>>=(UInt64,UInt64) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 >>= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt8.<<(UInt8,UInt8)", "UInt8", "{ $0 << $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 << $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.<<=(UInt8,UInt8) mutating", "Void", "{ $0 <<= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 <<= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.>>(UInt8,UInt8)", "UInt8", "{ $0 >> $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 >> $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.>>=(UInt8,UInt8) mutating", "Void", "{ $0 >>= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 >>= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
    }
}
