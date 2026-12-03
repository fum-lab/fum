// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMIDI
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2303c20574d219e932832a85_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDIRestart()", "Darwin.OSStatus", "CoreMIDI.MIDIRestart as @Sendable () -> Darwin.OSStatus", CoreMIDI.MIDIRestart as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
