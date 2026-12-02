// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import EventKit
import EventKitUI
import Foundation

extension КаталогAPI {
    mutating func б2a179ec31b6a792491b3dd02() {
        часть0()
    }

    private mutating func часть0() {
        добавить("EventKitUI.EKCalendarChooser.init(selectionStyle:EKCalendarChooserSelectionStyle,displayStyle:EKCalendarChooserDisplayStyle,eventStore:EventKit.EKEventStore)", "EKCalendarChooser", "{ EKCalendarChooser(selectionStyle: $0, displayStyle: $1, eventStore: $2) } as @MainActor @Sendable (EKCalendarChooserSelectionStyle, EKCalendarChooserDisplayStyle, EventKit.EKEventStore) -> EKCalendarChooser", { EKCalendarChooser(selectionStyle: $0, displayStyle: $1, eventStore: $2) } as @MainActor @Sendable (EKCalendarChooserSelectionStyle, EKCalendarChooserDisplayStyle, EventKit.EKEventStore) -> EKCalendarChooser, зависимости: ["EventKit"], главныйАктор: true)
        добавить("EventKitUI.EKCalendarChooser.selectedCalendars(EKCalendarChooser)", "Set<EventKit.EKCalendar>", "{ $0.selectedCalendars } as @MainActor @Sendable (EKCalendarChooser) -> Set<EventKit.EKCalendar>", { $0.selectedCalendars } as @MainActor @Sendable (EKCalendarChooser) -> Set<EventKit.EKCalendar>, зависимости: ["EventKit"], главныйАктор: true)
        добавитьИзменение("EventKitUI.EKCalendarChooser.selectedCalendars(EKCalendarChooser,Set<EventKit.EKCalendar>) set", "Void", "{ $0.selectedCalendars = $1 } as @MainActor @Sendable (inout EKCalendarChooser, Set<EventKit.EKCalendar>) -> Void", { $0.selectedCalendars = $1 } as @MainActor @Sendable (inout EKCalendarChooser, Set<EventKit.EKCalendar>) -> Void, зависимости: ["EventKit"], главныйАктор: true)
        добавить("EventKitUI.EKEventEditViewController.event(EKEventEditViewController)", "EventKit.EKEvent?", "{ $0.event } as @MainActor @Sendable (EKEventEditViewController) -> EventKit.EKEvent?", { $0.event } as @MainActor @Sendable (EKEventEditViewController) -> EventKit.EKEvent?, зависимости: ["EventKit"], главныйАктор: true)
        добавитьИзменение("EventKitUI.EKEventEditViewController.event(EKEventEditViewController,EventKit.EKEvent?) set", "Void", "{ $0.event = $1 } as @MainActor @Sendable (inout EKEventEditViewController, EventKit.EKEvent?) -> Void", { $0.event = $1 } as @MainActor @Sendable (inout EKEventEditViewController, EventKit.EKEvent?) -> Void, зависимости: ["EventKit"], главныйАктор: true)
    }
}
