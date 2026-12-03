// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMIDI
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5e654bcbcfd31c5d6a70f63f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDIBluetoothDriverDisconnect(CoreFoundation.CFString)", "Darwin.OSStatus", "CoreMIDI.MIDIBluetoothDriverDisconnect as @MainActor @Sendable (CoreFoundation.CFString) -> Darwin.OSStatus", CoreMIDI.MIDIBluetoothDriverDisconnect as @MainActor @Sendable (CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
