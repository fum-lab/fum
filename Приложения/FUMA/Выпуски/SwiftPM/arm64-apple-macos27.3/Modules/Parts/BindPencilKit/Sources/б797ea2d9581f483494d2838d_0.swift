// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import PencilKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б797ea2d9581f483494d2838d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PencilKit.PKAppleDrawingTypeIdentifier() get", "CoreFoundation.CFString", "{ PencilKit.PKAppleDrawingTypeIdentifier } as @MainActor @Sendable () -> CoreFoundation.CFString", { PencilKit.PKAppleDrawingTypeIdentifier } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
