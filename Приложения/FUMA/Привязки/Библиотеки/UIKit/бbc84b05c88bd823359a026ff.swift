// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DataDetection
import Foundation
import UIKit

extension КаталогAPI {
    mutating func бbc84b05c88bd823359a026ff() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIPasteboard.DetectedValues.calendarEvents(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchCalendarEvent]", "{ $0.calendarEvents } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchCalendarEvent]", { $0.calendarEvents } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchCalendarEvent], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.emailAddresses(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchEmailAddress]", "{ $0.emailAddresses } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchEmailAddress]", { $0.emailAddresses } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchEmailAddress], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.flightNumbers(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchFlightNumber]", "{ $0.flightNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchFlightNumber]", { $0.flightNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchFlightNumber], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.links(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchLink]", "{ $0.links } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchLink]", { $0.links } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchLink], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.moneyAmounts(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchMoneyAmount]", "{ $0.moneyAmounts } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchMoneyAmount]", { $0.moneyAmounts } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchMoneyAmount], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.phoneNumbers(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchPhoneNumber]", "{ $0.phoneNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchPhoneNumber]", { $0.phoneNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchPhoneNumber], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.postalAddresses(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchPostalAddress]", "{ $0.postalAddresses } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchPostalAddress]", { $0.postalAddresses } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchPostalAddress], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("UIKit.UIPasteboard.DetectedValues.shipmentTrackingNumbers(UIPasteboard.DetectedValues)", "[DataDetection.DDMatchShipmentTrackingNumber]", "{ $0.shipmentTrackingNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchShipmentTrackingNumber]", { $0.shipmentTrackingNumbers } as @MainActor @Sendable (UIPasteboard.DetectedValues) -> [DataDetection.DDMatchShipmentTrackingNumber], зависимости: ["DataDetection"], главныйАктор: true)
    }
}
