// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Swift

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdf2c91c138d9cdb74aa30983_3() {
        часть0()
        часть48()
        часть96()
        часть144()
        часть192()
        часть240()
        часть288()
        часть336()
        часть384()
        часть432()
    }

    private mutating func часть0() {
        добавить("Swift.Float.isLess(Float,Float)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Float, Float) -> Bool", { $0.isLess(than: $1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isLessThanOrEqualTo(Float,Float)", "Bool", "{ $0.isLessThanOrEqualTo($1) } as @Sendable (Float, Float) -> Bool", { $0.isLessThanOrEqualTo($1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isNaN(Float)", "Bool", "{ $0.isNaN } as @Sendable (Float) -> Bool", { $0.isNaN } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isNormal(Float)", "Bool", "{ $0.isNormal } as @Sendable (Float) -> Bool", { $0.isNormal } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isSignalingNaN(Float)", "Bool", "{ $0.isSignalingNaN } as @Sendable (Float) -> Bool", { $0.isSignalingNaN } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isSubnormal(Float)", "Bool", "{ $0.isSubnormal } as @Sendable (Float) -> Bool", { $0.isSubnormal } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isTotallyOrdered(Float,Float)", "Bool", "{ $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float, Float) -> Bool", { $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isZero(Float)", "Bool", "{ $0.isZero } as @Sendable (Float) -> Bool", { $0.isZero } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.leastNonzeroMagnitude()", "Float", "{ Float.leastNonzeroMagnitude } as @Sendable () -> Float", { Float.leastNonzeroMagnitude } as @Sendable () -> Float)
        добавить("Swift.Float.leastNormalMagnitude()", "Float", "{ Float.leastNormalMagnitude } as @Sendable () -> Float", { Float.leastNormalMagnitude } as @Sendable () -> Float)
        добавить("Swift.Float.magnitude(Float)", "Float", "{ $0.magnitude } as @Sendable (Float) -> Float", { $0.magnitude } as @Sendable (Float) -> Float)
        добавить("Swift.Float.maximum(Float,Float)", "Float", "{ Float.maximum($0, $1) } as @Sendable (Float, Float) -> Float", { Float.maximum($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.maximumMagnitude(Float,Float)", "Float", "{ Float.maximumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float", { Float.maximumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.minimum(Float,Float)", "Float", "{ Float.minimum($0, $1) } as @Sendable (Float, Float) -> Float", { Float.minimum($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.minimumMagnitude(Float,Float)", "Float", "{ Float.minimumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float", { Float.minimumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.nan()", "Float", "{ Float.nan } as @Sendable () -> Float", { Float.nan } as @Sendable () -> Float)
        добавитьИзменение("Swift.Float.negate(Float) mutating", "Void", "{ $0.negate() } as @Sendable (inout Float) -> Void", { $0.negate() } as @Sendable (inout Float) -> Void)
        добавить("Swift.Float.nextDown(Float)", "Float", "{ $0.nextDown } as @Sendable (Float) -> Float", { $0.nextDown } as @Sendable (Float) -> Float)
        добавить("Swift.Float.nextUp(Float)", "Float", "{ $0.nextUp } as @Sendable (Float) -> Float", { $0.nextUp } as @Sendable (Float) -> Float)
        добавить("Swift.Float.pi()", "Float", "{ Float.pi } as @Sendable () -> Float", { Float.pi } as @Sendable () -> Float)
        добавить("Swift.Float.radix()", "Int", "{ Float.radix } as @Sendable () -> Int", { Float.radix } as @Sendable () -> Int)
        добавить("Swift.Float.remainder(Float,Float)", "Float", "{ $0.remainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float", { $0.remainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float)
        добавитьИзменение("Swift.Float.round(Float) mutating", "Void", "{ $0.round() } as @Sendable (inout Float) -> Void", { $0.round() } as @Sendable (inout Float) -> Void)
        добавитьИзменение("Swift.Float.round(Float,FloatingPointRoundingRule) mutating", "Void", "{ $0.round($1) } as @Sendable (inout Float, FloatingPointRoundingRule) -> Void", { $0.round($1) } as @Sendable (inout Float, FloatingPointRoundingRule) -> Void)
        добавить("Swift.Float.rounded(Float)", "Float", "{ $0.rounded() } as @Sendable (Float) -> Float", { $0.rounded() } as @Sendable (Float) -> Float)
        добавить("Swift.Float.rounded(Float,FloatingPointRoundingRule)", "Float", "{ $0.rounded($1) } as @Sendable (Float, FloatingPointRoundingRule) -> Float", { $0.rounded($1) } as @Sendable (Float, FloatingPointRoundingRule) -> Float)
        добавить("Swift.Float.sign(Float)", "FloatingPointSign", "{ $0.sign } as @Sendable (Float) -> FloatingPointSign", { $0.sign } as @Sendable (Float) -> FloatingPointSign)
        добавить("Swift.Float.signalingNaN()", "Float", "{ Float.signalingNaN } as @Sendable () -> Float", { Float.signalingNaN } as @Sendable () -> Float)
        добавить("Swift.Float.significand(Float)", "Float", "{ $0.significand } as @Sendable (Float) -> Float", { $0.significand } as @Sendable (Float) -> Float)
        добавить("Swift.Float.significandBitCount()", "Int", "{ Float.significandBitCount } as @Sendable () -> Int", { Float.significandBitCount } as @Sendable () -> Int)
        добавить("Swift.Float.significandBitPattern(Float)", "UInt32", "{ $0.significandBitPattern } as @Sendable (Float) -> UInt32", { $0.significandBitPattern } as @Sendable (Float) -> UInt32)
        добавить("Swift.Float.significandWidth(Float)", "Int", "{ $0.significandWidth } as @Sendable (Float) -> Int", { $0.significandWidth } as @Sendable (Float) -> Int)
        добавить("Swift.Float.squareRoot(Float)", "Float", "{ $0.squareRoot() } as @Sendable (Float) -> Float", { $0.squareRoot() } as @Sendable (Float) -> Float)
        добавить("Swift.Float.truncatingRemainder(Float,Float)", "Float", "{ $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float", { $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.ulp(Float)", "Float", "{ $0.ulp } as @Sendable (Float) -> Float", { $0.ulp } as @Sendable (Float) -> Float)
        добавить("Swift.Float.ulpOfOne()", "Float", "{ Float.ulpOfOne } as @Sendable () -> Float", { Float.ulpOfOne } as @Sendable () -> Float)
        добавить("Swift.Float.zero()", "Float", "{ Float.zero } as @Sendable () -> Float", { Float.zero } as @Sendable () -> Float)
        #if arch(arm64)
        добавить("Swift.Float16.!=(Float16,Float16)", "Bool", "{ $0 != $1 } as @Sendable (Float16, Float16) -> Bool", { $0 != $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.*(Float16,Float16)", "Float16", "{ $0 * $1 } as @Sendable (Float16, Float16) -> Float16", { $0 * $1 } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.*=(Float16,Float16) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Float16, Float16) -> Void", { $0 *= $1 } as @Sendable (inout Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.+(Float16)", "Float16", "{ +$0 } as @Sendable (Float16) -> Float16", { +$0 } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.+(Float16,Float16)", "Float16", "{ $0 + $1 } as @Sendable (Float16, Float16) -> Float16", { $0 + $1 } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.+=(Float16,Float16) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Float16, Float16) -> Void", { $0 += $1 } as @Sendable (inout Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.-(Float16)", "Float16", "{ -$0 } as @Sendable (Float16) -> Float16", { -$0 } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.-(Float16,Float16)", "Float16", "{ $0 - $1 } as @Sendable (Float16, Float16) -> Float16", { $0 - $1 } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.-=(Float16,Float16) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Float16, Float16) -> Void", { $0 -= $1 } as @Sendable (inout Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16./(Float16,Float16)", "Float16", "{ $0 / $1 } as @Sendable (Float16, Float16) -> Float16", { $0 / $1 } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16./=(Float16,Float16) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Float16, Float16) -> Void", { $0 /= $1 } as @Sendable (inout Float16, Float16) -> Void)
        #endif
    }

    private mutating func часть48() {
        #if arch(arm64)
        добавить("Swift.Float16.<(Float16,Float16)", "Bool", "{ $0 < $1 } as @Sendable (Float16, Float16) -> Bool", { $0 < $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.<=(Float16,Float16)", "Bool", "{ $0 <= $1 } as @Sendable (Float16, Float16) -> Bool", { $0 <= $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.==(Float16,Float16)", "Bool", "{ $0 == $1 } as @Sendable (Float16, Float16) -> Bool", { $0 == $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.>(Float16,Float16)", "Bool", "{ $0 > $1 } as @Sendable (Float16, Float16) -> Bool", { $0 > $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.>=(Float16,Float16)", "Bool", "{ $0 >= $1 } as @Sendable (Float16, Float16) -> Bool", { $0 >= $1 } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD16Storage.init()", "Float16.SIMD16Storage", "{ Float16.SIMD16Storage() } as @Sendable () -> Float16.SIMD16Storage", { Float16.SIMD16Storage() } as @Sendable () -> Float16.SIMD16Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD16Storage.scalarCount(Float16.SIMD16Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD16Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD16Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD16Storage.subscript(Float16.SIMD16Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD16Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD16Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD2Storage.init()", "Float16.SIMD2Storage", "{ Float16.SIMD2Storage() } as @Sendable () -> Float16.SIMD2Storage", { Float16.SIMD2Storage() } as @Sendable () -> Float16.SIMD2Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD2Storage.scalarCount(Float16.SIMD2Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD2Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD2Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD2Storage.subscript(Float16.SIMD2Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD2Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD2Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD32Storage.init()", "Float16.SIMD32Storage", "{ Float16.SIMD32Storage() } as @Sendable () -> Float16.SIMD32Storage", { Float16.SIMD32Storage() } as @Sendable () -> Float16.SIMD32Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD32Storage.scalarCount(Float16.SIMD32Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD32Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD32Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD32Storage.subscript(Float16.SIMD32Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD32Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD32Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD4Storage.init()", "Float16.SIMD4Storage", "{ Float16.SIMD4Storage() } as @Sendable () -> Float16.SIMD4Storage", { Float16.SIMD4Storage() } as @Sendable () -> Float16.SIMD4Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD4Storage.scalarCount(Float16.SIMD4Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD4Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD4Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD4Storage.subscript(Float16.SIMD4Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD4Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD4Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD64Storage.init()", "Float16.SIMD64Storage", "{ Float16.SIMD64Storage() } as @Sendable () -> Float16.SIMD64Storage", { Float16.SIMD64Storage() } as @Sendable () -> Float16.SIMD64Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD64Storage.scalarCount(Float16.SIMD64Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD64Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD64Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD64Storage.subscript(Float16.SIMD64Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD64Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD64Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD8Storage.init()", "Float16.SIMD8Storage", "{ Float16.SIMD8Storage() } as @Sendable () -> Float16.SIMD8Storage", { Float16.SIMD8Storage() } as @Sendable () -> Float16.SIMD8Storage)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD8Storage.scalarCount(Float16.SIMD8Storage)", "Int", "{ $0.scalarCount } as @Sendable (Float16.SIMD8Storage) -> Int", { $0.scalarCount } as @Sendable (Float16.SIMD8Storage) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.SIMD8Storage.subscript(Float16.SIMD8Storage,Int)", "Float16", "{ $0[$1] } as @Sendable (Float16.SIMD8Storage, Int) -> Float16", { $0[$1] } as @Sendable (Float16.SIMD8Storage, Int) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.addProduct(Float16,Float16,Float16) mutating", "Void", "{ $0.addProduct($1, $2) } as @Sendable (inout Float16, Float16, Float16) -> Void", { $0.addProduct($1, $2) } as @Sendable (inout Float16, Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.addingProduct(Float16,Float16,Float16)", "Float16", "{ $0.addingProduct($1, $2) } as @Sendable (Float16, Float16, Float16) -> Float16", { $0.addingProduct($1, $2) } as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.advanced(Float16,Float16)", "Float16", "{ $0.advanced(by: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.advanced(by: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.binade(Float16)", "Float16", "{ $0.binade } as @Sendable (Float16) -> Float16", { $0.binade } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.bitPattern(Float16)", "UInt16", "{ $0.bitPattern } as @Sendable (Float16) -> UInt16", { $0.bitPattern } as @Sendable (Float16) -> UInt16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.debugDescription(Float16)", "String", "{ $0.debugDescription } as @Sendable (Float16) -> String", { $0.debugDescription } as @Sendable (Float16) -> String)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.description(Float16)", "String", "{ $0.description } as @Sendable (Float16) -> String", { $0.description } as @Sendable (Float16) -> String)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.distance(Float16,Float16)", "Float16", "{ $0.distance(to: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.distance(to: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.exponent(Float16)", "Int", "{ $0.exponent } as @Sendable (Float16) -> Int", { $0.exponent } as @Sendable (Float16) -> Int)
        #endif
        добавить("Swift.Float16.exponentBitCount()", "Int", "{ Float16.exponentBitCount } as @Sendable () -> Int", { Float16.exponentBitCount } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.exponentBitPattern(Float16)", "UInt", "{ $0.exponentBitPattern } as @Sendable (Float16) -> UInt", { $0.exponentBitPattern } as @Sendable (Float16) -> UInt)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.floatingPointClass(Float16)", "FloatingPointClassification", "{ $0.floatingPointClass } as @Sendable (Float16) -> FloatingPointClassification", { $0.floatingPointClass } as @Sendable (Float16) -> FloatingPointClassification)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.formRemainder(Float16,Float16) mutating", "Void", "{ $0.formRemainder(dividingBy: $1) } as @Sendable (inout Float16, Float16) -> Void", { $0.formRemainder(dividingBy: $1) } as @Sendable (inout Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.formSquareRoot(Float16) mutating", "Void", "{ $0.formSquareRoot() } as @Sendable (inout Float16) -> Void", { $0.formSquareRoot() } as @Sendable (inout Float16) -> Void)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.formTruncatingRemainder(Float16,Float16) mutating", "Void", "{ $0.formTruncatingRemainder(dividingBy: $1) } as @Sendable (inout Float16, Float16) -> Void", { $0.formTruncatingRemainder(dividingBy: $1) } as @Sendable (inout Float16, Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.greatestFiniteMagnitude()", "Float16", "{ Float16.greatestFiniteMagnitude } as @Sendable () -> Float16", { Float16.greatestFiniteMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.hashValue(Float16)", "Int", "{ $0.hashValue } as @Sendable (Float16) -> Int", { $0.hashValue } as @Sendable (Float16) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.infinity()", "Float16", "{ Float16.infinity } as @Sendable () -> Float16", { Float16.infinity } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init()", "Float16", "{ Float16() } as @Sendable () -> Float16", { Float16() } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Double)", "Float16", "{ Float16($0) } as @Sendable (Double) -> Float16", { Float16($0) } as @Sendable (Double) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Float)", "Float16", "{ Float16($0) } as @Sendable (Float) -> Float16", { Float16($0) } as @Sendable (Float) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Float16)", "Float16", "{ Float16($0) } as @Sendable (Float16) -> Float16", { Float16($0) } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Int)", "Float16", "{ Float16($0) } as @Sendable (Int) -> Float16", { Float16($0) } as @Sendable (Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Substring)", "Float16?", "{ Float16($0) } as @Sendable (Substring) -> Float16?", { Float16($0) } as @Sendable (Substring) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(bitPattern:UInt16)", "Float16", "{ Float16(bitPattern: $0) } as @Sendable (UInt16) -> Float16", { Float16(bitPattern: $0) } as @Sendable (UInt16) -> Float16)
        #endif
    }

    private mutating func часть96() {
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Double)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Double) -> Float16?", { Float16(exactly: $0) } as @Sendable (Double) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Float)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Float) -> Float16?", { Float16(exactly: $0) } as @Sendable (Float) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Float16)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Float16) -> Float16?", { Float16(exactly: $0) } as @Sendable (Float16) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(floatLiteral:Float16)", "Float16", "{ Float16(floatLiteral: $0) } as @Sendable (Float16) -> Float16", { Float16(floatLiteral: $0) } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(integerLiteral:Float16)", "Float16", "{ Float16(integerLiteral: $0) } as @Sendable (Float16) -> Float16", { Float16(integerLiteral: $0) } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(integerLiteral:Int64)", "Float16", "{ Float16(integerLiteral: $0) } as @Sendable (Int64) -> Float16", { Float16(integerLiteral: $0) } as @Sendable (Int64) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(nan:Float16.RawSignificand,signaling:Bool)", "Float16", "{ Float16(nan: $0, signaling: $1) } as @Sendable (Float16.RawSignificand, Bool) -> Float16", { Float16(nan: $0, signaling: $1) } as @Sendable (Float16.RawSignificand, Bool) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(sign:FloatingPointSign,exponent:Int,significand:Float16)", "Float16", "{ Float16(sign: $0, exponent: $1, significand: $2) } as @Sendable (FloatingPointSign, Int, Float16) -> Float16", { Float16(sign: $0, exponent: $1, significand: $2) } as @Sendable (FloatingPointSign, Int, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(sign:FloatingPointSign,exponentBitPattern:UInt,significandBitPattern:UInt16)", "Float16", "{ Float16(sign: $0, exponentBitPattern: $1, significandBitPattern: $2) } as @Sendable (FloatingPointSign, UInt, UInt16) -> Float16", { Float16(sign: $0, exponentBitPattern: $1, significandBitPattern: $2) } as @Sendable (FloatingPointSign, UInt, UInt16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(signOf:Float16,magnitudeOf:Float16)", "Float16", "{ Float16(signOf: $0, magnitudeOf: $1) } as @Sendable (Float16, Float16) -> Float16", { Float16(signOf: $0, magnitudeOf: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isCanonical(Float16)", "Bool", "{ $0.isCanonical } as @Sendable (Float16) -> Bool", { $0.isCanonical } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isEqual(Float16,Float16)", "Bool", "{ $0.isEqual(to: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isEqual(to: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isFinite(Float16)", "Bool", "{ $0.isFinite } as @Sendable (Float16) -> Bool", { $0.isFinite } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isInfinite(Float16)", "Bool", "{ $0.isInfinite } as @Sendable (Float16) -> Bool", { $0.isInfinite } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isLess(Float16,Float16)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isLess(than: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isLessThanOrEqualTo(Float16,Float16)", "Bool", "{ $0.isLessThanOrEqualTo($1) } as @Sendable (Float16, Float16) -> Bool", { $0.isLessThanOrEqualTo($1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isNaN(Float16)", "Bool", "{ $0.isNaN } as @Sendable (Float16) -> Bool", { $0.isNaN } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isNormal(Float16)", "Bool", "{ $0.isNormal } as @Sendable (Float16) -> Bool", { $0.isNormal } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isSignalingNaN(Float16)", "Bool", "{ $0.isSignalingNaN } as @Sendable (Float16) -> Bool", { $0.isSignalingNaN } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isSubnormal(Float16)", "Bool", "{ $0.isSubnormal } as @Sendable (Float16) -> Bool", { $0.isSubnormal } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isTotallyOrdered(Float16,Float16)", "Bool", "{ $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isZero(Float16)", "Bool", "{ $0.isZero } as @Sendable (Float16) -> Bool", { $0.isZero } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.leastNonzeroMagnitude()", "Float16", "{ Float16.leastNonzeroMagnitude } as @Sendable () -> Float16", { Float16.leastNonzeroMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.leastNormalMagnitude()", "Float16", "{ Float16.leastNormalMagnitude } as @Sendable () -> Float16", { Float16.leastNormalMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.magnitude(Float16)", "Float16", "{ $0.magnitude } as @Sendable (Float16) -> Float16", { $0.magnitude } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.maximum(Float16,Float16)", "Float16", "{ Float16.maximum($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.maximum($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.maximumMagnitude(Float16,Float16)", "Float16", "{ Float16.maximumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.maximumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.minimum(Float16,Float16)", "Float16", "{ Float16.minimum($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.minimum($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.minimumMagnitude(Float16,Float16)", "Float16", "{ Float16.minimumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.minimumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.nan()", "Float16", "{ Float16.nan } as @Sendable () -> Float16", { Float16.nan } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.negate(Float16) mutating", "Void", "{ $0.negate() } as @Sendable (inout Float16) -> Void", { $0.negate() } as @Sendable (inout Float16) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.nextDown(Float16)", "Float16", "{ $0.nextDown } as @Sendable (Float16) -> Float16", { $0.nextDown } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.nextUp(Float16)", "Float16", "{ $0.nextUp } as @Sendable (Float16) -> Float16", { $0.nextUp } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.pi()", "Float16", "{ Float16.pi } as @Sendable () -> Float16", { Float16.pi } as @Sendable () -> Float16)
        #endif
        добавить("Swift.Float16.radix()", "Int", "{ Float16.radix } as @Sendable () -> Int", { Float16.radix } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.remainder(Float16,Float16)", "Float16", "{ $0.remainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.remainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.round(Float16) mutating", "Void", "{ $0.round() } as @Sendable (inout Float16) -> Void", { $0.round() } as @Sendable (inout Float16) -> Void)
        #endif
        #if arch(arm64)
        добавитьИзменение("Swift.Float16.round(Float16,FloatingPointRoundingRule) mutating", "Void", "{ $0.round($1) } as @Sendable (inout Float16, FloatingPointRoundingRule) -> Void", { $0.round($1) } as @Sendable (inout Float16, FloatingPointRoundingRule) -> Void)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.rounded(Float16)", "Float16", "{ $0.rounded() } as @Sendable (Float16) -> Float16", { $0.rounded() } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.rounded(Float16,FloatingPointRoundingRule)", "Float16", "{ $0.rounded($1) } as @Sendable (Float16, FloatingPointRoundingRule) -> Float16", { $0.rounded($1) } as @Sendable (Float16, FloatingPointRoundingRule) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.sign(Float16)", "FloatingPointSign", "{ $0.sign } as @Sendable (Float16) -> FloatingPointSign", { $0.sign } as @Sendable (Float16) -> FloatingPointSign)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.signalingNaN()", "Float16", "{ Float16.signalingNaN } as @Sendable () -> Float16", { Float16.signalingNaN } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.significand(Float16)", "Float16", "{ $0.significand } as @Sendable (Float16) -> Float16", { $0.significand } as @Sendable (Float16) -> Float16)
        #endif
        добавить("Swift.Float16.significandBitCount()", "Int", "{ Float16.significandBitCount } as @Sendable () -> Int", { Float16.significandBitCount } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.significandBitPattern(Float16)", "UInt16", "{ $0.significandBitPattern } as @Sendable (Float16) -> UInt16", { $0.significandBitPattern } as @Sendable (Float16) -> UInt16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.significandWidth(Float16)", "Int", "{ $0.significandWidth } as @Sendable (Float16) -> Int", { $0.significandWidth } as @Sendable (Float16) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.squareRoot(Float16)", "Float16", "{ $0.squareRoot() } as @Sendable (Float16) -> Float16", { $0.squareRoot() } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.truncatingRemainder(Float16,Float16)", "Float16", "{ $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
    }

    private mutating func часть144() {
        #if arch(arm64)
        добавить("Swift.Float16.ulp(Float16)", "Float16", "{ $0.ulp } as @Sendable (Float16) -> Float16", { $0.ulp } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.ulpOfOne()", "Float16", "{ Float16.ulpOfOne } as @Sendable () -> Float16", { Float16.ulpOfOne } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.zero()", "Float16", "{ Float16.zero } as @Sendable () -> Float16", { Float16.zero } as @Sendable () -> Float16)
        #endif
        добавить("Swift.FloatingPointClassification.!=(FloatingPointClassification,FloatingPointClassification)", "Bool", "{ $0 != $1 } as @Sendable (FloatingPointClassification, FloatingPointClassification) -> Bool", { $0 != $1 } as @Sendable (FloatingPointClassification, FloatingPointClassification) -> Bool)
        добавить("Swift.FloatingPointClassification.==(FloatingPointClassification,FloatingPointClassification)", "Bool", "{ $0 == $1 } as @Sendable (FloatingPointClassification, FloatingPointClassification) -> Bool", { $0 == $1 } as @Sendable (FloatingPointClassification, FloatingPointClassification) -> Bool)
        добавить("Swift.FloatingPointClassification.hashValue(FloatingPointClassification)", "Int", "{ $0.hashValue } as @Sendable (FloatingPointClassification) -> Int", { $0.hashValue } as @Sendable (FloatingPointClassification) -> Int)
        добавить("Swift.FloatingPointClassification.negativeInfinity()", "FloatingPointClassification", "{ FloatingPointClassification.negativeInfinity } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.negativeInfinity } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.negativeNormal()", "FloatingPointClassification", "{ FloatingPointClassification.negativeNormal } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.negativeNormal } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.negativeSubnormal()", "FloatingPointClassification", "{ FloatingPointClassification.negativeSubnormal } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.negativeSubnormal } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.negativeZero()", "FloatingPointClassification", "{ FloatingPointClassification.negativeZero } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.negativeZero } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.positiveInfinity()", "FloatingPointClassification", "{ FloatingPointClassification.positiveInfinity } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.positiveInfinity } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.positiveNormal()", "FloatingPointClassification", "{ FloatingPointClassification.positiveNormal } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.positiveNormal } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.positiveSubnormal()", "FloatingPointClassification", "{ FloatingPointClassification.positiveSubnormal } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.positiveSubnormal } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.positiveZero()", "FloatingPointClassification", "{ FloatingPointClassification.positiveZero } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.positiveZero } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.quietNaN()", "FloatingPointClassification", "{ FloatingPointClassification.quietNaN } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.quietNaN } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointClassification.signalingNaN()", "FloatingPointClassification", "{ FloatingPointClassification.signalingNaN } as @Sendable () -> FloatingPointClassification", { FloatingPointClassification.signalingNaN } as @Sendable () -> FloatingPointClassification)
        добавить("Swift.FloatingPointRoundingRule.!=(FloatingPointRoundingRule,FloatingPointRoundingRule)", "Bool", "{ $0 != $1 } as @Sendable (FloatingPointRoundingRule, FloatingPointRoundingRule) -> Bool", { $0 != $1 } as @Sendable (FloatingPointRoundingRule, FloatingPointRoundingRule) -> Bool)
        добавить("Swift.FloatingPointRoundingRule.==(FloatingPointRoundingRule,FloatingPointRoundingRule)", "Bool", "{ $0 == $1 } as @Sendable (FloatingPointRoundingRule, FloatingPointRoundingRule) -> Bool", { $0 == $1 } as @Sendable (FloatingPointRoundingRule, FloatingPointRoundingRule) -> Bool)
        добавить("Swift.FloatingPointRoundingRule.awayFromZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.awayFromZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.awayFromZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.down()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.down } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.down } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.hashValue(FloatingPointRoundingRule)", "Int", "{ $0.hashValue } as @Sendable (FloatingPointRoundingRule) -> Int", { $0.hashValue } as @Sendable (FloatingPointRoundingRule) -> Int)
        добавить("Swift.FloatingPointRoundingRule.toNearestOrAwayFromZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.toNearestOrAwayFromZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.toNearestOrAwayFromZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.toNearestOrEven()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.toNearestOrEven } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.toNearestOrEven } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.towardZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.towardZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.towardZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.up()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.up } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.up } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointSign.!=(FloatingPointSign,FloatingPointSign)", "Bool", "{ $0 != $1 } as @Sendable (FloatingPointSign, FloatingPointSign) -> Bool", { $0 != $1 } as @Sendable (FloatingPointSign, FloatingPointSign) -> Bool)
        добавить("Swift.FloatingPointSign.==(FloatingPointSign,FloatingPointSign)", "Bool", "{ $0 == $1 } as @Sendable (FloatingPointSign, FloatingPointSign) -> Bool", { $0 == $1 } as @Sendable (FloatingPointSign, FloatingPointSign) -> Bool)
        добавить("Swift.FloatingPointSign.hashValue(FloatingPointSign)", "Int", "{ $0.hashValue } as @Sendable (FloatingPointSign) -> Int", { $0.hashValue } as @Sendable (FloatingPointSign) -> Int)
        добавить("Swift.FloatingPointSign.init(rawValue:Int)", "FloatingPointSign?", "{ FloatingPointSign(rawValue: $0) } as @Sendable (Int) -> FloatingPointSign?", { FloatingPointSign(rawValue: $0) } as @Sendable (Int) -> FloatingPointSign?)
        добавить("Swift.FloatingPointSign.minus()", "FloatingPointSign", "{ FloatingPointSign.minus } as @Sendable () -> FloatingPointSign", { FloatingPointSign.minus } as @Sendable () -> FloatingPointSign)
        добавить("Swift.FloatingPointSign.plus()", "FloatingPointSign", "{ FloatingPointSign.plus } as @Sendable () -> FloatingPointSign", { FloatingPointSign.plus } as @Sendable () -> FloatingPointSign)
        добавить("Swift.FloatingPointSign.rawValue(FloatingPointSign)", "Int", "{ $0.rawValue } as @Sendable (FloatingPointSign) -> Int", { $0.rawValue } as @Sendable (FloatingPointSign) -> Int)
        добавитьИзменение("Swift.Hasher.combine(Hasher,UnsafeRawBufferPointer) mutating", "Void", "{ $0.combine(bytes: $1) } as @MainActor @Sendable (inout Hasher, UnsafeRawBufferPointer) -> Void", { $0.combine(bytes: $1) } as @MainActor @Sendable (inout Hasher, UnsafeRawBufferPointer) -> Void, главныйАктор: true)
        добавить("Swift.Hasher.finalize(Hasher)", "Int", "{ $0.finalize() } as @Sendable (Hasher) -> Int", { $0.finalize() } as @Sendable (Hasher) -> Int)
        добавить("Swift.Hasher.init()", "Hasher", "{ Hasher() } as @Sendable () -> Hasher", { Hasher() } as @Sendable () -> Hasher)
        добавить("Swift.IndexingIterator<Array<Bool>>.contains(IndexingIterator<Array<Bool>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Array<Bool>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Array<Bool>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<Array<Bool>>.dropLast(IndexingIterator<Array<Bool>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Bool>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Array<Bool>>.makeIterator(IndexingIterator<Array<Bool>>)", "IndexingIterator<Array<Bool>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Array<Bool>>) -> IndexingIterator<Array<Bool>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Array<Bool>>) -> IndexingIterator<Array<Bool>>)
        добавитьИзменение("Swift.IndexingIterator<Array<Bool>>.next(IndexingIterator<Array<Bool>>) mutating", "Bool?", "{ $0.next() } as @Sendable (inout IndexingIterator<Array<Bool>>) -> Bool?", { $0.next() } as @Sendable (inout IndexingIterator<Array<Bool>>) -> Bool?)
        добавить("Swift.IndexingIterator<Array<Bool>>.reversed(IndexingIterator<Array<Bool>>)", "[Bool]", "{ $0.reversed() } as @Sendable (IndexingIterator<Array<Bool>>) -> [Bool]", { $0.reversed() } as @Sendable (IndexingIterator<Array<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<Array<Bool>>.shuffled(IndexingIterator<Array<Bool>>)", "[Bool]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Array<Bool>>) -> [Bool]", { $0.shuffled() } as @Sendable (IndexingIterator<Array<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<Array<Bool>>.split(IndexingIterator<Array<Bool>>,Bool,Int,Bool)", "[ArraySlice<Bool>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>])
        добавить("Swift.IndexingIterator<Array<Bool>>.suffix(IndexingIterator<Array<Bool>>,Int)", "[Bool]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Array<Bool>>, Int) -> [Bool]", { $0.suffix($1) } as @Sendable (IndexingIterator<Array<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Array<Bool>>.underestimatedCount(IndexingIterator<Array<Bool>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Bool>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Bool>>) -> Int)
        добавить("Swift.IndexingIterator<Array<Double>>.contains(IndexingIterator<Array<Double>>,Double)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Array<Double>>, Double) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Array<Double>>, Double) -> Bool)
        добавить("Swift.IndexingIterator<Array<Double>>.dropLast(IndexingIterator<Array<Double>>,Int)", "[Double]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Double>>, Int) -> [Double]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Array<Double>>.makeIterator(IndexingIterator<Array<Double>>)", "IndexingIterator<Array<Double>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Array<Double>>) -> IndexingIterator<Array<Double>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Array<Double>>) -> IndexingIterator<Array<Double>>)
        добавить("Swift.IndexingIterator<Array<Double>>.max(IndexingIterator<Array<Double>>)", "Double?", "{ $0.max() } as @Sendable (IndexingIterator<Array<Double>>) -> Double?", { $0.max() } as @Sendable (IndexingIterator<Array<Double>>) -> Double?)
    }

    private mutating func часть192() {
        добавить("Swift.IndexingIterator<Array<Double>>.min(IndexingIterator<Array<Double>>)", "Double?", "{ $0.min() } as @Sendable (IndexingIterator<Array<Double>>) -> Double?", { $0.min() } as @Sendable (IndexingIterator<Array<Double>>) -> Double?)
        добавитьИзменение("Swift.IndexingIterator<Array<Double>>.next(IndexingIterator<Array<Double>>) mutating", "Double?", "{ $0.next() } as @Sendable (inout IndexingIterator<Array<Double>>) -> Double?", { $0.next() } as @Sendable (inout IndexingIterator<Array<Double>>) -> Double?)
        добавить("Swift.IndexingIterator<Array<Double>>.reversed(IndexingIterator<Array<Double>>)", "[Double]", "{ $0.reversed() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double]", { $0.reversed() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<Array<Double>>.shuffled(IndexingIterator<Array<Double>>)", "[Double]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double]", { $0.shuffled() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<Array<Double>>.sorted(IndexingIterator<Array<Double>>)", "[Double]", "{ $0.sorted() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double]", { $0.sorted() } as @Sendable (IndexingIterator<Array<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<Array<Double>>.split(IndexingIterator<Array<Double>>,Double,Int,Bool)", "[ArraySlice<Double>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Double>>, Double, Int, Bool) -> [ArraySlice<Double>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Double>>, Double, Int, Bool) -> [ArraySlice<Double>])
        добавить("Swift.IndexingIterator<Array<Double>>.suffix(IndexingIterator<Array<Double>>,Int)", "[Double]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Array<Double>>, Int) -> [Double]", { $0.suffix($1) } as @Sendable (IndexingIterator<Array<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Array<Double>>.underestimatedCount(IndexingIterator<Array<Double>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Double>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Double>>) -> Int)
        добавить("Swift.IndexingIterator<Array<Int>>.contains(IndexingIterator<Array<Int>>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> Bool)
        добавить("Swift.IndexingIterator<Array<Int>>.dropLast(IndexingIterator<Array<Int>>,Int)", "[Int]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> [Int]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Array<Int>>.makeIterator(IndexingIterator<Array<Int>>)", "IndexingIterator<Array<Int>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Array<Int>>) -> IndexingIterator<Array<Int>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Array<Int>>) -> IndexingIterator<Array<Int>>)
        добавить("Swift.IndexingIterator<Array<Int>>.max(IndexingIterator<Array<Int>>)", "Int?", "{ $0.max() } as @Sendable (IndexingIterator<Array<Int>>) -> Int?", { $0.max() } as @Sendable (IndexingIterator<Array<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<Array<Int>>.min(IndexingIterator<Array<Int>>)", "Int?", "{ $0.min() } as @Sendable (IndexingIterator<Array<Int>>) -> Int?", { $0.min() } as @Sendable (IndexingIterator<Array<Int>>) -> Int?)
        добавитьИзменение("Swift.IndexingIterator<Array<Int>>.next(IndexingIterator<Array<Int>>) mutating", "Int?", "{ $0.next() } as @Sendable (inout IndexingIterator<Array<Int>>) -> Int?", { $0.next() } as @Sendable (inout IndexingIterator<Array<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<Array<Int>>.reversed(IndexingIterator<Array<Int>>)", "[Int]", "{ $0.reversed() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int]", { $0.reversed() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<Array<Int>>.shuffled(IndexingIterator<Array<Int>>)", "[Int]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int]", { $0.shuffled() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<Array<Int>>.sorted(IndexingIterator<Array<Int>>)", "[Int]", "{ $0.sorted() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int]", { $0.sorted() } as @Sendable (IndexingIterator<Array<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<Array<Int>>.split(IndexingIterator<Array<Int>>,Int,Int,Bool)", "[ArraySlice<Int>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Int>>, Int, Int, Bool) -> [ArraySlice<Int>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<Int>>, Int, Int, Bool) -> [ArraySlice<Int>])
        добавить("Swift.IndexingIterator<Array<Int>>.suffix(IndexingIterator<Array<Int>>,Int)", "[Int]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> [Int]", { $0.suffix($1) } as @Sendable (IndexingIterator<Array<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Array<Int>>.underestimatedCount(IndexingIterator<Array<Int>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Int>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Array<Int>>) -> Int)
        добавить("Swift.IndexingIterator<Array<String>>.contains(IndexingIterator<Array<String>>,String)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Array<String>>, String) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Array<String>>, String) -> Bool)
        добавить("Swift.IndexingIterator<Array<String>>.dropLast(IndexingIterator<Array<String>>,Int)", "[String]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Array<String>>, Int) -> [String]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Array<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Array<String>>.joined(IndexingIterator<Array<String>>,String)", "String", "{ $0.joined(separator: $1) } as @Sendable (IndexingIterator<Array<String>>, String) -> String", { $0.joined(separator: $1) } as @Sendable (IndexingIterator<Array<String>>, String) -> String)
        добавить("Swift.IndexingIterator<Array<String>>.makeIterator(IndexingIterator<Array<String>>)", "IndexingIterator<Array<String>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Array<String>>) -> IndexingIterator<Array<String>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Array<String>>) -> IndexingIterator<Array<String>>)
        добавить("Swift.IndexingIterator<Array<String>>.max(IndexingIterator<Array<String>>)", "String?", "{ $0.max() } as @Sendable (IndexingIterator<Array<String>>) -> String?", { $0.max() } as @Sendable (IndexingIterator<Array<String>>) -> String?)
        добавить("Swift.IndexingIterator<Array<String>>.min(IndexingIterator<Array<String>>)", "String?", "{ $0.min() } as @Sendable (IndexingIterator<Array<String>>) -> String?", { $0.min() } as @Sendable (IndexingIterator<Array<String>>) -> String?)
        добавитьИзменение("Swift.IndexingIterator<Array<String>>.next(IndexingIterator<Array<String>>) mutating", "String?", "{ $0.next() } as @Sendable (inout IndexingIterator<Array<String>>) -> String?", { $0.next() } as @Sendable (inout IndexingIterator<Array<String>>) -> String?)
        добавить("Swift.IndexingIterator<Array<String>>.reversed(IndexingIterator<Array<String>>)", "[String]", "{ $0.reversed() } as @Sendable (IndexingIterator<Array<String>>) -> [String]", { $0.reversed() } as @Sendable (IndexingIterator<Array<String>>) -> [String])
        добавить("Swift.IndexingIterator<Array<String>>.shuffled(IndexingIterator<Array<String>>)", "[String]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Array<String>>) -> [String]", { $0.shuffled() } as @Sendable (IndexingIterator<Array<String>>) -> [String])
        добавить("Swift.IndexingIterator<Array<String>>.sorted(IndexingIterator<Array<String>>)", "[String]", "{ $0.sorted() } as @Sendable (IndexingIterator<Array<String>>) -> [String]", { $0.sorted() } as @Sendable (IndexingIterator<Array<String>>) -> [String])
        добавить("Swift.IndexingIterator<Array<String>>.split(IndexingIterator<Array<String>>,String,Int,Bool)", "[ArraySlice<String>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<String>>, String, Int, Bool) -> [ArraySlice<String>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<String>>, String, Int, Bool) -> [ArraySlice<String>])
        добавить("Swift.IndexingIterator<Array<String>>.suffix(IndexingIterator<Array<String>>,Int)", "[String]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Array<String>>, Int) -> [String]", { $0.suffix($1) } as @Sendable (IndexingIterator<Array<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Array<String>>.underestimatedCount(IndexingIterator<Array<String>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Array<String>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Array<String>>) -> Int)
        добавить("Swift.IndexingIterator<Array<UInt8>>.contains(IndexingIterator<Array<UInt8>>,UInt8)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Array<UInt8>>, UInt8) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Array<UInt8>>, UInt8) -> Bool)
        добавить("Swift.IndexingIterator<Array<UInt8>>.dropLast(IndexingIterator<Array<UInt8>>,Int)", "[UInt8]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Array<UInt8>>, Int) -> [UInt8]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Array<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Array<UInt8>>.makeIterator(IndexingIterator<Array<UInt8>>)", "IndexingIterator<Array<UInt8>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Array<UInt8>>) -> IndexingIterator<Array<UInt8>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Array<UInt8>>) -> IndexingIterator<Array<UInt8>>)
        добавить("Swift.IndexingIterator<Array<UInt8>>.max(IndexingIterator<Array<UInt8>>)", "UInt8?", "{ $0.max() } as @Sendable (IndexingIterator<Array<UInt8>>) -> UInt8?", { $0.max() } as @Sendable (IndexingIterator<Array<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Array<UInt8>>.min(IndexingIterator<Array<UInt8>>)", "UInt8?", "{ $0.min() } as @Sendable (IndexingIterator<Array<UInt8>>) -> UInt8?", { $0.min() } as @Sendable (IndexingIterator<Array<UInt8>>) -> UInt8?)
        добавитьИзменение("Swift.IndexingIterator<Array<UInt8>>.next(IndexingIterator<Array<UInt8>>) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout IndexingIterator<Array<UInt8>>) -> UInt8?", { $0.next() } as @Sendable (inout IndexingIterator<Array<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Array<UInt8>>.reversed(IndexingIterator<Array<UInt8>>)", "[UInt8]", "{ $0.reversed() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8]", { $0.reversed() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Array<UInt8>>.shuffled(IndexingIterator<Array<UInt8>>)", "[UInt8]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8]", { $0.shuffled() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Array<UInt8>>.sorted(IndexingIterator<Array<UInt8>>)", "[UInt8]", "{ $0.sorted() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8]", { $0.sorted() } as @Sendable (IndexingIterator<Array<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Array<UInt8>>.split(IndexingIterator<Array<UInt8>>,UInt8,Int,Bool)", "[ArraySlice<UInt8>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Array<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>])
        добавить("Swift.IndexingIterator<Array<UInt8>>.suffix(IndexingIterator<Array<UInt8>>,Int)", "[UInt8]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Array<UInt8>>, Int) -> [UInt8]", { $0.suffix($1) } as @Sendable (IndexingIterator<Array<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Array<UInt8>>.underestimatedCount(IndexingIterator<Array<UInt8>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Array<UInt8>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Array<UInt8>>) -> Int)
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.contains(IndexingIterator<ArraySlice<Bool>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.dropLast(IndexingIterator<ArraySlice<Bool>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.makeIterator(IndexingIterator<ArraySlice<Bool>>)", "IndexingIterator<ArraySlice<Bool>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> IndexingIterator<ArraySlice<Bool>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> IndexingIterator<ArraySlice<Bool>>)
    }

    private mutating func часть240() {
        добавитьИзменение("Swift.IndexingIterator<ArraySlice<Bool>>.next(IndexingIterator<ArraySlice<Bool>>) mutating", "Bool?", "{ $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Bool>>) -> Bool?", { $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Bool>>) -> Bool?)
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.reversed(IndexingIterator<ArraySlice<Bool>>)", "[Bool]", "{ $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> [Bool]", { $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.shuffled(IndexingIterator<ArraySlice<Bool>>)", "[Bool]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> [Bool]", { $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.split(IndexingIterator<ArraySlice<Bool>>,Bool,Int,Bool)", "[ArraySlice<Bool>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>])
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.suffix(IndexingIterator<ArraySlice<Bool>>,Int)", "[Bool]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Int) -> [Bool]", { $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<ArraySlice<Bool>>.underestimatedCount(IndexingIterator<ArraySlice<Bool>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Bool>>) -> Int)
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.contains(IndexingIterator<ArraySlice<Double>>,Double)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Double) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Double) -> Bool)
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.dropLast(IndexingIterator<ArraySlice<Double>>,Int)", "[Double]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Int) -> [Double]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.makeIterator(IndexingIterator<ArraySlice<Double>>)", "IndexingIterator<ArraySlice<Double>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> IndexingIterator<ArraySlice<Double>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> IndexingIterator<ArraySlice<Double>>)
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.max(IndexingIterator<ArraySlice<Double>>)", "Double?", "{ $0.max() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Double?", { $0.max() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Double?)
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.min(IndexingIterator<ArraySlice<Double>>)", "Double?", "{ $0.min() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Double?", { $0.min() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Double?)
        добавитьИзменение("Swift.IndexingIterator<ArraySlice<Double>>.next(IndexingIterator<ArraySlice<Double>>) mutating", "Double?", "{ $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Double>>) -> Double?", { $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Double>>) -> Double?)
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.reversed(IndexingIterator<ArraySlice<Double>>)", "[Double]", "{ $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double]", { $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.shuffled(IndexingIterator<ArraySlice<Double>>)", "[Double]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double]", { $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.sorted(IndexingIterator<ArraySlice<Double>>)", "[Double]", "{ $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double]", { $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.split(IndexingIterator<ArraySlice<Double>>,Double,Int,Bool)", "[ArraySlice<Double>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Double, Int, Bool) -> [ArraySlice<Double>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Double, Int, Bool) -> [ArraySlice<Double>])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.suffix(IndexingIterator<ArraySlice<Double>>,Int)", "[Double]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Int) -> [Double]", { $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<ArraySlice<Double>>.underestimatedCount(IndexingIterator<ArraySlice<Double>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Double>>) -> Int)
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.contains(IndexingIterator<ArraySlice<Int>>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> Bool)
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.dropLast(IndexingIterator<ArraySlice<Int>>,Int)", "[Int]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> [Int]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.makeIterator(IndexingIterator<ArraySlice<Int>>)", "IndexingIterator<ArraySlice<Int>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> IndexingIterator<ArraySlice<Int>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> IndexingIterator<ArraySlice<Int>>)
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.max(IndexingIterator<ArraySlice<Int>>)", "Int?", "{ $0.max() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int?", { $0.max() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.min(IndexingIterator<ArraySlice<Int>>)", "Int?", "{ $0.min() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int?", { $0.min() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int?)
        добавитьИзменение("Swift.IndexingIterator<ArraySlice<Int>>.next(IndexingIterator<ArraySlice<Int>>) mutating", "Int?", "{ $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Int>>) -> Int?", { $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.reversed(IndexingIterator<ArraySlice<Int>>)", "[Int]", "{ $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int]", { $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.shuffled(IndexingIterator<ArraySlice<Int>>)", "[Int]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int]", { $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.sorted(IndexingIterator<ArraySlice<Int>>)", "[Int]", "{ $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int]", { $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.split(IndexingIterator<ArraySlice<Int>>,Int,Int,Bool)", "[ArraySlice<Int>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int, Int, Bool) -> [ArraySlice<Int>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int, Int, Bool) -> [ArraySlice<Int>])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.suffix(IndexingIterator<ArraySlice<Int>>,Int)", "[Int]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> [Int]", { $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<ArraySlice<Int>>.underestimatedCount(IndexingIterator<ArraySlice<Int>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<Int>>) -> Int)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.contains(IndexingIterator<ArraySlice<String>>,String)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, String) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, String) -> Bool)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.dropLast(IndexingIterator<ArraySlice<String>>,Int)", "[String]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, Int) -> [String]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.joined(IndexingIterator<ArraySlice<String>>,String)", "String", "{ $0.joined(separator: $1) } as @Sendable (IndexingIterator<ArraySlice<String>>, String) -> String", { $0.joined(separator: $1) } as @Sendable (IndexingIterator<ArraySlice<String>>, String) -> String)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.makeIterator(IndexingIterator<ArraySlice<String>>)", "IndexingIterator<ArraySlice<String>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> IndexingIterator<ArraySlice<String>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> IndexingIterator<ArraySlice<String>>)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.max(IndexingIterator<ArraySlice<String>>)", "String?", "{ $0.max() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> String?", { $0.max() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> String?)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.min(IndexingIterator<ArraySlice<String>>)", "String?", "{ $0.min() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> String?", { $0.min() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> String?)
        добавитьИзменение("Swift.IndexingIterator<ArraySlice<String>>.next(IndexingIterator<ArraySlice<String>>) mutating", "String?", "{ $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<String>>) -> String?", { $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<String>>) -> String?)
        добавить("Swift.IndexingIterator<ArraySlice<String>>.reversed(IndexingIterator<ArraySlice<String>>)", "[String]", "{ $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String]", { $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.shuffled(IndexingIterator<ArraySlice<String>>)", "[String]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String]", { $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.sorted(IndexingIterator<ArraySlice<String>>)", "[String]", "{ $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String]", { $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<String>>) -> [String])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.split(IndexingIterator<ArraySlice<String>>,String,Int,Bool)", "[ArraySlice<String>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<String>>, String, Int, Bool) -> [ArraySlice<String>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<String>>, String, Int, Bool) -> [ArraySlice<String>])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.suffix(IndexingIterator<ArraySlice<String>>,Int)", "[String]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, Int) -> [String]", { $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<ArraySlice<String>>.underestimatedCount(IndexingIterator<ArraySlice<String>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<String>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<String>>) -> Int)
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.contains(IndexingIterator<ArraySlice<UInt8>>,UInt8)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, UInt8) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, UInt8) -> Bool)
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.dropLast(IndexingIterator<ArraySlice<UInt8>>,Int)", "[UInt8]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, Int) -> [UInt8]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.makeIterator(IndexingIterator<ArraySlice<UInt8>>)", "IndexingIterator<ArraySlice<UInt8>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> IndexingIterator<ArraySlice<UInt8>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> IndexingIterator<ArraySlice<UInt8>>)
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.max(IndexingIterator<ArraySlice<UInt8>>)", "UInt8?", "{ $0.max() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> UInt8?", { $0.max() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.min(IndexingIterator<ArraySlice<UInt8>>)", "UInt8?", "{ $0.min() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> UInt8?", { $0.min() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> UInt8?)
    }

    private mutating func часть288() {
        добавитьИзменение("Swift.IndexingIterator<ArraySlice<UInt8>>.next(IndexingIterator<ArraySlice<UInt8>>) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<UInt8>>) -> UInt8?", { $0.next() } as @Sendable (inout IndexingIterator<ArraySlice<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.reversed(IndexingIterator<ArraySlice<UInt8>>)", "[UInt8]", "{ $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8]", { $0.reversed() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.shuffled(IndexingIterator<ArraySlice<UInt8>>)", "[UInt8]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8]", { $0.shuffled() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.sorted(IndexingIterator<ArraySlice<UInt8>>)", "[UInt8]", "{ $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8]", { $0.sorted() } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.split(IndexingIterator<ArraySlice<UInt8>>,UInt8,Int,Bool)", "[ArraySlice<UInt8>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.suffix(IndexingIterator<ArraySlice<UInt8>>,Int)", "[UInt8]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, Int) -> [UInt8]", { $0.suffix($1) } as @Sendable (IndexingIterator<ArraySlice<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<ArraySlice<UInt8>>.underestimatedCount(IndexingIterator<ArraySlice<UInt8>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ArraySlice<UInt8>>) -> Int)
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.contains(IndexingIterator<ContiguousArray<Bool>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.dropLast(IndexingIterator<ContiguousArray<Bool>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.makeIterator(IndexingIterator<ContiguousArray<Bool>>)", "IndexingIterator<ContiguousArray<Bool>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> IndexingIterator<ContiguousArray<Bool>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> IndexingIterator<ContiguousArray<Bool>>)
        добавитьИзменение("Swift.IndexingIterator<ContiguousArray<Bool>>.next(IndexingIterator<ContiguousArray<Bool>>) mutating", "Bool?", "{ $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Bool>>) -> Bool?", { $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Bool>>) -> Bool?)
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.reversed(IndexingIterator<ContiguousArray<Bool>>)", "[Bool]", "{ $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> [Bool]", { $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.shuffled(IndexingIterator<ContiguousArray<Bool>>)", "[Bool]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> [Bool]", { $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> [Bool])
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.split(IndexingIterator<ContiguousArray<Bool>>,Bool,Int,Bool)", "[ArraySlice<Bool>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Bool, Int, Bool) -> [ArraySlice<Bool>])
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.suffix(IndexingIterator<ContiguousArray<Bool>>,Int)", "[Bool]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Int) -> [Bool]", { $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Bool>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<ContiguousArray<Bool>>.underestimatedCount(IndexingIterator<ContiguousArray<Bool>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Bool>>) -> Int)
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.contains(IndexingIterator<ContiguousArray<Double>>,Double)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Double) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Double) -> Bool)
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.dropLast(IndexingIterator<ContiguousArray<Double>>,Int)", "[Double]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Int) -> [Double]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.makeIterator(IndexingIterator<ContiguousArray<Double>>)", "IndexingIterator<ContiguousArray<Double>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> IndexingIterator<ContiguousArray<Double>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> IndexingIterator<ContiguousArray<Double>>)
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.max(IndexingIterator<ContiguousArray<Double>>)", "Double?", "{ $0.max() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Double?", { $0.max() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Double?)
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.min(IndexingIterator<ContiguousArray<Double>>)", "Double?", "{ $0.min() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Double?", { $0.min() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Double?)
        добавитьИзменение("Swift.IndexingIterator<ContiguousArray<Double>>.next(IndexingIterator<ContiguousArray<Double>>) mutating", "Double?", "{ $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Double>>) -> Double?", { $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Double>>) -> Double?)
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.reversed(IndexingIterator<ContiguousArray<Double>>)", "[Double]", "{ $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double]", { $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.shuffled(IndexingIterator<ContiguousArray<Double>>)", "[Double]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double]", { $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.sorted(IndexingIterator<ContiguousArray<Double>>)", "[Double]", "{ $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double]", { $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> [Double])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.split(IndexingIterator<ContiguousArray<Double>>,Double,Int,Bool)", "[ArraySlice<Double>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Double, Int, Bool) -> [ArraySlice<Double>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Double, Int, Bool) -> [ArraySlice<Double>])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.suffix(IndexingIterator<ContiguousArray<Double>>,Int)", "[Double]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Int) -> [Double]", { $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Double>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<ContiguousArray<Double>>.underestimatedCount(IndexingIterator<ContiguousArray<Double>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Double>>) -> Int)
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.contains(IndexingIterator<ContiguousArray<Int>>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> Bool)
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.dropLast(IndexingIterator<ContiguousArray<Int>>,Int)", "[Int]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> [Int]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.makeIterator(IndexingIterator<ContiguousArray<Int>>)", "IndexingIterator<ContiguousArray<Int>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> IndexingIterator<ContiguousArray<Int>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> IndexingIterator<ContiguousArray<Int>>)
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.max(IndexingIterator<ContiguousArray<Int>>)", "Int?", "{ $0.max() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int?", { $0.max() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.min(IndexingIterator<ContiguousArray<Int>>)", "Int?", "{ $0.min() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int?", { $0.min() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int?)
        добавитьИзменение("Swift.IndexingIterator<ContiguousArray<Int>>.next(IndexingIterator<ContiguousArray<Int>>) mutating", "Int?", "{ $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Int>>) -> Int?", { $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<Int>>) -> Int?)
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.reversed(IndexingIterator<ContiguousArray<Int>>)", "[Int]", "{ $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int]", { $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.shuffled(IndexingIterator<ContiguousArray<Int>>)", "[Int]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int]", { $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.sorted(IndexingIterator<ContiguousArray<Int>>)", "[Int]", "{ $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int]", { $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> [Int])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.split(IndexingIterator<ContiguousArray<Int>>,Int,Int,Bool)", "[ArraySlice<Int>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int, Int, Bool) -> [ArraySlice<Int>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int, Int, Bool) -> [ArraySlice<Int>])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.suffix(IndexingIterator<ContiguousArray<Int>>,Int)", "[Int]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> [Int]", { $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<Int>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<ContiguousArray<Int>>.underestimatedCount(IndexingIterator<ContiguousArray<Int>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<Int>>) -> Int)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.contains(IndexingIterator<ContiguousArray<String>>,String)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String) -> Bool)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.dropLast(IndexingIterator<ContiguousArray<String>>,Int)", "[String]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, Int) -> [String]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.joined(IndexingIterator<ContiguousArray<String>>,String)", "String", "{ $0.joined(separator: $1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String) -> String", { $0.joined(separator: $1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String) -> String)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.makeIterator(IndexingIterator<ContiguousArray<String>>)", "IndexingIterator<ContiguousArray<String>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> IndexingIterator<ContiguousArray<String>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> IndexingIterator<ContiguousArray<String>>)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.max(IndexingIterator<ContiguousArray<String>>)", "String?", "{ $0.max() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> String?", { $0.max() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> String?)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.min(IndexingIterator<ContiguousArray<String>>)", "String?", "{ $0.min() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> String?", { $0.min() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> String?)
        добавитьИзменение("Swift.IndexingIterator<ContiguousArray<String>>.next(IndexingIterator<ContiguousArray<String>>) mutating", "String?", "{ $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<String>>) -> String?", { $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<String>>) -> String?)
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.reversed(IndexingIterator<ContiguousArray<String>>)", "[String]", "{ $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String]", { $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String])
    }

    private mutating func часть336() {
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.shuffled(IndexingIterator<ContiguousArray<String>>)", "[String]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String]", { $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String])
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.sorted(IndexingIterator<ContiguousArray<String>>)", "[String]", "{ $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String]", { $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> [String])
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.split(IndexingIterator<ContiguousArray<String>>,String,Int,Bool)", "[ArraySlice<String>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String, Int, Bool) -> [ArraySlice<String>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<String>>, String, Int, Bool) -> [ArraySlice<String>])
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.suffix(IndexingIterator<ContiguousArray<String>>,Int)", "[String]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, Int) -> [String]", { $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<String>>, Int) -> [String])
        добавить("Swift.IndexingIterator<ContiguousArray<String>>.underestimatedCount(IndexingIterator<ContiguousArray<String>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<String>>) -> Int)
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.contains(IndexingIterator<ContiguousArray<UInt8>>,UInt8)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, UInt8) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, UInt8) -> Bool)
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.dropLast(IndexingIterator<ContiguousArray<UInt8>>,Int)", "[UInt8]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, Int) -> [UInt8]", { $0.dropLast($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.makeIterator(IndexingIterator<ContiguousArray<UInt8>>)", "IndexingIterator<ContiguousArray<UInt8>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> IndexingIterator<ContiguousArray<UInt8>>", { $0.makeIterator() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> IndexingIterator<ContiguousArray<UInt8>>)
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.max(IndexingIterator<ContiguousArray<UInt8>>)", "UInt8?", "{ $0.max() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?", { $0.max() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.min(IndexingIterator<ContiguousArray<UInt8>>)", "UInt8?", "{ $0.min() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?", { $0.min() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?)
        добавитьИзменение("Swift.IndexingIterator<ContiguousArray<UInt8>>.next(IndexingIterator<ContiguousArray<UInt8>>) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?", { $0.next() } as @Sendable (inout IndexingIterator<ContiguousArray<UInt8>>) -> UInt8?)
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.reversed(IndexingIterator<ContiguousArray<UInt8>>)", "[UInt8]", "{ $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8]", { $0.reversed() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.shuffled(IndexingIterator<ContiguousArray<UInt8>>)", "[UInt8]", "{ $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8]", { $0.shuffled() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.sorted(IndexingIterator<ContiguousArray<UInt8>>)", "[UInt8]", "{ $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8]", { $0.sorted() } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> [UInt8])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.split(IndexingIterator<ContiguousArray<UInt8>>,UInt8,Int,Bool)", "[ArraySlice<UInt8>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.suffix(IndexingIterator<ContiguousArray<UInt8>>,Int)", "[UInt8]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, Int) -> [UInt8]", { $0.suffix($1) } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<ContiguousArray<UInt8>>.underestimatedCount(IndexingIterator<ContiguousArray<UInt8>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<ContiguousArray<UInt8>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.contains(IndexingIterator<Slice<Array<Bool>>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.dropLast(IndexingIterator<Slice<Array<Bool>>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.makeIterator(IndexingIterator<Slice<Array<Bool>>>)", "IndexingIterator<Slice<Array<Bool>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> IndexingIterator<Slice<Array<Bool>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> IndexingIterator<Slice<Array<Bool>>>)
        добавитьИзменение("Swift.IndexingIterator<Slice<Array<Bool>>>.next(IndexingIterator<Slice<Array<Bool>>>) mutating", "Bool?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Bool>>>) -> Bool?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Bool>>>) -> Bool?)
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.reversed(IndexingIterator<Slice<Array<Bool>>>)", "[Bool]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> [Bool]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.shuffled(IndexingIterator<Slice<Array<Bool>>>)", "[Bool]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> [Bool]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.split(IndexingIterator<Slice<Array<Bool>>>,Bool,Int,Bool)", "[ArraySlice<Bool>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Bool, Int, Bool) -> [ArraySlice<Bool>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Bool, Int, Bool) -> [ArraySlice<Bool>])
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.suffix(IndexingIterator<Slice<Array<Bool>>>,Int)", "[Bool]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Int) -> [Bool]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Bool>>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<Array<Bool>>>.underestimatedCount(IndexingIterator<Slice<Array<Bool>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Bool>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.contains(IndexingIterator<Slice<Array<Double>>>,Double)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Double) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Double) -> Bool)
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.dropLast(IndexingIterator<Slice<Array<Double>>>,Int)", "[Double]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Int) -> [Double]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.makeIterator(IndexingIterator<Slice<Array<Double>>>)", "IndexingIterator<Slice<Array<Double>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> IndexingIterator<Slice<Array<Double>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> IndexingIterator<Slice<Array<Double>>>)
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.max(IndexingIterator<Slice<Array<Double>>>)", "Double?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Double?", { $0.max() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Double?)
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.min(IndexingIterator<Slice<Array<Double>>>)", "Double?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Double?", { $0.min() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Double?)
        добавитьИзменение("Swift.IndexingIterator<Slice<Array<Double>>>.next(IndexingIterator<Slice<Array<Double>>>) mutating", "Double?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Double>>>) -> Double?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Double>>>) -> Double?)
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.reversed(IndexingIterator<Slice<Array<Double>>>)", "[Double]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.shuffled(IndexingIterator<Slice<Array<Double>>>)", "[Double]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.sorted(IndexingIterator<Slice<Array<Double>>>)", "[Double]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.split(IndexingIterator<Slice<Array<Double>>>,Double,Int,Bool)", "[ArraySlice<Double>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Double, Int, Bool) -> [ArraySlice<Double>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Double, Int, Bool) -> [ArraySlice<Double>])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.suffix(IndexingIterator<Slice<Array<Double>>>,Int)", "[Double]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Int) -> [Double]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Double>>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Slice<Array<Double>>>.underestimatedCount(IndexingIterator<Slice<Array<Double>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Double>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.contains(IndexingIterator<Slice<Array<Int>>>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> Bool)
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.dropLast(IndexingIterator<Slice<Array<Int>>>,Int)", "[Int]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> [Int]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.makeIterator(IndexingIterator<Slice<Array<Int>>>)", "IndexingIterator<Slice<Array<Int>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> IndexingIterator<Slice<Array<Int>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> IndexingIterator<Slice<Array<Int>>>)
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.max(IndexingIterator<Slice<Array<Int>>>)", "Int?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int?", { $0.max() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int?)
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.min(IndexingIterator<Slice<Array<Int>>>)", "Int?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int?", { $0.min() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int?)
        добавитьИзменение("Swift.IndexingIterator<Slice<Array<Int>>>.next(IndexingIterator<Slice<Array<Int>>>) mutating", "Int?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Int>>>) -> Int?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<Int>>>) -> Int?)
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.reversed(IndexingIterator<Slice<Array<Int>>>)", "[Int]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.shuffled(IndexingIterator<Slice<Array<Int>>>)", "[Int]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.sorted(IndexingIterator<Slice<Array<Int>>>)", "[Int]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.split(IndexingIterator<Slice<Array<Int>>>,Int,Int,Bool)", "[ArraySlice<Int>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int, Int, Bool) -> [ArraySlice<Int>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int, Int, Bool) -> [ArraySlice<Int>])
    }

    private mutating func часть384() {
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.suffix(IndexingIterator<Slice<Array<Int>>>,Int)", "[Int]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> [Int]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<Int>>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Slice<Array<Int>>>.underestimatedCount(IndexingIterator<Slice<Array<Int>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<Int>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.contains(IndexingIterator<Slice<Array<String>>>,String)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String) -> Bool)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.dropLast(IndexingIterator<Slice<Array<String>>>,Int)", "[String]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, Int) -> [String]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.joined(IndexingIterator<Slice<Array<String>>>,String)", "String", "{ $0.joined(separator: $1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String) -> String", { $0.joined(separator: $1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String) -> String)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.makeIterator(IndexingIterator<Slice<Array<String>>>)", "IndexingIterator<Slice<Array<String>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> IndexingIterator<Slice<Array<String>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> IndexingIterator<Slice<Array<String>>>)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.max(IndexingIterator<Slice<Array<String>>>)", "String?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> String?", { $0.max() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> String?)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.min(IndexingIterator<Slice<Array<String>>>)", "String?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> String?", { $0.min() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> String?)
        добавитьИзменение("Swift.IndexingIterator<Slice<Array<String>>>.next(IndexingIterator<Slice<Array<String>>>) mutating", "String?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<String>>>) -> String?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<String>>>) -> String?)
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.reversed(IndexingIterator<Slice<Array<String>>>)", "[String]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.shuffled(IndexingIterator<Slice<Array<String>>>)", "[String]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.sorted(IndexingIterator<Slice<Array<String>>>)", "[String]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.split(IndexingIterator<Slice<Array<String>>>,String,Int,Bool)", "[ArraySlice<String>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String, Int, Bool) -> [ArraySlice<String>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<String>>>, String, Int, Bool) -> [ArraySlice<String>])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.suffix(IndexingIterator<Slice<Array<String>>>,Int)", "[String]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, Int) -> [String]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<String>>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Slice<Array<String>>>.underestimatedCount(IndexingIterator<Slice<Array<String>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<String>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.contains(IndexingIterator<Slice<Array<UInt8>>>,UInt8)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, UInt8) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, UInt8) -> Bool)
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.dropLast(IndexingIterator<Slice<Array<UInt8>>>,Int)", "[UInt8]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, Int) -> [UInt8]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.makeIterator(IndexingIterator<Slice<Array<UInt8>>>)", "IndexingIterator<Slice<Array<UInt8>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> IndexingIterator<Slice<Array<UInt8>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> IndexingIterator<Slice<Array<UInt8>>>)
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.max(IndexingIterator<Slice<Array<UInt8>>>)", "UInt8?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?", { $0.max() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.min(IndexingIterator<Slice<Array<UInt8>>>)", "UInt8?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?", { $0.min() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?)
        добавитьИзменение("Swift.IndexingIterator<Slice<Array<UInt8>>>.next(IndexingIterator<Slice<Array<UInt8>>>) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<Array<UInt8>>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.reversed(IndexingIterator<Slice<Array<UInt8>>>)", "[UInt8]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.shuffled(IndexingIterator<Slice<Array<UInt8>>>)", "[UInt8]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.sorted(IndexingIterator<Slice<Array<UInt8>>>)", "[UInt8]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.split(IndexingIterator<Slice<Array<UInt8>>>,UInt8,Int,Bool)", "[ArraySlice<UInt8>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.suffix(IndexingIterator<Slice<Array<UInt8>>>,Int)", "[UInt8]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, Int) -> [UInt8]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<Array<UInt8>>>.underestimatedCount(IndexingIterator<Slice<Array<UInt8>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<Array<UInt8>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.contains(IndexingIterator<Slice<ArraySlice<Bool>>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.dropLast(IndexingIterator<Slice<ArraySlice<Bool>>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.makeIterator(IndexingIterator<Slice<ArraySlice<Bool>>>)", "IndexingIterator<Slice<ArraySlice<Bool>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> IndexingIterator<Slice<ArraySlice<Bool>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> IndexingIterator<Slice<ArraySlice<Bool>>>)
        добавитьИзменение("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.next(IndexingIterator<Slice<ArraySlice<Bool>>>) mutating", "Bool?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Bool>>>) -> Bool?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Bool>>>) -> Bool?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.reversed(IndexingIterator<Slice<ArraySlice<Bool>>>)", "[Bool]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> [Bool]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.shuffled(IndexingIterator<Slice<ArraySlice<Bool>>>)", "[Bool]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> [Bool]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.split(IndexingIterator<Slice<ArraySlice<Bool>>>,Bool,Int,Bool)", "[ArraySlice<Bool>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Bool, Int, Bool) -> [ArraySlice<Bool>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Bool, Int, Bool) -> [ArraySlice<Bool>])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.suffix(IndexingIterator<Slice<ArraySlice<Bool>>>,Int)", "[Bool]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Int) -> [Bool]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Bool>>>.underestimatedCount(IndexingIterator<Slice<ArraySlice<Bool>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Bool>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.contains(IndexingIterator<Slice<ArraySlice<Double>>>,Double)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Double) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Double) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.dropLast(IndexingIterator<Slice<ArraySlice<Double>>>,Int)", "[Double]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Int) -> [Double]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.makeIterator(IndexingIterator<Slice<ArraySlice<Double>>>)", "IndexingIterator<Slice<ArraySlice<Double>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> IndexingIterator<Slice<ArraySlice<Double>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> IndexingIterator<Slice<ArraySlice<Double>>>)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.max(IndexingIterator<Slice<ArraySlice<Double>>>)", "Double?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?", { $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.min(IndexingIterator<Slice<ArraySlice<Double>>>)", "Double?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?", { $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?)
        добавитьИзменение("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.next(IndexingIterator<Slice<ArraySlice<Double>>>) mutating", "Double?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Double>>>) -> Double?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.reversed(IndexingIterator<Slice<ArraySlice<Double>>>)", "[Double]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.shuffled(IndexingIterator<Slice<ArraySlice<Double>>>)", "[Double]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.sorted(IndexingIterator<Slice<ArraySlice<Double>>>)", "[Double]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> [Double])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.split(IndexingIterator<Slice<ArraySlice<Double>>>,Double,Int,Bool)", "[ArraySlice<Double>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Double, Int, Bool) -> [ArraySlice<Double>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Double, Int, Bool) -> [ArraySlice<Double>])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.suffix(IndexingIterator<Slice<ArraySlice<Double>>>,Int)", "[Double]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Int) -> [Double]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>, Int) -> [Double])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Double>>>.underestimatedCount(IndexingIterator<Slice<ArraySlice<Double>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Double>>>) -> Int)
    }

    private mutating func часть432() {
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.contains(IndexingIterator<Slice<ArraySlice<Int>>>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.dropLast(IndexingIterator<Slice<ArraySlice<Int>>>,Int)", "[Int]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> [Int]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.makeIterator(IndexingIterator<Slice<ArraySlice<Int>>>)", "IndexingIterator<Slice<ArraySlice<Int>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> IndexingIterator<Slice<ArraySlice<Int>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> IndexingIterator<Slice<ArraySlice<Int>>>)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.max(IndexingIterator<Slice<ArraySlice<Int>>>)", "Int?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?", { $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.min(IndexingIterator<Slice<ArraySlice<Int>>>)", "Int?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?", { $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?)
        добавитьИзменение("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.next(IndexingIterator<Slice<ArraySlice<Int>>>) mutating", "Int?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<Int>>>) -> Int?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.reversed(IndexingIterator<Slice<ArraySlice<Int>>>)", "[Int]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.shuffled(IndexingIterator<Slice<ArraySlice<Int>>>)", "[Int]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.sorted(IndexingIterator<Slice<ArraySlice<Int>>>)", "[Int]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> [Int])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.split(IndexingIterator<Slice<ArraySlice<Int>>>,Int,Int,Bool)", "[ArraySlice<Int>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int, Int, Bool) -> [ArraySlice<Int>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int, Int, Bool) -> [ArraySlice<Int>])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.suffix(IndexingIterator<Slice<ArraySlice<Int>>>,Int)", "[Int]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> [Int]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>, Int) -> [Int])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<Int>>>.underestimatedCount(IndexingIterator<Slice<ArraySlice<Int>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<Int>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.contains(IndexingIterator<Slice<ArraySlice<String>>>,String)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.dropLast(IndexingIterator<Slice<ArraySlice<String>>>,Int)", "[String]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, Int) -> [String]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.joined(IndexingIterator<Slice<ArraySlice<String>>>,String)", "String", "{ $0.joined(separator: $1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String) -> String", { $0.joined(separator: $1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String) -> String)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.makeIterator(IndexingIterator<Slice<ArraySlice<String>>>)", "IndexingIterator<Slice<ArraySlice<String>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> IndexingIterator<Slice<ArraySlice<String>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> IndexingIterator<Slice<ArraySlice<String>>>)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.max(IndexingIterator<Slice<ArraySlice<String>>>)", "String?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> String?", { $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> String?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.min(IndexingIterator<Slice<ArraySlice<String>>>)", "String?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> String?", { $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> String?)
        добавитьИзменение("Swift.IndexingIterator<Slice<ArraySlice<String>>>.next(IndexingIterator<Slice<ArraySlice<String>>>) mutating", "String?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<String>>>) -> String?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<String>>>) -> String?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.reversed(IndexingIterator<Slice<ArraySlice<String>>>)", "[String]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.shuffled(IndexingIterator<Slice<ArraySlice<String>>>)", "[String]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.sorted(IndexingIterator<Slice<ArraySlice<String>>>)", "[String]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> [String])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.split(IndexingIterator<Slice<ArraySlice<String>>>,String,Int,Bool)", "[ArraySlice<String>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String, Int, Bool) -> [ArraySlice<String>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, String, Int, Bool) -> [ArraySlice<String>])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.suffix(IndexingIterator<Slice<ArraySlice<String>>>,Int)", "[String]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, Int) -> [String]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>, Int) -> [String])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<String>>>.underestimatedCount(IndexingIterator<Slice<ArraySlice<String>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<String>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.contains(IndexingIterator<Slice<ArraySlice<UInt8>>>,UInt8)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, UInt8) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, UInt8) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.dropLast(IndexingIterator<Slice<ArraySlice<UInt8>>>,Int)", "[UInt8]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, Int) -> [UInt8]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.makeIterator(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "IndexingIterator<Slice<ArraySlice<UInt8>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> IndexingIterator<Slice<ArraySlice<UInt8>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> IndexingIterator<Slice<ArraySlice<UInt8>>>)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.max(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "UInt8?", "{ $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?", { $0.max() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.min(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "UInt8?", "{ $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?", { $0.min() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?)
        добавитьИзменение("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.next(IndexingIterator<Slice<ArraySlice<UInt8>>>) mutating", "UInt8?", "{ $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?", { $0.next() } as @Sendable (inout IndexingIterator<Slice<ArraySlice<UInt8>>>) -> UInt8?)
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.reversed(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "[UInt8]", "{ $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8]", { $0.reversed() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.shuffled(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "[UInt8]", "{ $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8]", { $0.shuffled() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.sorted(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "[UInt8]", "{ $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8]", { $0.sorted() } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.split(IndexingIterator<Slice<ArraySlice<UInt8>>>,UInt8,Int,Bool)", "[ArraySlice<UInt8>]", "{ $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>]", { $0.split(separator: $1, maxSplits: $2, omittingEmptySubsequences: $3) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, UInt8, Int, Bool) -> [ArraySlice<UInt8>])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.suffix(IndexingIterator<Slice<ArraySlice<UInt8>>>,Int)", "[UInt8]", "{ $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, Int) -> [UInt8]", { $0.suffix($1) } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>, Int) -> [UInt8])
        добавить("Swift.IndexingIterator<Slice<ArraySlice<UInt8>>>.underestimatedCount(IndexingIterator<Slice<ArraySlice<UInt8>>>)", "Int", "{ $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> Int", { $0.underestimatedCount } as @Sendable (IndexingIterator<Slice<ArraySlice<UInt8>>>) -> Int)
        добавить("Swift.IndexingIterator<Slice<ContiguousArray<Bool>>>.contains(IndexingIterator<Slice<ContiguousArray<Bool>>>,Bool)", "Bool", "{ $0.contains($1) } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>, Bool) -> Bool", { $0.contains($1) } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>, Bool) -> Bool)
        добавить("Swift.IndexingIterator<Slice<ContiguousArray<Bool>>>.dropLast(IndexingIterator<Slice<ContiguousArray<Bool>>>,Int)", "[Bool]", "{ $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>, Int) -> [Bool]", { $0.dropLast($1) } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>, Int) -> [Bool])
        добавить("Swift.IndexingIterator<Slice<ContiguousArray<Bool>>>.makeIterator(IndexingIterator<Slice<ContiguousArray<Bool>>>)", "IndexingIterator<Slice<ContiguousArray<Bool>>>", "{ $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>) -> IndexingIterator<Slice<ContiguousArray<Bool>>>", { $0.makeIterator() } as @Sendable (IndexingIterator<Slice<ContiguousArray<Bool>>>) -> IndexingIterator<Slice<ContiguousArray<Bool>>>)
    }
}
#endif
