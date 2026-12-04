// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьDateLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.Date.!=(Date,Date)", "Bool", "{ $0 != $1 } as @Sendable (Date, Date) -> Bool", { $0 != $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.+(Date,TimeInterval)", "Date", "{ $0 + $1 } as @Sendable (Date, TimeInterval) -> Date", { $0 + $1 } as @Sendable (Date, TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.-(Date,TimeInterval)", "Date", "{ $0 - $1 } as @Sendable (Date, TimeInterval) -> Date", { $0 - $1 } as @Sendable (Date, TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.<(Date,Date)", "Bool", "{ $0 < $1 } as @Sendable (Date, Date) -> Bool", { $0 < $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.<=(Date,Date)", "Bool", "{ $0 <= $1 } as @Sendable (Date, Date) -> Bool", { $0 <= $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.==(Date,Date)", "Bool", "{ $0 == $1 } as @Sendable (Date, Date) -> Bool", { $0 == $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.>(Date,Date)", "Bool", "{ $0 > $1 } as @Sendable (Date, Date) -> Bool", { $0 > $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.>=(Date,Date)", "Bool", "{ $0 >= $1 } as @Sendable (Date, Date) -> Bool", { $0 >= $1 } as @Sendable (Date, Date) -> Bool)
        добавить("FoundationEssentials.Date.addingTimeInterval(Date,TimeInterval)", "Date", "{ $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date", { $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.advanced(Date,TimeInterval)", "Date", "{ $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date", { $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.distance(Date,Date)", "TimeInterval", "{ $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval", { $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval)
        добавить("FoundationEssentials.Date.init(timeInterval:TimeInterval,since:Date)", "Date", "{ Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date", { Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date)
        добавить("FoundationEssentials.Date.init(timeIntervalSince1970:TimeInterval)", "Date", "{ Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date", { Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.init(timeIntervalSinceReferenceDate:TimeInterval)", "Date", "{ Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date", { Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date)
        добавить("FoundationEssentials.Date.timeIntervalBetween1970AndReferenceDate()", "TimeInterval", "{ Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> TimeInterval", { Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> TimeInterval)
        добавить("FoundationEssentials.Date.timeIntervalSince(Date,Date)", "TimeInterval", "{ $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval", { $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval)
        добавить("FoundationEssentials.Date.timeIntervalSince1970(Date)", "TimeInterval", "{ $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval", { $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval)
        добавить("FoundationEssentials.Date.timeIntervalSinceReferenceDate(Date)", "TimeInterval", "{ $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
    }
}
