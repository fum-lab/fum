// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation
import Intents

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6e9956b103c198d575e397dd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INDateComponentsRange.ekRecurrenceRule(INDateComponentsRange)", "EventKit.EKRecurrenceRule?", "{ $0.ekRecurrenceRule() } as @MainActor @Sendable (INDateComponentsRange) -> EventKit.EKRecurrenceRule?", { $0.ekRecurrenceRule() } as @MainActor @Sendable (INDateComponentsRange) -> EventKit.EKRecurrenceRule?, зависимости: ["EventKit"], главныйАктор: true)
        добавить("Intents.INDateComponentsRange.init(ekRecurrenceRule:EventKit.EKRecurrenceRule)", "INDateComponentsRange", "{ INDateComponentsRange(ekRecurrenceRule: $0) } as @MainActor @Sendable (EventKit.EKRecurrenceRule) -> INDateComponentsRange", { INDateComponentsRange(ekRecurrenceRule: $0) } as @MainActor @Sendable (EventKit.EKRecurrenceRule) -> INDateComponentsRange, зависимости: ["EventKit"], главныйАктор: true)
    }
}
#endif
