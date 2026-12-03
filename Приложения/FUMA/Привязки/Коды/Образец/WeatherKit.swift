// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import WeatherKit

@MainActor func примерWeatherKit(_ значения: inout [String: String]) {
    значения["WeatherKit.MoonPhase.init(rawValue:String)"] = String(MoonPhase.firstQuarter.rawValue as String)
    значения["WeatherKit.Precipitation.init(rawValue:String)"] = String(Precipitation.hail.rawValue as String)
    значения["WeatherKit.PressureTrend.init(rawValue:String)"] = String(PressureTrend.falling.rawValue as String)
    значения["WeatherKit.UVIndex.ExposureCategory.init(rawValue:String)"] = String(UVIndex.ExposureCategory.extreme.rawValue as String)
    значения["WeatherKit.WeatherAvailability.AvailabilityKind.init(rawValue:String)"] = String(WeatherAvailability.AvailabilityKind.available.rawValue as String)
    значения["WeatherKit.WeatherCondition.init(rawValue:String)"] = String(WeatherCondition.blizzard.rawValue as String)
    значения["WeatherKit.WeatherSeverity.init(rawValue:String)"] = String(WeatherSeverity.extreme.rawValue as String)
    значения["WeatherKit.Wind.CompassDirection.init(rawValue:String)"] = String(Wind.CompassDirection.east.rawValue as String)
}
