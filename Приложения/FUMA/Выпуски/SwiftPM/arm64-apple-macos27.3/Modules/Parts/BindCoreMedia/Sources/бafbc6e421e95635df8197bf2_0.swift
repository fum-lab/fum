// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMedia
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бafbc6e421e95635df8197bf2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMMetadataDataTypeRegistryRegisterDataType(CoreFoundation.CFString,CoreFoundation.CFString,CoreFoundation.CFArray)", "Darwin.OSStatus", "CoreMedia.CMMetadataDataTypeRegistryRegisterDataType as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFArray) -> Darwin.OSStatus", CoreMedia.CMMetadataDataTypeRegistryRegisterDataType as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFString, CoreFoundation.CFArray) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseAddTimer(CMTimebase,CoreFoundation.CFRunLoopTimer,CoreFoundation.CFRunLoop)", "Darwin.OSStatus", "CoreMedia.CMTimebaseAddTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CoreFoundation.CFRunLoop) -> Darwin.OSStatus", CoreMedia.CMTimebaseAddTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CoreFoundation.CFRunLoop) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseRemoveTimer(CMTimebase,CoreFoundation.CFRunLoopTimer)", "Darwin.OSStatus", "CoreMedia.CMTimebaseRemoveTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus", CoreMedia.CMTimebaseRemoveTimer as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseSetTimerNextFireTime(CMTimebase,CoreFoundation.CFRunLoopTimer,CMTime,UInt32)", "Darwin.OSStatus", "CoreMedia.CMTimebaseSetTimerNextFireTime as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CMTime, UInt32) -> Darwin.OSStatus", CoreMedia.CMTimebaseSetTimerNextFireTime as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer, CMTime, UInt32) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreMedia.CMTimebaseSetTimerToFireImmediately(CMTimebase,CoreFoundation.CFRunLoopTimer)", "Darwin.OSStatus", "CoreMedia.CMTimebaseSetTimerToFireImmediately as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus", CoreMedia.CMTimebaseSetTimerToFireImmediately as @MainActor @Sendable (CMTimebase, CoreFoundation.CFRunLoopTimer) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
