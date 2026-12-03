// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreFoundation
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1411e454711e8c47dcd97d81_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.AudioUnitExtensionSetComponentList(CoreFoundation.CFString,CoreFoundation.CFArray?)", "Darwin.OSStatus", "AudioToolbox.AudioUnitExtensionSetComponentList as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus", AudioToolbox.AudioUnitExtensionSetComponentList as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFArray?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
