// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import UIKit

extension КаталогAPI {
    mutating func модуль710() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIKeyboardHIDUsage.init(rawValue:CoreFoundation.CFIndex)", "UIKeyboardHIDUsage?", "{ UIKeyboardHIDUsage(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> UIKeyboardHIDUsage?", { UIKeyboardHIDUsage(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> UIKeyboardHIDUsage?, зависимости: ["CoreFoundation"])
        добавить("UIKit.UIScreen.calibratedLatency(UIScreen)", "CoreFoundation.CFTimeInterval", "{ $0.calibratedLatency } as @MainActor @Sendable (UIScreen) -> CoreFoundation.CFTimeInterval", { $0.calibratedLatency } as @MainActor @Sendable (UIScreen) -> CoreFoundation.CFTimeInterval, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
