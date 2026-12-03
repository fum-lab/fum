// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б318ffe5f9c49cca1187ddf89_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("CoreLocation.CLBeacon.init(coder:Foundation.NSCoder)", "CLBeacon?", "{ CLBeacon(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLBeacon?", { CLBeacon(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLBeacon?, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.major(CLBeacon)", "Foundation.NSNumber", "{ $0.major } as @MainActor @Sendable (CLBeacon) -> Foundation.NSNumber", { $0.major } as @MainActor @Sendable (CLBeacon) -> Foundation.NSNumber, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.minor(CLBeacon)", "Foundation.NSNumber", "{ $0.minor } as @MainActor @Sendable (CLBeacon) -> Foundation.NSNumber", { $0.minor } as @MainActor @Sendable (CLBeacon) -> Foundation.NSNumber, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.proximity(CLBeacon)", "CLProximity", "{ $0.proximity } as @MainActor @Sendable (CLBeacon) -> CLProximity", { $0.proximity } as @MainActor @Sendable (CLBeacon) -> CLProximity, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.rssi(CLBeacon)", "Int", "{ $0.rssi } as @MainActor @Sendable (CLBeacon) -> Int", { $0.rssi } as @MainActor @Sendable (CLBeacon) -> Int, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.timestamp(CLBeacon)", "Foundation.Date", "{ $0.timestamp } as @MainActor @Sendable (CLBeacon) -> Foundation.Date", { $0.timestamp } as @MainActor @Sendable (CLBeacon) -> Foundation.Date, главныйАктор: true)
        добавить("CoreLocation.CLBeacon.uuid(CLBeacon)", "Foundation.UUID", "{ $0.uuid } as @MainActor @Sendable (CLBeacon) -> Foundation.UUID", { $0.uuid } as @MainActor @Sendable (CLBeacon) -> Foundation.UUID, главныйАктор: true)
        добавить("CoreLocation.CLError.alternateRegion(CLError)", "CLRegion?", "{ $0.alternateRegion } as @MainActor @Sendable (CLError) -> CLRegion?", { $0.alternateRegion } as @MainActor @Sendable (CLError) -> CLRegion?, главныйАктор: true)
        добавить("CoreLocation.CLHeading.init(coder:Foundation.NSCoder)", "CLHeading?", "{ CLHeading(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLHeading?", { CLHeading(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLHeading?, главныйАктор: true)
        добавить("CoreLocation.CLHeading.timestamp(CLHeading)", "Foundation.Date", "{ $0.timestamp } as @MainActor @Sendable (CLHeading) -> Foundation.Date", { $0.timestamp } as @MainActor @Sendable (CLHeading) -> Foundation.Date, главныйАктор: true)
        добавить("CoreLocation.CLHeading.x(CLHeading)", "CLHeadingComponentValue", "{ $0.x } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue", { $0.x } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue, главныйАктор: true)
        добавить("CoreLocation.CLHeading.y(CLHeading)", "CLHeadingComponentValue", "{ $0.y } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue", { $0.y } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue, главныйАктор: true)
        добавить("CoreLocation.CLHeading.z(CLHeading)", "CLHeadingComponentValue", "{ $0.z } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue", { $0.z } as @MainActor @Sendable (CLHeading) -> CLHeadingComponentValue, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.allowsBackgroundLocationUpdates(CLLocationManager)", "Bool", "{ $0.allowsBackgroundLocationUpdates } as @MainActor @Sendable (CLLocationManager) -> Bool", { $0.allowsBackgroundLocationUpdates } as @MainActor @Sendable (CLLocationManager) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLLocationManager.allowsBackgroundLocationUpdates(CLLocationManager,Bool) set", "Void", "{ $0.allowsBackgroundLocationUpdates = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void", { $0.allowsBackgroundLocationUpdates = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.dismissHeadingCalibrationDisplay(CLLocationManager)", "Void", "{ $0.dismissHeadingCalibrationDisplay() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.dismissHeadingCalibrationDisplay() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.heading(CLLocationManager)", "CLHeading?", "{ $0.heading } as @MainActor @Sendable (CLLocationManager) -> CLHeading?", { $0.heading } as @MainActor @Sendable (CLLocationManager) -> CLHeading?, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.monitoredRegions(CLLocationManager)", "Set<CLRegion>", "{ $0.monitoredRegions } as @MainActor @Sendable (CLLocationManager) -> Set<CLRegion>", { $0.monitoredRegions } as @MainActor @Sendable (CLLocationManager) -> Set<CLRegion>, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.requestAlwaysAuthorization(CLLocationManager)", "Void", "{ $0.requestAlwaysAuthorization() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.requestAlwaysAuthorization() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.startMonitoringSignificantLocationChanges(CLLocationManager)", "Void", "{ $0.startMonitoringSignificantLocationChanges() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.startMonitoringSignificantLocationChanges() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.startMonitoringVisits(CLLocationManager)", "Void", "{ $0.startMonitoringVisits() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.startMonitoringVisits() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.startUpdatingHeading(CLLocationManager)", "Void", "{ $0.startUpdatingHeading() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.startUpdatingHeading() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.stopMonitoringSignificantLocationChanges(CLLocationManager)", "Void", "{ $0.stopMonitoringSignificantLocationChanges() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.stopMonitoringSignificantLocationChanges() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.stopMonitoringVisits(CLLocationManager)", "Void", "{ $0.stopMonitoringVisits() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.stopMonitoringVisits() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.init(uuid:Foundation.UUID)", "CLMonitor.BeaconIdentityCondition", "{ CLMonitor.BeaconIdentityCondition(uuid: $0) } as @Sendable (Foundation.UUID) -> CLMonitor.BeaconIdentityCondition", { CLMonitor.BeaconIdentityCondition(uuid: $0) } as @Sendable (Foundation.UUID) -> CLMonitor.BeaconIdentityCondition)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.init(uuid:Foundation.UUID,major:UInt16)", "CLMonitor.BeaconIdentityCondition", "{ CLMonitor.BeaconIdentityCondition(uuid: $0, major: $1) } as @Sendable (Foundation.UUID, UInt16) -> CLMonitor.BeaconIdentityCondition", { CLMonitor.BeaconIdentityCondition(uuid: $0, major: $1) } as @Sendable (Foundation.UUID, UInt16) -> CLMonitor.BeaconIdentityCondition)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.init(uuid:Foundation.UUID,major:UInt16,minor:UInt16)", "CLMonitor.BeaconIdentityCondition", "{ CLMonitor.BeaconIdentityCondition(uuid: $0, major: $1, minor: $2) } as @Sendable (Foundation.UUID, UInt16, UInt16) -> CLMonitor.BeaconIdentityCondition", { CLMonitor.BeaconIdentityCondition(uuid: $0, major: $1, minor: $2) } as @Sendable (Foundation.UUID, UInt16, UInt16) -> CLMonitor.BeaconIdentityCondition)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.major(CLMonitor.BeaconIdentityCondition)", "UInt16?", "{ $0.major } as @Sendable (CLMonitor.BeaconIdentityCondition) -> UInt16?", { $0.major } as @Sendable (CLMonitor.BeaconIdentityCondition) -> UInt16?)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.minor(CLMonitor.BeaconIdentityCondition)", "UInt16?", "{ $0.minor } as @Sendable (CLMonitor.BeaconIdentityCondition) -> UInt16?", { $0.minor } as @Sendable (CLMonitor.BeaconIdentityCondition) -> UInt16?)
        добавить("CoreLocation.CLMonitor.BeaconIdentityCondition.uuid(CLMonitor.BeaconIdentityCondition)", "Foundation.UUID", "{ $0.uuid } as @Sendable (CLMonitor.BeaconIdentityCondition) -> Foundation.UUID", { $0.uuid } as @Sendable (CLMonitor.BeaconIdentityCondition) -> Foundation.UUID)
        добавить("CoreLocation.CLMonitor.Event.accuracyLimited(CLMonitor.Event)", "Bool", "{ $0.accuracyLimited } as @Sendable (CLMonitor.Event) -> Bool", { $0.accuracyLimited } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.authorizationDenied(CLMonitor.Event)", "Bool", "{ $0.authorizationDenied } as @Sendable (CLMonitor.Event) -> Bool", { $0.authorizationDenied } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.authorizationDeniedGlobally(CLMonitor.Event)", "Bool", "{ $0.authorizationDeniedGlobally } as @Sendable (CLMonitor.Event) -> Bool", { $0.authorizationDeniedGlobally } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.authorizationRequestInProgress(CLMonitor.Event)", "Bool", "{ $0.authorizationRequestInProgress } as @Sendable (CLMonitor.Event) -> Bool", { $0.authorizationRequestInProgress } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.authorizationRestricted(CLMonitor.Event)", "Bool", "{ $0.authorizationRestricted } as @Sendable (CLMonitor.Event) -> Bool", { $0.authorizationRestricted } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.conditionLimitExceeded(CLMonitor.Event)", "Bool", "{ $0.conditionLimitExceeded } as @Sendable (CLMonitor.Event) -> Bool", { $0.conditionLimitExceeded } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.conditionUnsupported(CLMonitor.Event)", "Bool", "{ $0.conditionUnsupported } as @Sendable (CLMonitor.Event) -> Bool", { $0.conditionUnsupported } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.date(CLMonitor.Event)", "Foundation.Date", "{ $0.date } as @Sendable (CLMonitor.Event) -> Foundation.Date", { $0.date } as @Sendable (CLMonitor.Event) -> Foundation.Date)
        добавить("CoreLocation.CLMonitor.Event.identifier(CLMonitor.Event)", "String", "{ $0.identifier } as @Sendable (CLMonitor.Event) -> String", { $0.identifier } as @Sendable (CLMonitor.Event) -> String)
        добавить("CoreLocation.CLMonitor.Event.insufficientlyInUse(CLMonitor.Event)", "Bool", "{ $0.insufficientlyInUse } as @Sendable (CLMonitor.Event) -> Bool", { $0.insufficientlyInUse } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.persistenceUnavailable(CLMonitor.Event)", "Bool", "{ $0.persistenceUnavailable } as @Sendable (CLMonitor.Event) -> Bool", { $0.persistenceUnavailable } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Event.serviceSessionRequired(CLMonitor.Event)", "Bool", "{ $0.serviceSessionRequired } as @Sendable (CLMonitor.Event) -> Bool", { $0.serviceSessionRequired } as @Sendable (CLMonitor.Event) -> Bool)
        добавить("CoreLocation.CLMonitor.Events.makeAsyncIterator(CLMonitor.Events)", "CLMonitor.Events.Iterator", "{ $0.makeAsyncIterator() } as @MainActor @Sendable (CLMonitor.Events) -> CLMonitor.Events.Iterator", { $0.makeAsyncIterator() } as @MainActor @Sendable (CLMonitor.Events) -> CLMonitor.Events.Iterator, главныйАктор: true)
        добавить("CoreLocation.CLMonitor.Record.lastEvent(CLMonitor.Record)", "CLMonitor.Event", "{ $0.lastEvent } as @Sendable (CLMonitor.Record) -> CLMonitor.Event", { $0.lastEvent } as @Sendable (CLMonitor.Record) -> CLMonitor.Event)
        добавитьОжидание("CoreLocation.CLMonitor.init(String) async", "CLMonitor", "{ await CLMonitor($0) } as @Sendable (String) async -> CLMonitor", { await CLMonitor($0) } as @Sendable (String) async -> CLMonitor)
        добавить("CoreLocation.CLProximity.!=(CLProximity,CLProximity)", "Bool", "{ $0 != $1 } as @Sendable (CLProximity, CLProximity) -> Bool", { $0 != $1 } as @Sendable (CLProximity, CLProximity) -> Bool)
        добавить("CoreLocation.CLProximity.far()", "CLProximity", "{ CLProximity.far } as @Sendable () -> CLProximity", { CLProximity.far } as @Sendable () -> CLProximity)
        добавить("CoreLocation.CLProximity.hashValue(CLProximity)", "Int", "{ $0.hashValue } as @Sendable (CLProximity) -> Int", { $0.hashValue } as @Sendable (CLProximity) -> Int)
    }

    private mutating func часть48() {
        добавить("CoreLocation.CLProximity.immediate()", "CLProximity", "{ CLProximity.immediate } as @Sendable () -> CLProximity", { CLProximity.immediate } as @Sendable () -> CLProximity)
        добавить("CoreLocation.CLProximity.init(rawValue:Int)", "CLProximity?", "{ CLProximity(rawValue: $0) } as @Sendable (Int) -> CLProximity?", { CLProximity(rawValue: $0) } as @Sendable (Int) -> CLProximity?)
        добавить("CoreLocation.CLProximity.near()", "CLProximity", "{ CLProximity.near } as @Sendable () -> CLProximity", { CLProximity.near } as @Sendable () -> CLProximity)
        добавить("CoreLocation.CLProximity.unknown()", "CLProximity", "{ CLProximity.unknown } as @Sendable () -> CLProximity", { CLProximity.unknown } as @Sendable () -> CLProximity)
        добавить("CoreLocation.CLRegionState.!=(CLRegionState,CLRegionState)", "Bool", "{ $0 != $1 } as @Sendable (CLRegionState, CLRegionState) -> Bool", { $0 != $1 } as @Sendable (CLRegionState, CLRegionState) -> Bool)
        добавить("CoreLocation.CLRegionState.hashValue(CLRegionState)", "Int", "{ $0.hashValue } as @Sendable (CLRegionState) -> Int", { $0.hashValue } as @Sendable (CLRegionState) -> Int)
        добавить("CoreLocation.CLRegionState.init(rawValue:Int)", "CLRegionState?", "{ CLRegionState(rawValue: $0) } as @Sendable (Int) -> CLRegionState?", { CLRegionState(rawValue: $0) } as @Sendable (Int) -> CLRegionState?)
        добавить("CoreLocation.CLRegionState.inside()", "CLRegionState", "{ CLRegionState.inside } as @Sendable () -> CLRegionState", { CLRegionState.inside } as @Sendable () -> CLRegionState)
        добавить("CoreLocation.CLRegionState.outside()", "CLRegionState", "{ CLRegionState.outside } as @Sendable () -> CLRegionState", { CLRegionState.outside } as @Sendable () -> CLRegionState)
        добавить("CoreLocation.CLRegionState.unknown()", "CLRegionState", "{ CLRegionState.unknown } as @Sendable () -> CLRegionState", { CLRegionState.unknown } as @Sendable () -> CLRegionState)
        добавить("CoreLocation.CLVisit.arrivalDate(CLVisit)", "Foundation.Date", "{ $0.arrivalDate } as @MainActor @Sendable (CLVisit) -> Foundation.Date", { $0.arrivalDate } as @MainActor @Sendable (CLVisit) -> Foundation.Date, главныйАктор: true)
        добавить("CoreLocation.CLVisit.departureDate(CLVisit)", "Foundation.Date", "{ $0.departureDate } as @MainActor @Sendable (CLVisit) -> Foundation.Date", { $0.departureDate } as @MainActor @Sendable (CLVisit) -> Foundation.Date, главныйАктор: true)
        добавить("CoreLocation.CLVisit.init(coder:Foundation.NSCoder)", "CLVisit?", "{ CLVisit(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLVisit?", { CLVisit(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLVisit?, главныйАктор: true)
    }
}
#endif
