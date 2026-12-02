// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMIDI
import Darwin
import Foundation

extension КаталогAPI {
    mutating func модуль174() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDIBluetoothDriverActivateAllConnections()", "Darwin.OSStatus", "CoreMIDI.MIDIBluetoothDriverActivateAllConnections as @Sendable () -> Darwin.OSStatus", CoreMIDI.MIDIBluetoothDriverActivateAllConnections as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.MIDIIOErrorNotification.errorCode(MIDIIOErrorNotification)", "Darwin.OSStatus", "{ $0.errorCode } as @Sendable (MIDIIOErrorNotification) -> Darwin.OSStatus", { $0.errorCode } as @Sendable (MIDIIOErrorNotification) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.MIDIRestart()", "Darwin.OSStatus", "CoreMIDI.MIDIRestart as @Sendable () -> Darwin.OSStatus", CoreMIDI.MIDIRestart as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIIDNotUnique() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIIDNotUnique } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIIDNotUnique } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIInvalidClient() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIInvalidClient } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIInvalidClient } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIInvalidPort() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIInvalidPort } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIInvalidPort } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIMessageSendErr() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIMessageSendErr } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIMessageSendErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDINoConnection() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDINoConnection } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDINoConnection } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDINoCurrentSetup() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDINoCurrentSetup } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDINoCurrentSetup } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDINotPermitted() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDINotPermitted } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDINotPermitted } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIObjectNotFound() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIObjectNotFound } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIObjectNotFound } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIServerStartErr() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIServerStartErr } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIServerStartErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDISetupFormatErr() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDISetupFormatErr } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDISetupFormatErr } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIUnknownEndpoint() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIUnknownEndpoint } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIUnknownEndpoint } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIUnknownError() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIUnknownError } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIUnknownError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIUnknownProperty() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIUnknownProperty } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIUnknownProperty } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIWrongEndpointType() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIWrongEndpointType } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIWrongEndpointType } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIWrongPropertyType() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIWrongPropertyType } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIWrongPropertyType } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreMIDI.kMIDIWrongThread() get", "Darwin.OSStatus", "{ CoreMIDI.kMIDIWrongThread } as @Sendable () -> Darwin.OSStatus", { CoreMIDI.kMIDIWrongThread } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
