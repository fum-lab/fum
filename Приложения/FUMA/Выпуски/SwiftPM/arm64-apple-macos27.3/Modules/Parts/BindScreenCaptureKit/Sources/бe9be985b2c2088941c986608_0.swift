// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import ScreenCaptureKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe9be985b2c2088941c986608_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCStreamConfiguration.colorMatrix(SCStreamConfiguration)", "CoreFoundation.CFString", "{ $0.colorMatrix } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString", { $0.colorMatrix } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.colorMatrix(SCStreamConfiguration,CoreFoundation.CFString) set", "Void", "{ $0.colorMatrix = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void", { $0.colorMatrix = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.colorSpaceName(SCStreamConfiguration)", "CoreFoundation.CFString", "{ $0.colorSpaceName } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString", { $0.colorSpaceName } as @MainActor @Sendable (SCStreamConfiguration) -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.colorSpaceName(SCStreamConfiguration,CoreFoundation.CFString) set", "Void", "{ $0.colorSpaceName = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void", { $0.colorSpaceName = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
