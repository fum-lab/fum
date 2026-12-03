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
    mutating func б24872aff26d54ee99ac64107_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDIObjectRemoveProperty(MIDIObjectRef,CoreFoundation.CFString)", "Darwin.OSStatus", "CoreMIDI.MIDIObjectRemoveProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString) -> Darwin.OSStatus", CoreMIDI.MIDIObjectRemoveProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMIDI.MIDIObjectSetDataProperty(MIDIObjectRef,CoreFoundation.CFString,CoreFoundation.CFData)", "Darwin.OSStatus", "CoreMIDI.MIDIObjectSetDataProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFData) -> Darwin.OSStatus", CoreMIDI.MIDIObjectSetDataProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFData) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMIDI.MIDIObjectSetDictionaryProperty(MIDIObjectRef,CoreFoundation.CFString,CoreFoundation.CFDictionary)", "Darwin.OSStatus", "CoreMIDI.MIDIObjectSetDictionaryProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFDictionary) -> Darwin.OSStatus", CoreMIDI.MIDIObjectSetDictionaryProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFDictionary) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMIDI.MIDIObjectSetIntegerProperty(MIDIObjectRef,CoreFoundation.CFString,Int32)", "Darwin.OSStatus", "CoreMIDI.MIDIObjectSetIntegerProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, Int32) -> Darwin.OSStatus", CoreMIDI.MIDIObjectSetIntegerProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, Int32) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMIDI.MIDIObjectSetStringProperty(MIDIObjectRef,CoreFoundation.CFString,CoreFoundation.CFString)", "Darwin.OSStatus", "CoreMIDI.MIDIObjectSetStringProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus", CoreMIDI.MIDIObjectSetStringProperty as @MainActor @Sendable (MIDIObjectRef, CoreFoundation.CFString, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
