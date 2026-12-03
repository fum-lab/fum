// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import WeatherKit
@MainActor func часть19146(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.MoonPhase.firstQuarter()", { MoonPhase.firstQuarter } as @Sendable () -> MoonPhase)
    } else {
        try обработать("WeatherKit.MoonPhase.firstQuarter()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.MoonPhase.rawValue(MoonPhase)", { $0.rawValue } as @Sendable (MoonPhase) -> String)
    } else {
        try обработать("WeatherKit.MoonPhase.rawValue(MoonPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19149(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.MoonPhase.init(rawValue:String)", { MoonPhase(rawValue: $0) } as @Sendable (String) -> MoonPhase?)
    } else {
        try обработать("WeatherKit.MoonPhase.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.MoonPhase.rawValue(MoonPhase)", { $0.rawValue } as @Sendable (MoonPhase) -> String)
    } else {
        try обработать("WeatherKit.MoonPhase.rawValue(MoonPhase)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19152(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Precipitation.hail()", { Precipitation.hail } as @Sendable () -> Precipitation)
    } else {
        try обработать("WeatherKit.Precipitation.hail()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Precipitation.rawValue(Precipitation)", { $0.rawValue } as @Sendable (Precipitation) -> String)
    } else {
        try обработать("WeatherKit.Precipitation.rawValue(Precipitation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19155(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Precipitation.init(rawValue:String)", { Precipitation(rawValue: $0) } as @Sendable (String) -> Precipitation?)
    } else {
        try обработать("WeatherKit.Precipitation.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Precipitation.rawValue(Precipitation)", { $0.rawValue } as @Sendable (Precipitation) -> String)
    } else {
        try обработать("WeatherKit.Precipitation.rawValue(Precipitation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19158(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.PressureTrend.falling()", { PressureTrend.falling } as @Sendable () -> PressureTrend)
    } else {
        try обработать("WeatherKit.PressureTrend.falling()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.PressureTrend.rawValue(PressureTrend)", { $0.rawValue } as @Sendable (PressureTrend) -> String)
    } else {
        try обработать("WeatherKit.PressureTrend.rawValue(PressureTrend)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19161(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.PressureTrend.init(rawValue:String)", { PressureTrend(rawValue: $0) } as @Sendable (String) -> PressureTrend?)
    } else {
        try обработать("WeatherKit.PressureTrend.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.PressureTrend.rawValue(PressureTrend)", { $0.rawValue } as @Sendable (PressureTrend) -> String)
    } else {
        try обработать("WeatherKit.PressureTrend.rawValue(PressureTrend)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19164(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.UVIndex.ExposureCategory.extreme()", { UVIndex.ExposureCategory.extreme } as @Sendable () -> UVIndex.ExposureCategory)
    } else {
        try обработать("WeatherKit.UVIndex.ExposureCategory.extreme()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.UVIndex.ExposureCategory.rawValue(UVIndex.ExposureCategory)", { $0.rawValue } as @Sendable (UVIndex.ExposureCategory) -> String)
    } else {
        try обработать("WeatherKit.UVIndex.ExposureCategory.rawValue(UVIndex.ExposureCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19167(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.UVIndex.ExposureCategory.init(rawValue:String)", { UVIndex.ExposureCategory(rawValue: $0) } as @Sendable (String) -> UVIndex.ExposureCategory?)
    } else {
        try обработать("WeatherKit.UVIndex.ExposureCategory.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.UVIndex.ExposureCategory.rawValue(UVIndex.ExposureCategory)", { $0.rawValue } as @Sendable (UVIndex.ExposureCategory) -> String)
    } else {
        try обработать("WeatherKit.UVIndex.ExposureCategory.rawValue(UVIndex.ExposureCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19170(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherAvailability.AvailabilityKind.available()", { WeatherAvailability.AvailabilityKind.available } as @Sendable () -> WeatherAvailability.AvailabilityKind)
    } else {
        try обработать("WeatherKit.WeatherAvailability.AvailabilityKind.available()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherAvailability.AvailabilityKind.rawValue(WeatherAvailability.AvailabilityKind)", { $0.rawValue } as @Sendable (WeatherAvailability.AvailabilityKind) -> String)
    } else {
        try обработать("WeatherKit.WeatherAvailability.AvailabilityKind.rawValue(WeatherAvailability.AvailabilityKind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19173(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherAvailability.AvailabilityKind.init(rawValue:String)", { WeatherAvailability.AvailabilityKind(rawValue: $0) } as @Sendable (String) -> WeatherAvailability.AvailabilityKind?)
    } else {
        try обработать("WeatherKit.WeatherAvailability.AvailabilityKind.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherAvailability.AvailabilityKind.rawValue(WeatherAvailability.AvailabilityKind)", { $0.rawValue } as @Sendable (WeatherAvailability.AvailabilityKind) -> String)
    } else {
        try обработать("WeatherKit.WeatherAvailability.AvailabilityKind.rawValue(WeatherAvailability.AvailabilityKind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19176(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherCondition.blizzard()", { WeatherCondition.blizzard } as @Sendable () -> WeatherCondition)
    } else {
        try обработать("WeatherKit.WeatherCondition.blizzard()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherCondition.rawValue(WeatherCondition)", { $0.rawValue } as @Sendable (WeatherCondition) -> String)
    } else {
        try обработать("WeatherKit.WeatherCondition.rawValue(WeatherCondition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19179(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherCondition.init(rawValue:String)", { WeatherCondition(rawValue: $0) } as @Sendable (String) -> WeatherCondition?)
    } else {
        try обработать("WeatherKit.WeatherCondition.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherCondition.rawValue(WeatherCondition)", { $0.rawValue } as @Sendable (WeatherCondition) -> String)
    } else {
        try обработать("WeatherKit.WeatherCondition.rawValue(WeatherCondition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19182(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherSeverity.extreme()", { WeatherSeverity.extreme } as @Sendable () -> WeatherSeverity)
    } else {
        try обработать("WeatherKit.WeatherSeverity.extreme()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherSeverity.rawValue(WeatherSeverity)", { $0.rawValue } as @Sendable (WeatherSeverity) -> String)
    } else {
        try обработать("WeatherKit.WeatherSeverity.rawValue(WeatherSeverity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19185(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherSeverity.init(rawValue:String)", { WeatherSeverity(rawValue: $0) } as @Sendable (String) -> WeatherSeverity?)
    } else {
        try обработать("WeatherKit.WeatherSeverity.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.WeatherSeverity.rawValue(WeatherSeverity)", { $0.rawValue } as @Sendable (WeatherSeverity) -> String)
    } else {
        try обработать("WeatherKit.WeatherSeverity.rawValue(WeatherSeverity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19188(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Wind.CompassDirection.east()", { Wind.CompassDirection.east } as @Sendable () -> Wind.CompassDirection)
    } else {
        try обработать("WeatherKit.Wind.CompassDirection.east()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Wind.CompassDirection.rawValue(Wind.CompassDirection)", { $0.rawValue } as @Sendable (Wind.CompassDirection) -> String)
    } else {
        try обработать("WeatherKit.Wind.CompassDirection.rawValue(Wind.CompassDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19191(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Wind.CompassDirection.init(rawValue:String)", { Wind.CompassDirection(rawValue: $0) } as @Sendable (String) -> Wind.CompassDirection?)
    } else {
        try обработать("WeatherKit.Wind.CompassDirection.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WeatherKit.Wind.CompassDirection.rawValue(Wind.CompassDirection)", { $0.rawValue } as @Sendable (Wind.CompassDirection) -> String)
    } else {
        try обработать("WeatherKit.Wind.CompassDirection.rawValue(Wind.CompassDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
