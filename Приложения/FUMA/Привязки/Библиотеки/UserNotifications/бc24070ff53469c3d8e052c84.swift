// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import UserNotifications

extension КаталогAPI {
    mutating func бc24070ff53469c3d8e052c84() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotifications.UNLocationNotificationTrigger.init(region:CoreLocation.CLRegion,repeats:Bool)", "UNLocationNotificationTrigger", "{ UNLocationNotificationTrigger(region: $0, repeats: $1) } as @MainActor @Sendable (CoreLocation.CLRegion, Bool) -> UNLocationNotificationTrigger", { UNLocationNotificationTrigger(region: $0, repeats: $1) } as @MainActor @Sendable (CoreLocation.CLRegion, Bool) -> UNLocationNotificationTrigger, зависимости: ["CoreLocation"], главныйАктор: true)
        добавить("UserNotifications.UNLocationNotificationTrigger.region(UNLocationNotificationTrigger)", "CoreLocation.CLRegion", "{ $0.region } as @MainActor @Sendable (UNLocationNotificationTrigger) -> CoreLocation.CLRegion", { $0.region } as @MainActor @Sendable (UNLocationNotificationTrigger) -> CoreLocation.CLRegion, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
