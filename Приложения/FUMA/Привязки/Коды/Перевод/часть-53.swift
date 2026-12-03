// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreLocation
import Foundation
@MainActor func часть6231(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAccuracyAuthorization.fullAccuracy()", { CLAccuracyAuthorization.fullAccuracy } as @Sendable () -> CLAccuracyAuthorization)
    } else {
        try обработать("CoreLocation.CLAccuracyAuthorization.fullAccuracy()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAccuracyAuthorization.rawValue(CLAccuracyAuthorization)", { $0.rawValue } as @Sendable (CLAccuracyAuthorization) -> Int)
    } else {
        try обработать("CoreLocation.CLAccuracyAuthorization.rawValue(CLAccuracyAuthorization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6234(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAccuracyAuthorization.init(rawValue:Int)", { CLAccuracyAuthorization(rawValue: $0) } as @Sendable (Int) -> CLAccuracyAuthorization?)
    } else {
        try обработать("CoreLocation.CLAccuracyAuthorization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAccuracyAuthorization.rawValue(CLAccuracyAuthorization)", { $0.rawValue } as @Sendable (CLAccuracyAuthorization) -> Int)
    } else {
        try обработать("CoreLocation.CLAccuracyAuthorization.rawValue(CLAccuracyAuthorization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6237(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLActivityType.airborne()", { CLActivityType.airborne } as @Sendable () -> CLActivityType)
    } else {
        try обработать("CoreLocation.CLActivityType.airborne()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLActivityType.rawValue(CLActivityType)", { $0.rawValue } as @Sendable (CLActivityType) -> Int)
    } else {
        try обработать("CoreLocation.CLActivityType.rawValue(CLActivityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6240(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLActivityType.init(rawValue:Int)", { CLActivityType(rawValue: $0) } as @Sendable (Int) -> CLActivityType?)
    } else {
        try обработать("CoreLocation.CLActivityType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLActivityType.rawValue(CLActivityType)", { $0.rawValue } as @Sendable (CLActivityType) -> Int)
    } else {
        try обработать("CoreLocation.CLActivityType.rawValue(CLActivityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6243(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAuthorizationStatus.authorized()", { CLAuthorizationStatus.authorized } as @Sendable () -> CLAuthorizationStatus)
    } else {
        try обработать("CoreLocation.CLAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAuthorizationStatus.rawValue(CLAuthorizationStatus)", { $0.rawValue } as @Sendable (CLAuthorizationStatus) -> Int32)
    } else {
        try обработать("CoreLocation.CLAuthorizationStatus.rawValue(CLAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6246(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAuthorizationStatus.init(rawValue:Int32)", { CLAuthorizationStatus(rawValue: $0) } as @Sendable (Int32) -> CLAuthorizationStatus?)
    } else {
        try обработать("CoreLocation.CLAuthorizationStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLAuthorizationStatus.rawValue(CLAuthorizationStatus)", { $0.rawValue } as @Sendable (CLAuthorizationStatus) -> Int32)
    } else {
        try обработать("CoreLocation.CLAuthorizationStatus.rawValue(CLAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6249(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLDeviceOrientation.faceDown()", { CLDeviceOrientation.faceDown } as @Sendable () -> CLDeviceOrientation)
    } else {
        try обработать("CoreLocation.CLDeviceOrientation.faceDown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLDeviceOrientation.rawValue(CLDeviceOrientation)", { $0.rawValue } as @Sendable (CLDeviceOrientation) -> Int32)
    } else {
        try обработать("CoreLocation.CLDeviceOrientation.rawValue(CLDeviceOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6252(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLDeviceOrientation.init(rawValue:Int32)", { CLDeviceOrientation(rawValue: $0) } as @Sendable (Int32) -> CLDeviceOrientation?)
    } else {
        try обработать("CoreLocation.CLDeviceOrientation.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLDeviceOrientation.rawValue(CLDeviceOrientation)", { $0.rawValue } as @Sendable (CLDeviceOrientation) -> Int32)
    } else {
        try обработать("CoreLocation.CLDeviceOrientation.rawValue(CLDeviceOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6255(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLError.Code.deferredAccuracyTooLow()", { CLError.Code.deferredAccuracyTooLow } as @Sendable () -> CLError.Code)
    } else {
        try обработать("CoreLocation.CLError.Code.deferredAccuracyTooLow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLError.Code.rawValue(CLError.Code)", { $0.rawValue } as @Sendable (CLError.Code) -> Int)
    } else {
        try обработать("CoreLocation.CLError.Code.rawValue(CLError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6258(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLError.Code.init(rawValue:Int)", { CLError.Code(rawValue: $0) } as @Sendable (Int) -> CLError.Code?)
    } else {
        try обработать("CoreLocation.CLError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLError.Code.rawValue(CLError.Code)", { $0.rawValue } as @Sendable (CLError.Code) -> Int)
    } else {
        try обработать("CoreLocation.CLError.Code.rawValue(CLError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6261(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLProximity.far()", { CLProximity.far } as @Sendable () -> CLProximity)
    } else {
        try обработать("CoreLocation.CLProximity.far()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLProximity.rawValue(CLProximity)", { $0.rawValue } as @Sendable (CLProximity) -> Int)
    } else {
        try обработать("CoreLocation.CLProximity.rawValue(CLProximity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6264(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLProximity.init(rawValue:Int)", { CLProximity(rawValue: $0) } as @Sendable (Int) -> CLProximity?)
    } else {
        try обработать("CoreLocation.CLProximity.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLProximity.rawValue(CLProximity)", { $0.rawValue } as @Sendable (CLProximity) -> Int)
    } else {
        try обработать("CoreLocation.CLProximity.rawValue(CLProximity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6267(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLRegionState.inside()", { CLRegionState.inside } as @Sendable () -> CLRegionState)
    } else {
        try обработать("CoreLocation.CLRegionState.inside()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLRegionState.rawValue(CLRegionState)", { $0.rawValue } as @Sendable (CLRegionState) -> Int)
    } else {
        try обработать("CoreLocation.CLRegionState.rawValue(CLRegionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6270(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLRegionState.init(rawValue:Int)", { CLRegionState(rawValue: $0) } as @Sendable (Int) -> CLRegionState?)
    } else {
        try обработать("CoreLocation.CLRegionState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreLocation.CLRegionState.rawValue(CLRegionState)", { $0.rawValue } as @Sendable (CLRegionState) -> Int)
    } else {
        try обработать("CoreLocation.CLRegionState.rawValue(CLRegionState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
