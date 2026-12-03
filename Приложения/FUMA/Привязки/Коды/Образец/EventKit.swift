// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import EventKit
import Foundation

@MainActor func примерEventKit(_ числа: inout [String: String]) {
    числа["EventKit.EKAlarmProximity.init(rawValue:Int)"] = String(EKAlarmProximity.enter.rawValue as Int)
    числа["EventKit.EKAlarmType.init(rawValue:Int)"] = String(EKAlarmType.audio.rawValue as Int)
    числа["EventKit.EKAuthorizationStatus.init(rawValue:Int)"] = String(EKAuthorizationStatus.denied.rawValue as Int)
    числа["EventKit.EKCalendarEventAvailabilityMask.init(rawValue:UInt)"] = String(EKCalendarEventAvailabilityMask.busy.rawValue as UInt)
    числа["EventKit.EKCalendarType.init(rawValue:Int)"] = String(EKCalendarType.birthday.rawValue as Int)
    числа["EventKit.EKEntityMask.init(rawValue:UInt)"] = String(EKEntityMask.event.rawValue as UInt)
    числа["EventKit.EKEntityType.init(rawValue:UInt)"] = String(EKEntityType.event.rawValue as UInt)
    числа["EventKit.EKError.Code.init(rawValue:Int)"] = String(EKError.Code.alarmGreaterThanRecurrence.rawValue as Int)
    числа["EventKit.EKEventAvailability.init(rawValue:Int)"] = String(EKEventAvailability.busy.rawValue as Int)
    числа["EventKit.EKEventStatus.init(rawValue:Int)"] = String(EKEventStatus.canceled.rawValue as Int)
    числа["EventKit.EKParticipantRole.init(rawValue:Int)"] = String(EKParticipantRole.chair.rawValue as Int)
    числа["EventKit.EKParticipantScheduleStatus.init(rawValue:Int)"] = String(EKParticipantScheduleStatus.cannotDeliver.rawValue as Int)
    числа["EventKit.EKParticipantStatus.init(rawValue:Int)"] = String(EKParticipantStatus.accepted.rawValue as Int)
    числа["EventKit.EKParticipantType.init(rawValue:Int)"] = String(EKParticipantType.group.rawValue as Int)
    числа["EventKit.EKRecurrenceFrequency.init(rawValue:Int)"] = String(EKRecurrenceFrequency.daily.rawValue as Int)
    числа["EventKit.EKReminderPriority.init(rawValue:UInt)"] = String(EKReminderPriority.high.rawValue as UInt)
    числа["EventKit.EKSourceType.init(rawValue:Int)"] = String(EKSourceType.birthdays.rawValue as Int)
    числа["EventKit.EKSpan.init(rawValue:Int)"] = String(EKSpan.futureEvents.rawValue as Int)
    числа["EventKit.EKWeekday.init(rawValue:Int)"] = String(EKWeekday.friday.rawValue as Int)
}
