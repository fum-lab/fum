// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import ImageIO

extension КаталогAPI {
    mutating func бd3339ae967ae2f15536f46dc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageIO.CGImageAnimationStatus.init(rawValue:Darwin.OSStatus)", "CGImageAnimationStatus?", "{ CGImageAnimationStatus(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> CGImageAnimationStatus?", { CGImageAnimationStatus(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> CGImageAnimationStatus?, зависимости: ["Darwin"])
    }
}
