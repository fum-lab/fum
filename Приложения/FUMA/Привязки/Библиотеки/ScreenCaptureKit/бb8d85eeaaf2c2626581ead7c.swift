// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit

extension КаталогAPI {
    mutating func бb8d85eeaaf2c2626581ead7c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCStreamConfiguration.height(SCStreamConfiguration)", "Int", "{ $0.height } as @MainActor @Sendable (SCStreamConfiguration) -> Int", { $0.height } as @MainActor @Sendable (SCStreamConfiguration) -> Int, главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.height(SCStreamConfiguration,Int) set", "Void", "{ $0.height = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, Int) -> Void", { $0.height = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, Int) -> Void, главныйАктор: true)
        добавить("ScreenCaptureKit.SCStreamConfiguration.width(SCStreamConfiguration)", "Int", "{ $0.width } as @MainActor @Sendable (SCStreamConfiguration) -> Int", { $0.width } as @MainActor @Sendable (SCStreamConfiguration) -> Int, главныйАктор: true)
        добавитьИзменение("ScreenCaptureKit.SCStreamConfiguration.width(SCStreamConfiguration,Int) set", "Void", "{ $0.width = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, Int) -> Void", { $0.width = $1 } as @MainActor @Sendable (inout SCStreamConfiguration, Int) -> Void, главныйАктор: true)
    }
}
