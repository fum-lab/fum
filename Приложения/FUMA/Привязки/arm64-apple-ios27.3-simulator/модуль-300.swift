// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOSurface
import let IOSurface.kIOSurfaceElementWidth

extension КаталогAPI {
    mutating func модуль300() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOSurface.kIOSurfaceElementWidth() get", "CoreFoundation.CFString", "{ kIOSurfaceElementWidth } as @MainActor @Sendable () -> CoreFoundation.CFString", { kIOSurfaceElementWidth } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation", "let IOSurface.kIOSurfaceElementWidth"], главныйАктор: true)
    }
}
