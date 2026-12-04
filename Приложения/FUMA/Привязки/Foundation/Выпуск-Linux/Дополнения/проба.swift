// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавитьИзменение("Foundation.Date.ISO8601FormatStyle.dateSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateSeparator) set", "Void", "{ $0.dateSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateSeparator) -> Void", { $0.dateSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateSeparator) -> Void, импорт: "Foundation")
        добавитьИзменение("Foundation.Date.ISO8601FormatStyle.dateTimeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.DateTimeSeparator) set", "Void", "{ $0.dateTimeSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateTimeSeparator) -> Void", { $0.dateTimeSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.DateTimeSeparator) -> Void, импорт: "Foundation")
        добавитьИзменение("Foundation.Date.ISO8601FormatStyle.includingFractionalSeconds(Date.ISO8601FormatStyle,Bool) set", "Void", "{ $0.includingFractionalSeconds = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Bool) -> Void", { $0.includingFractionalSeconds = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Bool) -> Void, импорт: "Foundation")
        добавитьИзменение("Foundation.Date.ISO8601FormatStyle.timeSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeSeparator) set", "Void", "{ $0.timeSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeSeparator) -> Void", { $0.timeSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeSeparator) -> Void, импорт: "Foundation")
        добавитьИзменение("Foundation.Date.ISO8601FormatStyle.timeZoneSeparator(Date.ISO8601FormatStyle,Date.ISO8601FormatStyle.TimeZoneSeparator) set", "Void", "{ $0.timeZoneSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Void", { $0.timeZoneSeparator = $1 } as @Sendable (inout Date.ISO8601FormatStyle, Date.ISO8601FormatStyle.TimeZoneSeparator) -> Void, импорт: "Foundation")
        добавить("Foundation.DateFormatter.amSymbol(DateFormatter)", "String", "{ $0.amSymbol } as @Sendable (DateFormatter) -> String", { $0.amSymbol } as @Sendable (DateFormatter) -> String, импорт: "Foundation")
        добавитьИзменение("Foundation.DateFormatter.amSymbol(DateFormatter,String) set", "Void", "{ $0.amSymbol = $1 } as @Sendable (inout DateFormatter, String) -> Void", { $0.amSymbol = $1 } as @Sendable (inout DateFormatter, String) -> Void, импорт: "Foundation")
        добавить("Foundation.DateFormatter.init()", "DateFormatter", "{ DateFormatter() } as @Sendable () -> DateFormatter", { DateFormatter() } as @Sendable () -> DateFormatter, импорт: "Foundation")
    }
}
