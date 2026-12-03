// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import ImageIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd3339ae967ae2f15536f46dc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageIO.CGImageAnimationStatus.init(rawValue:Darwin.OSStatus)", "CGImageAnimationStatus?", "{ CGImageAnimationStatus(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> CGImageAnimationStatus?", { CGImageAnimationStatus(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> CGImageAnimationStatus?, зависимости: ["Darwin"])
    }
}
#endif
