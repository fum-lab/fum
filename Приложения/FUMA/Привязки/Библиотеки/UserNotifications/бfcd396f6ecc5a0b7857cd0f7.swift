// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UserNotifications

extension КаталогAPI {
    mutating func бfcd396f6ecc5a0b7857cd0f7() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotifications.UNAuthorizationStatus.ephemeral()", "UNAuthorizationStatus", "{ UNAuthorizationStatus.ephemeral } as @Sendable () -> UNAuthorizationStatus", { UNAuthorizationStatus.ephemeral } as @Sendable () -> UNAuthorizationStatus)
        добавить("UserNotifications.UNMutableNotificationContent.launchImageName(UNMutableNotificationContent)", "String", "{ $0.launchImageName } as @MainActor @Sendable (UNMutableNotificationContent) -> String", { $0.launchImageName } as @MainActor @Sendable (UNMutableNotificationContent) -> String, главныйАктор: true)
        добавитьИзменение("UserNotifications.UNMutableNotificationContent.launchImageName(UNMutableNotificationContent,String) set", "Void", "{ $0.launchImageName = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, String) -> Void", { $0.launchImageName = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, String) -> Void, главныйАктор: true)
        добавить("UserNotifications.UNNotificationCategoryOptions.allowInCarPlay()", "UNNotificationCategoryOptions", "{ UNNotificationCategoryOptions.allowInCarPlay } as @Sendable () -> UNNotificationCategoryOptions", { UNNotificationCategoryOptions.allowInCarPlay } as @Sendable () -> UNNotificationCategoryOptions)
        добавить("UserNotifications.UNNotificationContent.launchImageName(UNNotificationContent)", "String", "{ $0.launchImageName } as @MainActor @Sendable (UNNotificationContent) -> String", { $0.launchImageName } as @MainActor @Sendable (UNNotificationContent) -> String, главныйАктор: true)
        добавить("UserNotifications.UNNotificationSettings.announcementSetting(UNNotificationSettings)", "UNNotificationSetting", "{ $0.announcementSetting } as @MainActor @Sendable (UNNotificationSettings) -> UNNotificationSetting", { $0.announcementSetting } as @MainActor @Sendable (UNNotificationSettings) -> UNNotificationSetting, главныйАктор: true)
        добавить("UserNotifications.UNNotificationSettings.carPlaySetting(UNNotificationSettings)", "UNNotificationSetting", "{ $0.carPlaySetting } as @MainActor @Sendable (UNNotificationSettings) -> UNNotificationSetting", { $0.carPlaySetting } as @MainActor @Sendable (UNNotificationSettings) -> UNNotificationSetting, главныйАктор: true)
        добавить("UserNotifications.UNNotificationSound.defaultRingtone()", "UNNotificationSound", "{ UNNotificationSound.defaultRingtone } as @MainActor @Sendable () -> UNNotificationSound", { UNNotificationSound.defaultRingtone } as @MainActor @Sendable () -> UNNotificationSound, главныйАктор: true)
        добавить("UserNotifications.UNNotificationSound.ringtoneSoundNamed(UNNotificationSoundName)", "UNNotificationSound", "{ UNNotificationSound.ringtoneSoundNamed($0) } as @MainActor @Sendable (UNNotificationSoundName) -> UNNotificationSound", { UNNotificationSound.ringtoneSoundNamed($0) } as @MainActor @Sendable (UNNotificationSoundName) -> UNNotificationSound, главныйАктор: true)
    }
}
