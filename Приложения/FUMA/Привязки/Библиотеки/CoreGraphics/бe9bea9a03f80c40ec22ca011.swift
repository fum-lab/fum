// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation

extension КаталогAPI {
    mutating func бe9bea9a03f80c40ec22ca011() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreGraphics.CGBitmapInfo.intersection(CGBitmapInfo,CGBitmapInfo)", "CGBitmapInfo", "{ $0.intersection($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo", { $0.intersection($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo)
        добавить("CoreGraphics.CGBitmapInfo.symmetricDifference(CGBitmapInfo,CGBitmapInfo)", "CGBitmapInfo", "{ $0.symmetricDifference($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo", { $0.symmetricDifference($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo)
        добавить("CoreGraphics.CGBitmapInfo.union(CGBitmapInfo,CGBitmapInfo)", "CGBitmapInfo", "{ $0.union($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo", { $0.union($1) } as @Sendable (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo)
    }
}
