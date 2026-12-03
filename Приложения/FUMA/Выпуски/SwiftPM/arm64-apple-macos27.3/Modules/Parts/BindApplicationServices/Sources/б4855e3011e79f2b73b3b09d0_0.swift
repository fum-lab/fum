// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ApplicationServices
import CoreFoundation
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4855e3011e79f2b73b3b09d0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ApplicationServices.PasteboardSetPasteLocation(Pasteboard,CoreFoundation.CFURL)", "Darwin.OSStatus", "ApplicationServices.PasteboardSetPasteLocation as @MainActor @Sendable (Pasteboard, CoreFoundation.CFURL) -> Darwin.OSStatus", ApplicationServices.PasteboardSetPasteLocation as @MainActor @Sendable (Pasteboard, CoreFoundation.CFURL) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
