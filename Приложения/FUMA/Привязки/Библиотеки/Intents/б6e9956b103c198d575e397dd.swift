// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation
import Intents

extension КаталогAPI {
    mutating func б6e9956b103c198d575e397dd() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INDateComponentsRange.ekRecurrenceRule(INDateComponentsRange)", "EventKit.EKRecurrenceRule?", "{ $0.ekRecurrenceRule() } as @MainActor @Sendable (INDateComponentsRange) -> EventKit.EKRecurrenceRule?", { $0.ekRecurrenceRule() } as @MainActor @Sendable (INDateComponentsRange) -> EventKit.EKRecurrenceRule?, зависимости: ["EventKit"], главныйАктор: true)
        добавить("Intents.INDateComponentsRange.init(ekRecurrenceRule:EventKit.EKRecurrenceRule)", "INDateComponentsRange", "{ INDateComponentsRange(ekRecurrenceRule: $0) } as @MainActor @Sendable (EventKit.EKRecurrenceRule) -> INDateComponentsRange", { INDateComponentsRange(ekRecurrenceRule: $0) } as @MainActor @Sendable (EventKit.EKRecurrenceRule) -> INDateComponentsRange, зависимости: ["EventKit"], главныйАктор: true)
    }
}
