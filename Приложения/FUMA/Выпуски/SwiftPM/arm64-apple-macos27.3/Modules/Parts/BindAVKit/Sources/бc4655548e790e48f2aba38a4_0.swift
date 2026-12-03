// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc4655548e790e48f2aba38a4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVDisplayDynamicRange.!=(AVDisplayDynamicRange,AVDisplayDynamicRange)", "Bool", "{ $0 != $1 } as @Sendable (AVDisplayDynamicRange, AVDisplayDynamicRange) -> Bool", { $0 != $1 } as @Sendable (AVDisplayDynamicRange, AVDisplayDynamicRange) -> Bool)
        добавить("AVKit.AVDisplayDynamicRange.automatic()", "AVDisplayDynamicRange", "{ AVDisplayDynamicRange.automatic } as @Sendable () -> AVDisplayDynamicRange", { AVDisplayDynamicRange.automatic } as @Sendable () -> AVDisplayDynamicRange)
        добавить("AVKit.AVDisplayDynamicRange.constrainedHigh()", "AVDisplayDynamicRange", "{ AVDisplayDynamicRange.constrainedHigh } as @Sendable () -> AVDisplayDynamicRange", { AVDisplayDynamicRange.constrainedHigh } as @Sendable () -> AVDisplayDynamicRange)
        добавить("AVKit.AVDisplayDynamicRange.hashValue(AVDisplayDynamicRange)", "Int", "{ $0.hashValue } as @Sendable (AVDisplayDynamicRange) -> Int", { $0.hashValue } as @Sendable (AVDisplayDynamicRange) -> Int)
        добавить("AVKit.AVDisplayDynamicRange.high()", "AVDisplayDynamicRange", "{ AVDisplayDynamicRange.high } as @Sendable () -> AVDisplayDynamicRange", { AVDisplayDynamicRange.high } as @Sendable () -> AVDisplayDynamicRange)
        добавить("AVKit.AVDisplayDynamicRange.init(rawValue:Int)", "AVDisplayDynamicRange?", "{ AVDisplayDynamicRange(rawValue: $0) } as @Sendable (Int) -> AVDisplayDynamicRange?", { AVDisplayDynamicRange(rawValue: $0) } as @Sendable (Int) -> AVDisplayDynamicRange?)
        добавить("AVKit.AVDisplayDynamicRange.standard()", "AVDisplayDynamicRange", "{ AVDisplayDynamicRange.standard } as @Sendable () -> AVDisplayDynamicRange", { AVDisplayDynamicRange.standard } as @Sendable () -> AVDisplayDynamicRange)
    }
}
#endif
