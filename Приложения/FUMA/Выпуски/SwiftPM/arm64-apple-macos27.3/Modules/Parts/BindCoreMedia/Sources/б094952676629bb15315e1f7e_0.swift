// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б094952676629bb15315e1f7e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMClock.DisplayGenlockModeChangedMessage.isAnyDisplaySynchronizedToLockedGenlockSignal(CMClock.DisplayGenlockModeChangedMessage)", "Bool", "{ $0.isAnyDisplaySynchronizedToLockedGenlockSignal } as @MainActor @Sendable (CMClock.DisplayGenlockModeChangedMessage) -> Bool", { $0.isAnyDisplaySynchronizedToLockedGenlockSignal } as @MainActor @Sendable (CMClock.DisplayGenlockModeChangedMessage) -> Bool, главныйАктор: true)
        добавить("CoreMedia.CMClock.DisplayGenlockModeChangedMessage.makeMessage(Foundation.Notification)", "CMClock.DisplayGenlockModeChangedMessage?", "{ CMClock.DisplayGenlockModeChangedMessage.makeMessage($0) } as @MainActor @Sendable (Foundation.Notification) -> CMClock.DisplayGenlockModeChangedMessage?", { CMClock.DisplayGenlockModeChangedMessage.makeMessage($0) } as @MainActor @Sendable (Foundation.Notification) -> CMClock.DisplayGenlockModeChangedMessage?, главныйАктор: true)
        добавить("CoreMedia.CMClock.DisplayGenlockModeChangedMessage.makeNotification(CMClock.DisplayGenlockModeChangedMessage)", "Foundation.Notification", "{ CMClock.DisplayGenlockModeChangedMessage.makeNotification($0) } as @MainActor @Sendable (CMClock.DisplayGenlockModeChangedMessage) -> Foundation.Notification", { CMClock.DisplayGenlockModeChangedMessage.makeNotification($0) } as @MainActor @Sendable (CMClock.DisplayGenlockModeChangedMessage) -> Foundation.Notification, главныйАктор: true)
        добавить("CoreMedia.CMClock.genlockClock()", "CMClock?", "{ CMClock.genlockClock } as @Sendable () -> CMClock?", { CMClock.genlockClock } as @Sendable () -> CMClock?)
        добавить("CoreMedia.CMClock.init(audioDeviceUID:String?) throws", "CMClock", "{ try CMClock(audioDeviceUID: $0) } as @Sendable (String?) throws -> CMClock", { try CMClock(audioDeviceUID: $0) } as @Sendable (String?) throws -> CMClock)
        добавить("CoreMedia.CMClock.isAnyDisplaySynchronizedToLockedGenlockSignal()", "Bool", "{ CMClock.isAnyDisplaySynchronizedToLockedGenlockSignal } as @Sendable () -> Bool", { CMClock.isAnyDisplaySynchronizedToLockedGenlockSignal } as @Sendable () -> Bool)
        добавить("CoreMedia.CMClock.setAudioDeviceUID(CMClock,String?) throws", "Void", "{ try $0.setAudioDeviceUID($1) } as @Sendable (CMClock, String?) throws -> Void", { try $0.setAudioDeviceUID($1) } as @Sendable (CMClock, String?) throws -> Void)
    }
}
#endif
