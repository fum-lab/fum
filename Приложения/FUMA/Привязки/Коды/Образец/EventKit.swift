// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import EventKit
import Foundation

@MainActor func примерEventKit(_ значения: inout [String: String]) {
    значения["EventKit.EKAlarmProximity.init(rawValue:Int)"] = String(EKAlarmProximity.enter.rawValue as Int)
    значения["EventKit.EKAlarmType.init(rawValue:Int)"] = String(EKAlarmType.audio.rawValue as Int)
    значения["EventKit.EKAuthorizationStatus.init(rawValue:Int)"] = String(EKAuthorizationStatus.denied.rawValue as Int)
    значения["EventKit.EKCalendarEventAvailabilityMask.init(rawValue:UInt)"] = String(EKCalendarEventAvailabilityMask.busy.rawValue as UInt)
    значения["EventKit.EKCalendarType.init(rawValue:Int)"] = String(EKCalendarType.birthday.rawValue as Int)
    значения["EventKit.EKEntityMask.init(rawValue:UInt)"] = String(EKEntityMask.event.rawValue as UInt)
    значения["EventKit.EKEntityType.init(rawValue:UInt)"] = String(EKEntityType.event.rawValue as UInt)
    значения["EventKit.EKError.Code.init(rawValue:Int)"] = String(EKError.Code.alarmGreaterThanRecurrence.rawValue as Int)
    значения["EventKit.EKEventAvailability.init(rawValue:Int)"] = String(EKEventAvailability.busy.rawValue as Int)
    значения["EventKit.EKEventStatus.init(rawValue:Int)"] = String(EKEventStatus.canceled.rawValue as Int)
    значения["EventKit.EKParticipantRole.init(rawValue:Int)"] = String(EKParticipantRole.chair.rawValue as Int)
    значения["EventKit.EKParticipantScheduleStatus.init(rawValue:Int)"] = String(EKParticipantScheduleStatus.cannotDeliver.rawValue as Int)
    значения["EventKit.EKParticipantStatus.init(rawValue:Int)"] = String(EKParticipantStatus.accepted.rawValue as Int)
    значения["EventKit.EKParticipantType.init(rawValue:Int)"] = String(EKParticipantType.group.rawValue as Int)
    значения["EventKit.EKRecurrenceFrequency.init(rawValue:Int)"] = String(EKRecurrenceFrequency.daily.rawValue as Int)
    значения["EventKit.EKReminderPriority.init(rawValue:UInt)"] = String(EKReminderPriority.high.rawValue as UInt)
    значения["EventKit.EKSourceType.init(rawValue:Int)"] = String(EKSourceType.birthdays.rawValue as Int)
    значения["EventKit.EKSpan.init(rawValue:Int)"] = String(EKSpan.futureEvents.rawValue as Int)
    значения["EventKit.EKWeekday.init(rawValue:Int)"] = String(EKWeekday.friday.rawValue as Int)
}
