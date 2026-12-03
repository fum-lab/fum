// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import DataDetection
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б925f095dd79211f36b886421_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSPasteboard.DetectedValues.calendarEvents(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchCalendarEvent]", "{ $0.calendarEvents } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchCalendarEvent]", { $0.calendarEvents } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchCalendarEvent], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.emailAddresses(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchEmailAddress]", "{ $0.emailAddresses } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchEmailAddress]", { $0.emailAddresses } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchEmailAddress], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.flightNumbers(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchFlightNumber]", "{ $0.flightNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchFlightNumber]", { $0.flightNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchFlightNumber], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.links(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchLink]", "{ $0.links } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchLink]", { $0.links } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchLink], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.moneyAmounts(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchMoneyAmount]", "{ $0.moneyAmounts } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchMoneyAmount]", { $0.moneyAmounts } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchMoneyAmount], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.phoneNumbers(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchPhoneNumber]", "{ $0.phoneNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchPhoneNumber]", { $0.phoneNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchPhoneNumber], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.postalAddresses(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchPostalAddress]", "{ $0.postalAddresses } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchPostalAddress]", { $0.postalAddresses } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchPostalAddress], зависимости: ["DataDetection"], главныйАктор: true)
        добавить("AppKit.NSPasteboard.DetectedValues.shipmentTrackingNumbers(NSPasteboard.DetectedValues)", "[DataDetection.DDMatchShipmentTrackingNumber]", "{ $0.shipmentTrackingNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchShipmentTrackingNumber]", { $0.shipmentTrackingNumbers } as @MainActor @Sendable (NSPasteboard.DetectedValues) -> [DataDetection.DDMatchShipmentTrackingNumber], зависимости: ["DataDetection"], главныйАктор: true)
    }
}
#endif
