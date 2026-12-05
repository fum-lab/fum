// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func `подключитьИнтервалыDate`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.DateInterval.contains(DateInterval,Date)", "Bool", "{ guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.contains($1) } as @Sendable (DateInterval, Date) throws -> Bool", { guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.contains($1) } as @Sendable (DateInterval, Date) throws -> Bool)
        добавить("FoundationEssentials.DateInterval.init(start:Date,duration:TimeInterval)", "DateInterval", "{ guard $1.isFinite && $1 >= 0 && ($0.timeIntervalSinceReferenceDate + $1).isFinite else { throw POSIXError(.ERANGE) }; return DateInterval(start: $0, duration: $1) } as @Sendable (Date, TimeInterval) throws -> DateInterval", { guard $1.isFinite && $1 >= 0 && ($0.timeIntervalSinceReferenceDate + $1).isFinite else { throw POSIXError(.ERANGE) }; return DateInterval(start: $0, duration: $1) } as @Sendable (Date, TimeInterval) throws -> DateInterval)
        добавить("FoundationEssentials.DateInterval.init(start:Date,end:Date)", "DateInterval", "{ guard $0 <= $1 && $1.timeIntervalSince($0).isFinite else { throw POSIXError(.ERANGE) }; return DateInterval(start: $0, end: $1) } as @Sendable (Date, Date) throws -> DateInterval", { guard $0 <= $1 && $1.timeIntervalSince($0).isFinite else { throw POSIXError(.ERANGE) }; return DateInterval(start: $0, end: $1) } as @Sendable (Date, Date) throws -> DateInterval)
        добавить("FoundationEssentials.DateInterval.intersection(DateInterval,DateInterval)", "DateInterval?", "{ guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.intersection(with: $1) } as @Sendable (DateInterval, DateInterval) throws -> DateInterval?", { guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.intersection(with: $1) } as @Sendable (DateInterval, DateInterval) throws -> DateInterval?)
        добавить("FoundationEssentials.DateInterval.intersects(DateInterval,DateInterval)", "Bool", "{ guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.intersects($1) } as @Sendable (DateInterval, DateInterval) throws -> Bool", { guard $0.end.timeIntervalSinceReferenceDate.isFinite && $0.duration.isFinite && $0.duration >= 0 && $1.end.timeIntervalSinceReferenceDate.isFinite && $1.duration.isFinite && $1.duration >= 0 else { throw POSIXError(.ERANGE) }; return $0.intersects($1) } as @Sendable (DateInterval, DateInterval) throws -> Bool)
    }
}
