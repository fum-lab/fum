// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыEventKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("EventKit.EKAlarmProximity.rawValue(EKAlarmProximity)", "Int", "{ $0.rawValue } as @Sendable (EKAlarmProximity) -> Int", { $0.rawValue } as @Sendable (EKAlarmProximity) -> Int)
        добавить("EventKit.EKAlarmType.rawValue(EKAlarmType)", "Int", "{ $0.rawValue } as @Sendable (EKAlarmType) -> Int", { $0.rawValue } as @Sendable (EKAlarmType) -> Int)
        добавить("EventKit.EKAuthorizationStatus.rawValue(EKAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (EKAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (EKAuthorizationStatus) -> Int)
        добавить("EventKit.EKCalendarEventAvailabilityMask.rawValue(EKCalendarEventAvailabilityMask)", "UInt", "{ $0.rawValue } as @Sendable (EKCalendarEventAvailabilityMask) -> UInt", { $0.rawValue } as @Sendable (EKCalendarEventAvailabilityMask) -> UInt)
        добавить("EventKit.EKCalendarType.rawValue(EKCalendarType)", "Int", "{ $0.rawValue } as @Sendable (EKCalendarType) -> Int", { $0.rawValue } as @Sendable (EKCalendarType) -> Int)
        добавить("EventKit.EKEntityMask.rawValue(EKEntityMask)", "UInt", "{ $0.rawValue } as @Sendable (EKEntityMask) -> UInt", { $0.rawValue } as @Sendable (EKEntityMask) -> UInt)
        добавить("EventKit.EKEntityType.rawValue(EKEntityType)", "UInt", "{ $0.rawValue } as @Sendable (EKEntityType) -> UInt", { $0.rawValue } as @Sendable (EKEntityType) -> UInt)
        добавить("EventKit.EKError.Code.rawValue(EKError.Code)", "Int", "{ $0.rawValue } as @Sendable (EKError.Code) -> Int", { $0.rawValue } as @Sendable (EKError.Code) -> Int)
        добавить("EventKit.EKEventAvailability.rawValue(EKEventAvailability)", "Int", "{ $0.rawValue } as @Sendable (EKEventAvailability) -> Int", { $0.rawValue } as @Sendable (EKEventAvailability) -> Int)
        добавить("EventKit.EKEventStatus.rawValue(EKEventStatus)", "Int", "{ $0.rawValue } as @Sendable (EKEventStatus) -> Int", { $0.rawValue } as @Sendable (EKEventStatus) -> Int)
        добавить("EventKit.EKParticipantRole.rawValue(EKParticipantRole)", "Int", "{ $0.rawValue } as @Sendable (EKParticipantRole) -> Int", { $0.rawValue } as @Sendable (EKParticipantRole) -> Int)
        добавить("EventKit.EKParticipantScheduleStatus.rawValue(EKParticipantScheduleStatus)", "Int", "{ $0.rawValue } as @Sendable (EKParticipantScheduleStatus) -> Int", { $0.rawValue } as @Sendable (EKParticipantScheduleStatus) -> Int)
        добавить("EventKit.EKParticipantStatus.rawValue(EKParticipantStatus)", "Int", "{ $0.rawValue } as @Sendable (EKParticipantStatus) -> Int", { $0.rawValue } as @Sendable (EKParticipantStatus) -> Int)
        добавить("EventKit.EKParticipantType.rawValue(EKParticipantType)", "Int", "{ $0.rawValue } as @Sendable (EKParticipantType) -> Int", { $0.rawValue } as @Sendable (EKParticipantType) -> Int)
        добавить("EventKit.EKRecurrenceFrequency.rawValue(EKRecurrenceFrequency)", "Int", "{ $0.rawValue } as @Sendable (EKRecurrenceFrequency) -> Int", { $0.rawValue } as @Sendable (EKRecurrenceFrequency) -> Int)
        добавить("EventKit.EKReminderPriority.rawValue(EKReminderPriority)", "UInt", "{ $0.rawValue } as @Sendable (EKReminderPriority) -> UInt", { $0.rawValue } as @Sendable (EKReminderPriority) -> UInt)
        добавить("EventKit.EKSourceType.rawValue(EKSourceType)", "Int", "{ $0.rawValue } as @Sendable (EKSourceType) -> Int", { $0.rawValue } as @Sendable (EKSourceType) -> Int)
        добавить("EventKit.EKSpan.rawValue(EKSpan)", "Int", "{ $0.rawValue } as @Sendable (EKSpan) -> Int", { $0.rawValue } as @Sendable (EKSpan) -> Int)
        добавить("EventKit.EKWeekday.rawValue(EKWeekday)", "Int", "{ $0.rawValue } as @Sendable (EKWeekday) -> Int", { $0.rawValue } as @Sendable (EKWeekday) -> Int)
    }
}
#endif
