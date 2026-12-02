// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMedia
import Darwin
import Foundation

extension КаталогAPI {
    mutating func модуль179() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMAudioDeviceClockSetAudioDeviceUID(CMClock,CoreFoundation.CFString?)", "Darwin.OSStatus", "CoreMedia.CMAudioDeviceClockSetAudioDeviceUID as @MainActor @Sendable (CMClock, CoreFoundation.CFString?) -> Darwin.OSStatus", CoreMedia.CMAudioDeviceClockSetAudioDeviceUID as @MainActor @Sendable (CMClock, CoreFoundation.CFString?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMMetadataDataTypeRegistryRegisterDataType(CoreFoundation.CFString,CoreFoundation.CFString,CoreFoundation.CFArray)", "Darwin.OSStatus", "CoreMedia.CMMetadataDataTypeRegistryRegisterDataType as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFArray) -> Darwin.OSStatus", CoreMedia.CMMetadataDataTypeRegistryRegisterDataType as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFArray) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseAddTimer(CMTimebase,CoreFoundation.CFRunLoopTimer,CoreFoundation.CFRunLoop)", "Darwin.OSStatus", "CoreMedia.CMTimebaseAddTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CoreFoundation.CFRunLoop) -> Darwin.OSStatus", CoreMedia.CMTimebaseAddTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CoreFoundation.CFRunLoop) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseRemoveTimer(CMTimebase,CoreFoundation.CFRunLoopTimer)", "Darwin.OSStatus", "CoreMedia.CMTimebaseRemoveTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus", CoreMedia.CMTimebaseRemoveTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseSetTimerNextFireTime(CMTimebase,CoreFoundation.CFRunLoopTimer,CMTime,UInt32)", "Darwin.OSStatus", "CoreMedia.CMTimebaseSetTimerNextFireTime as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CMTime, UInt32) -> Darwin.OSStatus", CoreMedia.CMTimebaseSetTimerNextFireTime as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CMTime, UInt32) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseSetTimerToFireImmediately(CMTimebase,CoreFoundation.CFRunLoopTimer)", "Darwin.OSStatus", "CoreMedia.CMTimebaseSetTimerToFireImmediately as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus", CoreMedia.CMTimebaseSetTimerToFireImmediately as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
