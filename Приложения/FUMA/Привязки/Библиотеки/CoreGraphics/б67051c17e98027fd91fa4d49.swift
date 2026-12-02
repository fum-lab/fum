// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation

extension КаталогAPI {
    mutating func б67051c17e98027fd91fa4d49() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGTextEncoding.!=(CGTextEncoding,CGTextEncoding)", "Bool", "{ $0 != $1 } as @Sendable (CGTextEncoding, CGTextEncoding) -> Bool", { $0 != $1 } as @Sendable (CGTextEncoding, CGTextEncoding) -> Bool)
        добавить("CoreGraphics.CGTextEncoding.encodingFontSpecific()", "CGTextEncoding", "{ CGTextEncoding.encodingFontSpecific } as @Sendable () -> CGTextEncoding", { CGTextEncoding.encodingFontSpecific } as @Sendable () -> CGTextEncoding)
        добавить("CoreGraphics.CGTextEncoding.encodingMacRoman()", "CGTextEncoding", "{ CGTextEncoding.encodingMacRoman } as @Sendable () -> CGTextEncoding", { CGTextEncoding.encodingMacRoman } as @Sendable () -> CGTextEncoding)
        добавить("CoreGraphics.CGTextEncoding.hashValue(CGTextEncoding)", "Int", "{ $0.hashValue } as @Sendable (CGTextEncoding) -> Int", { $0.hashValue } as @Sendable (CGTextEncoding) -> Int)
        добавить("CoreGraphics.CGTextEncoding.init(rawValue:Int32)", "CGTextEncoding?", "{ CGTextEncoding(rawValue: $0) } as @Sendable (Int32) -> CGTextEncoding?", { CGTextEncoding(rawValue: $0) } as @Sendable (Int32) -> CGTextEncoding?)
    }
}
