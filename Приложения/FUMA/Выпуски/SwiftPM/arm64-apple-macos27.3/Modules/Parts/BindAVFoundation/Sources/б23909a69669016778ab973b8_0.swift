// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б23909a69669016778ab973b8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCoreAnimationBeginTimeAtZero() get", "CoreFoundation.CFTimeInterval", "{ AVFoundation.AVCoreAnimationBeginTimeAtZero } as @Sendable () -> CoreFoundation.CFTimeInterval", { AVFoundation.AVCoreAnimationBeginTimeAtZero } as @Sendable () -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"])
    }
}
#endif
