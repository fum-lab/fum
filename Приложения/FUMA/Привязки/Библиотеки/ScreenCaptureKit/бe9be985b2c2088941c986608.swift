// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func бe9be985b2c2088941c986608() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCStreamConfiguration.colorMatrix(SCStreamConfiguration)", "CoreFoundation.CFString", "{ $0.colorMatrix } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString", { $0.colorMatrix } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.colorMatrix(SCStreamConfiguration,CoreFoundation.CFString) set", "Void", "{ $0.colorMatrix = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void", { $0.colorMatrix = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.colorSpaceName(SCStreamConfiguration)", "CoreFoundation.CFString", "{ $0.colorSpaceName } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString", { $0.colorSpaceName } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.colorSpaceName(SCStreamConfiguration,CoreFoundation.CFString) set", "Void", "{ $0.colorSpaceName = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void", { $0.colorSpaceName = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
