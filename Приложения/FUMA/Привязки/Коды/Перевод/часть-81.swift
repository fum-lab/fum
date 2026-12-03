// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import EventKit
import Foundation
@MainActor func часть7710(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmProximity.enter()", { EKAlarmProximity.enter } as @Sendable () -> EKAlarmProximity)
    } else {
        try обработать("EventKit.EKAlarmProximity.enter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmProximity.rawValue(EKAlarmProximity)", { $0.rawValue } as @Sendable (EKAlarmProximity) -> Int)
    } else {
        try обработать("EventKit.EKAlarmProximity.rawValue(EKAlarmProximity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7713(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmProximity.init(rawValue:Int)", { EKAlarmProximity(rawValue: $0) } as @Sendable (Int) -> EKAlarmProximity?)
    } else {
        try обработать("EventKit.EKAlarmProximity.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmProximity.rawValue(EKAlarmProximity)", { $0.rawValue } as @Sendable (EKAlarmProximity) -> Int)
    } else {
        try обработать("EventKit.EKAlarmProximity.rawValue(EKAlarmProximity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7716(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmType.audio()", { EKAlarmType.audio } as @Sendable () -> EKAlarmType)
    } else {
        try обработать("EventKit.EKAlarmType.audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmType.rawValue(EKAlarmType)", { $0.rawValue } as @Sendable (EKAlarmType) -> Int)
    } else {
        try обработать("EventKit.EKAlarmType.rawValue(EKAlarmType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7719(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmType.init(rawValue:Int)", { EKAlarmType(rawValue: $0) } as @Sendable (Int) -> EKAlarmType?)
    } else {
        try обработать("EventKit.EKAlarmType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAlarmType.rawValue(EKAlarmType)", { $0.rawValue } as @Sendable (EKAlarmType) -> Int)
    } else {
        try обработать("EventKit.EKAlarmType.rawValue(EKAlarmType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7722(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAuthorizationStatus.denied()", { EKAuthorizationStatus.denied } as @Sendable () -> EKAuthorizationStatus)
    } else {
        try обработать("EventKit.EKAuthorizationStatus.denied()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAuthorizationStatus.rawValue(EKAuthorizationStatus)", { $0.rawValue } as @Sendable (EKAuthorizationStatus) -> Int)
    } else {
        try обработать("EventKit.EKAuthorizationStatus.rawValue(EKAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7725(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAuthorizationStatus.init(rawValue:Int)", { EKAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> EKAuthorizationStatus?)
    } else {
        try обработать("EventKit.EKAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKAuthorizationStatus.rawValue(EKAuthorizationStatus)", { $0.rawValue } as @Sendable (EKAuthorizationStatus) -> Int)
    } else {
        try обработать("EventKit.EKAuthorizationStatus.rawValue(EKAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7728(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarEventAvailabilityMask.busy()", { EKCalendarEventAvailabilityMask.busy } as @Sendable () -> EKCalendarEventAvailabilityMask)
    } else {
        try обработать("EventKit.EKCalendarEventAvailabilityMask.busy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarEventAvailabilityMask.rawValue(EKCalendarEventAvailabilityMask)", { $0.rawValue } as @Sendable (EKCalendarEventAvailabilityMask) -> UInt)
    } else {
        try обработать("EventKit.EKCalendarEventAvailabilityMask.rawValue(EKCalendarEventAvailabilityMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7731(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarEventAvailabilityMask.init(rawValue:UInt)", { EKCalendarEventAvailabilityMask(rawValue: $0) } as @Sendable (UInt) -> EKCalendarEventAvailabilityMask)
    } else {
        try обработать("EventKit.EKCalendarEventAvailabilityMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarEventAvailabilityMask.rawValue(EKCalendarEventAvailabilityMask)", { $0.rawValue } as @Sendable (EKCalendarEventAvailabilityMask) -> UInt)
    } else {
        try обработать("EventKit.EKCalendarEventAvailabilityMask.rawValue(EKCalendarEventAvailabilityMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7734(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarType.birthday()", { EKCalendarType.birthday } as @Sendable () -> EKCalendarType)
    } else {
        try обработать("EventKit.EKCalendarType.birthday()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarType.rawValue(EKCalendarType)", { $0.rawValue } as @Sendable (EKCalendarType) -> Int)
    } else {
        try обработать("EventKit.EKCalendarType.rawValue(EKCalendarType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7737(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarType.init(rawValue:Int)", { EKCalendarType(rawValue: $0) } as @Sendable (Int) -> EKCalendarType?)
    } else {
        try обработать("EventKit.EKCalendarType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKCalendarType.rawValue(EKCalendarType)", { $0.rawValue } as @Sendable (EKCalendarType) -> Int)
    } else {
        try обработать("EventKit.EKCalendarType.rawValue(EKCalendarType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7740(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityMask.event()", { EKEntityMask.event } as @Sendable () -> EKEntityMask)
    } else {
        try обработать("EventKit.EKEntityMask.event()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityMask.rawValue(EKEntityMask)", { $0.rawValue } as @Sendable (EKEntityMask) -> UInt)
    } else {
        try обработать("EventKit.EKEntityMask.rawValue(EKEntityMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7743(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityMask.init(rawValue:UInt)", { EKEntityMask(rawValue: $0) } as @Sendable (UInt) -> EKEntityMask)
    } else {
        try обработать("EventKit.EKEntityMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityMask.rawValue(EKEntityMask)", { $0.rawValue } as @Sendable (EKEntityMask) -> UInt)
    } else {
        try обработать("EventKit.EKEntityMask.rawValue(EKEntityMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7746(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityType.event()", { EKEntityType.event } as @Sendable () -> EKEntityType)
    } else {
        try обработать("EventKit.EKEntityType.event()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityType.rawValue(EKEntityType)", { $0.rawValue } as @Sendable (EKEntityType) -> UInt)
    } else {
        try обработать("EventKit.EKEntityType.rawValue(EKEntityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7749(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityType.init(rawValue:UInt)", { EKEntityType(rawValue: $0) } as @Sendable (UInt) -> EKEntityType?)
    } else {
        try обработать("EventKit.EKEntityType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEntityType.rawValue(EKEntityType)", { $0.rawValue } as @Sendable (EKEntityType) -> UInt)
    } else {
        try обработать("EventKit.EKEntityType.rawValue(EKEntityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7752(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKError.Code.alarmGreaterThanRecurrence()", { EKError.Code.alarmGreaterThanRecurrence } as @Sendable () -> EKError.Code)
    } else {
        try обработать("EventKit.EKError.Code.alarmGreaterThanRecurrence()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKError.Code.rawValue(EKError.Code)", { $0.rawValue } as @Sendable (EKError.Code) -> Int)
    } else {
        try обработать("EventKit.EKError.Code.rawValue(EKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7755(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKError.Code.init(rawValue:Int)", { EKError.Code(rawValue: $0) } as @Sendable (Int) -> EKError.Code?)
    } else {
        try обработать("EventKit.EKError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKError.Code.rawValue(EKError.Code)", { $0.rawValue } as @Sendable (EKError.Code) -> Int)
    } else {
        try обработать("EventKit.EKError.Code.rawValue(EKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7758(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventAvailability.busy()", { EKEventAvailability.busy } as @Sendable () -> EKEventAvailability)
    } else {
        try обработать("EventKit.EKEventAvailability.busy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventAvailability.rawValue(EKEventAvailability)", { $0.rawValue } as @Sendable (EKEventAvailability) -> Int)
    } else {
        try обработать("EventKit.EKEventAvailability.rawValue(EKEventAvailability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7761(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventAvailability.init(rawValue:Int)", { EKEventAvailability(rawValue: $0) } as @Sendable (Int) -> EKEventAvailability?)
    } else {
        try обработать("EventKit.EKEventAvailability.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventAvailability.rawValue(EKEventAvailability)", { $0.rawValue } as @Sendable (EKEventAvailability) -> Int)
    } else {
        try обработать("EventKit.EKEventAvailability.rawValue(EKEventAvailability)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7764(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventStatus.canceled()", { EKEventStatus.canceled } as @Sendable () -> EKEventStatus)
    } else {
        try обработать("EventKit.EKEventStatus.canceled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventStatus.rawValue(EKEventStatus)", { $0.rawValue } as @Sendable (EKEventStatus) -> Int)
    } else {
        try обработать("EventKit.EKEventStatus.rawValue(EKEventStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7767(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventStatus.init(rawValue:Int)", { EKEventStatus(rawValue: $0) } as @Sendable (Int) -> EKEventStatus?)
    } else {
        try обработать("EventKit.EKEventStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKEventStatus.rawValue(EKEventStatus)", { $0.rawValue } as @Sendable (EKEventStatus) -> Int)
    } else {
        try обработать("EventKit.EKEventStatus.rawValue(EKEventStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7770(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantRole.chair()", { EKParticipantRole.chair } as @Sendable () -> EKParticipantRole)
    } else {
        try обработать("EventKit.EKParticipantRole.chair()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantRole.rawValue(EKParticipantRole)", { $0.rawValue } as @Sendable (EKParticipantRole) -> Int)
    } else {
        try обработать("EventKit.EKParticipantRole.rawValue(EKParticipantRole)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7773(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantRole.init(rawValue:Int)", { EKParticipantRole(rawValue: $0) } as @Sendable (Int) -> EKParticipantRole?)
    } else {
        try обработать("EventKit.EKParticipantRole.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantRole.rawValue(EKParticipantRole)", { $0.rawValue } as @Sendable (EKParticipantRole) -> Int)
    } else {
        try обработать("EventKit.EKParticipantRole.rawValue(EKParticipantRole)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7776(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantScheduleStatus.cannotDeliver()", { EKParticipantScheduleStatus.cannotDeliver } as @Sendable () -> EKParticipantScheduleStatus)
    } else {
        try обработать("EventKit.EKParticipantScheduleStatus.cannotDeliver()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantScheduleStatus.rawValue(EKParticipantScheduleStatus)", { $0.rawValue } as @Sendable (EKParticipantScheduleStatus) -> Int)
    } else {
        try обработать("EventKit.EKParticipantScheduleStatus.rawValue(EKParticipantScheduleStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7779(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantScheduleStatus.init(rawValue:Int)", { EKParticipantScheduleStatus(rawValue: $0) } as @Sendable (Int) -> EKParticipantScheduleStatus?)
    } else {
        try обработать("EventKit.EKParticipantScheduleStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantScheduleStatus.rawValue(EKParticipantScheduleStatus)", { $0.rawValue } as @Sendable (EKParticipantScheduleStatus) -> Int)
    } else {
        try обработать("EventKit.EKParticipantScheduleStatus.rawValue(EKParticipantScheduleStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7782(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantStatus.accepted()", { EKParticipantStatus.accepted } as @Sendable () -> EKParticipantStatus)
    } else {
        try обработать("EventKit.EKParticipantStatus.accepted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantStatus.rawValue(EKParticipantStatus)", { $0.rawValue } as @Sendable (EKParticipantStatus) -> Int)
    } else {
        try обработать("EventKit.EKParticipantStatus.rawValue(EKParticipantStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7785(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantStatus.init(rawValue:Int)", { EKParticipantStatus(rawValue: $0) } as @Sendable (Int) -> EKParticipantStatus?)
    } else {
        try обработать("EventKit.EKParticipantStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantStatus.rawValue(EKParticipantStatus)", { $0.rawValue } as @Sendable (EKParticipantStatus) -> Int)
    } else {
        try обработать("EventKit.EKParticipantStatus.rawValue(EKParticipantStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7788(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantType.group()", { EKParticipantType.group } as @Sendable () -> EKParticipantType)
    } else {
        try обработать("EventKit.EKParticipantType.group()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantType.rawValue(EKParticipantType)", { $0.rawValue } as @Sendable (EKParticipantType) -> Int)
    } else {
        try обработать("EventKit.EKParticipantType.rawValue(EKParticipantType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7791(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantType.init(rawValue:Int)", { EKParticipantType(rawValue: $0) } as @Sendable (Int) -> EKParticipantType?)
    } else {
        try обработать("EventKit.EKParticipantType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKParticipantType.rawValue(EKParticipantType)", { $0.rawValue } as @Sendable (EKParticipantType) -> Int)
    } else {
        try обработать("EventKit.EKParticipantType.rawValue(EKParticipantType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7794(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKRecurrenceFrequency.daily()", { EKRecurrenceFrequency.daily } as @Sendable () -> EKRecurrenceFrequency)
    } else {
        try обработать("EventKit.EKRecurrenceFrequency.daily()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKRecurrenceFrequency.rawValue(EKRecurrenceFrequency)", { $0.rawValue } as @Sendable (EKRecurrenceFrequency) -> Int)
    } else {
        try обработать("EventKit.EKRecurrenceFrequency.rawValue(EKRecurrenceFrequency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7797(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKRecurrenceFrequency.init(rawValue:Int)", { EKRecurrenceFrequency(rawValue: $0) } as @Sendable (Int) -> EKRecurrenceFrequency?)
    } else {
        try обработать("EventKit.EKRecurrenceFrequency.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKRecurrenceFrequency.rawValue(EKRecurrenceFrequency)", { $0.rawValue } as @Sendable (EKRecurrenceFrequency) -> Int)
    } else {
        try обработать("EventKit.EKRecurrenceFrequency.rawValue(EKRecurrenceFrequency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7800(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKReminderPriority.high()", { EKReminderPriority.high } as @Sendable () -> EKReminderPriority)
    } else {
        try обработать("EventKit.EKReminderPriority.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKReminderPriority.rawValue(EKReminderPriority)", { $0.rawValue } as @Sendable (EKReminderPriority) -> UInt)
    } else {
        try обработать("EventKit.EKReminderPriority.rawValue(EKReminderPriority)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7803(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKReminderPriority.init(rawValue:UInt)", { EKReminderPriority(rawValue: $0) } as @Sendable (UInt) -> EKReminderPriority?)
    } else {
        try обработать("EventKit.EKReminderPriority.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKReminderPriority.rawValue(EKReminderPriority)", { $0.rawValue } as @Sendable (EKReminderPriority) -> UInt)
    } else {
        try обработать("EventKit.EKReminderPriority.rawValue(EKReminderPriority)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7806(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSourceType.birthdays()", { EKSourceType.birthdays } as @Sendable () -> EKSourceType)
    } else {
        try обработать("EventKit.EKSourceType.birthdays()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSourceType.rawValue(EKSourceType)", { $0.rawValue } as @Sendable (EKSourceType) -> Int)
    } else {
        try обработать("EventKit.EKSourceType.rawValue(EKSourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7809(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSourceType.init(rawValue:Int)", { EKSourceType(rawValue: $0) } as @Sendable (Int) -> EKSourceType?)
    } else {
        try обработать("EventKit.EKSourceType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSourceType.rawValue(EKSourceType)", { $0.rawValue } as @Sendable (EKSourceType) -> Int)
    } else {
        try обработать("EventKit.EKSourceType.rawValue(EKSourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7812(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSpan.futureEvents()", { EKSpan.futureEvents } as @Sendable () -> EKSpan)
    } else {
        try обработать("EventKit.EKSpan.futureEvents()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSpan.rawValue(EKSpan)", { $0.rawValue } as @Sendable (EKSpan) -> Int)
    } else {
        try обработать("EventKit.EKSpan.rawValue(EKSpan)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7815(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSpan.init(rawValue:Int)", { EKSpan(rawValue: $0) } as @Sendable (Int) -> EKSpan?)
    } else {
        try обработать("EventKit.EKSpan.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKSpan.rawValue(EKSpan)", { $0.rawValue } as @Sendable (EKSpan) -> Int)
    } else {
        try обработать("EventKit.EKSpan.rawValue(EKSpan)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7818(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKWeekday.friday()", { EKWeekday.friday } as @Sendable () -> EKWeekday)
    } else {
        try обработать("EventKit.EKWeekday.friday()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKWeekday.rawValue(EKWeekday)", { $0.rawValue } as @Sendable (EKWeekday) -> Int)
    } else {
        try обработать("EventKit.EKWeekday.rawValue(EKWeekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7821(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKWeekday.init(rawValue:Int)", { EKWeekday(rawValue: $0) } as @Sendable (Int) -> EKWeekday?)
    } else {
        try обработать("EventKit.EKWeekday.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EventKit.EKWeekday.rawValue(EKWeekday)", { $0.rawValue } as @Sendable (EKWeekday) -> Int)
    } else {
        try обработать("EventKit.EKWeekday.rawValue(EKWeekday)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
