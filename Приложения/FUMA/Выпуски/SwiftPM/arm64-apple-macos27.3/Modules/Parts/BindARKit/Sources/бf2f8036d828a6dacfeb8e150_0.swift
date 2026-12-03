// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf2f8036d828a6dacfeb8e150_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("ARKit.ARKitCoordinateSpace.Correction.!=(ARKitCoordinateSpace.Correction,ARKitCoordinateSpace.Correction)", "Bool", "{ $0 != $1 } as @Sendable (ARKitCoordinateSpace.Correction, ARKitCoordinateSpace.Correction) -> Bool", { $0 != $1 } as @Sendable (ARKitCoordinateSpace.Correction, ARKitCoordinateSpace.Correction) -> Bool)
        добавить("ARKit.ARKitCoordinateSpace.Correction.==(ARKitCoordinateSpace.Correction,ARKitCoordinateSpace.Correction)", "Bool", "{ $0 == $1 } as @Sendable (ARKitCoordinateSpace.Correction, ARKitCoordinateSpace.Correction) -> Bool", { $0 == $1 } as @Sendable (ARKitCoordinateSpace.Correction, ARKitCoordinateSpace.Correction) -> Bool)
        добавить("ARKit.ARKitCoordinateSpace.Correction.description(ARKitCoordinateSpace.Correction)", "String", "{ $0.description } as @Sendable (ARKitCoordinateSpace.Correction) -> String", { $0.description } as @Sendable (ARKitCoordinateSpace.Correction) -> String)
        добавить("ARKit.ARKitCoordinateSpace.Correction.hashValue(ARKitCoordinateSpace.Correction)", "Int", "{ $0.hashValue } as @Sendable (ARKitCoordinateSpace.Correction) -> Int", { $0.hashValue } as @Sendable (ARKitCoordinateSpace.Correction) -> Int)
        добавить("ARKit.ARKitCoordinateSpace.Correction.none()", "ARKitCoordinateSpace.Correction", "{ ARKitCoordinateSpace.Correction.none } as @Sendable () -> ARKitCoordinateSpace.Correction", { ARKitCoordinateSpace.Correction.none } as @Sendable () -> ARKitCoordinateSpace.Correction)
        добавить("ARKit.ARKitCoordinateSpace.Correction.rendered()", "ARKitCoordinateSpace.Correction", "{ ARKitCoordinateSpace.Correction.rendered } as @Sendable () -> ARKitCoordinateSpace.Correction", { ARKitCoordinateSpace.Correction.rendered } as @Sendable () -> ARKitCoordinateSpace.Correction)
        добавить("ARKit.ARKitSession.AuthorizationType.!=(ARKitSession.AuthorizationType,ARKitSession.AuthorizationType)", "Bool", "{ $0 != $1 } as @Sendable (ARKitSession.AuthorizationType, ARKitSession.AuthorizationType) -> Bool", { $0 != $1 } as @Sendable (ARKitSession.AuthorizationType, ARKitSession.AuthorizationType) -> Bool)
        добавить("ARKit.ARKitSession.AuthorizationType.==(ARKitSession.AuthorizationType,ARKitSession.AuthorizationType)", "Bool", "{ $0 == $1 } as @Sendable (ARKitSession.AuthorizationType, ARKitSession.AuthorizationType) -> Bool", { $0 == $1 } as @Sendable (ARKitSession.AuthorizationType, ARKitSession.AuthorizationType) -> Bool)
        добавить("ARKit.ARKitSession.AuthorizationType.accessoryTracking()", "ARKitSession.AuthorizationType", "{ ARKitSession.AuthorizationType.accessoryTracking } as @Sendable () -> ARKitSession.AuthorizationType", { ARKitSession.AuthorizationType.accessoryTracking } as @Sendable () -> ARKitSession.AuthorizationType)
        добавить("ARKit.ARKitSession.AuthorizationType.cameraAccess()", "ARKitSession.AuthorizationType", "{ ARKitSession.AuthorizationType.cameraAccess } as @Sendable () -> ARKitSession.AuthorizationType", { ARKitSession.AuthorizationType.cameraAccess } as @Sendable () -> ARKitSession.AuthorizationType)
        добавить("ARKit.ARKitSession.AuthorizationType.description(ARKitSession.AuthorizationType)", "String", "{ $0.description } as @Sendable (ARKitSession.AuthorizationType) -> String", { $0.description } as @Sendable (ARKitSession.AuthorizationType) -> String)
        добавить("ARKit.ARKitSession.AuthorizationType.handTracking()", "ARKitSession.AuthorizationType", "{ ARKitSession.AuthorizationType.handTracking } as @Sendable () -> ARKitSession.AuthorizationType", { ARKitSession.AuthorizationType.handTracking } as @Sendable () -> ARKitSession.AuthorizationType)
        добавить("ARKit.ARKitSession.AuthorizationType.hashValue(ARKitSession.AuthorizationType)", "Int", "{ $0.hashValue } as @Sendable (ARKitSession.AuthorizationType) -> Int", { $0.hashValue } as @Sendable (ARKitSession.AuthorizationType) -> Int)
        добавить("ARKit.ARKitSession.AuthorizationType.worldSensing()", "ARKitSession.AuthorizationType", "{ ARKitSession.AuthorizationType.worldSensing } as @Sendable () -> ARKitSession.AuthorizationType", { ARKitSession.AuthorizationType.worldSensing } as @Sendable () -> ARKitSession.AuthorizationType)
        добавить("ARKit.ARKitSession.Error.Code.!=(ARKitSession.Error.Code,ARKitSession.Error.Code)", "Bool", "{ $0 != $1 } as @Sendable (ARKitSession.Error.Code, ARKitSession.Error.Code) -> Bool", { $0 != $1 } as @Sendable (ARKitSession.Error.Code, ARKitSession.Error.Code) -> Bool)
        добавить("ARKit.ARKitSession.Error.Code.==(ARKitSession.Error.Code,ARKitSession.Error.Code)", "Bool", "{ $0 == $1 } as @Sendable (ARKitSession.Error.Code, ARKitSession.Error.Code) -> Bool", { $0 == $1 } as @Sendable (ARKitSession.Error.Code, ARKitSession.Error.Code) -> Bool)
        добавить("ARKit.ARKitSession.Error.Code.dataProviderFailedToRun()", "ARKitSession.Error.Code", "{ ARKitSession.Error.Code.dataProviderFailedToRun } as @Sendable () -> ARKitSession.Error.Code", { ARKitSession.Error.Code.dataProviderFailedToRun } as @Sendable () -> ARKitSession.Error.Code)
        добавить("ARKit.ARKitSession.Error.Code.description(ARKitSession.Error.Code)", "String", "{ $0.description } as @Sendable (ARKitSession.Error.Code) -> String", { $0.description } as @Sendable (ARKitSession.Error.Code) -> String)
        добавить("ARKit.ARKitSession.Error.Code.hashValue(ARKitSession.Error.Code)", "Int", "{ $0.hashValue } as @Sendable (ARKitSession.Error.Code) -> Int", { $0.hashValue } as @Sendable (ARKitSession.Error.Code) -> Int)
        добавить("ARKit.ARKitSession.Error.code(ARKitSession.Error)", "ARKitSession.Error.Code", "{ $0.code } as @Sendable (ARKitSession.Error) -> ARKitSession.Error.Code", { $0.code } as @Sendable (ARKitSession.Error) -> ARKitSession.Error.Code)
        добавить("ARKit.ARKitSession.Error.description(ARKitSession.Error)", "String", "{ $0.description } as @Sendable (ARKitSession.Error) -> String", { $0.description } as @Sendable (ARKitSession.Error) -> String)
        добавить("ARKit.ARKitSession.Error.errorDescription(ARKitSession.Error)", "String?", "{ $0.errorDescription } as @Sendable (ARKitSession.Error) -> String?", { $0.errorDescription } as @Sendable (ARKitSession.Error) -> String?)
        добавить("ARKit.ARKitSession.Error.failureReason(ARKitSession.Error)", "String?", "{ $0.failureReason } as @Sendable (ARKitSession.Error) -> String?", { $0.failureReason } as @Sendable (ARKitSession.Error) -> String?)
        добавить("ARKit.ARKitSession.Error.helpAnchor(ARKitSession.Error)", "String?", "{ $0.helpAnchor } as @Sendable (ARKitSession.Error) -> String?", { $0.helpAnchor } as @Sendable (ARKitSession.Error) -> String?)
        добавить("ARKit.ARKitSession.Error.localizedDescription(ARKitSession.Error)", "String", "{ $0.localizedDescription } as @Sendable (ARKitSession.Error) -> String", { $0.localizedDescription } as @Sendable (ARKitSession.Error) -> String)
        добавить("ARKit.ARKitSession.Error.recoverySuggestion(ARKitSession.Error)", "String?", "{ $0.recoverySuggestion } as @Sendable (ARKitSession.Error) -> String?", { $0.recoverySuggestion } as @Sendable (ARKitSession.Error) -> String?)
        добавить("ARKit.ARKitSession.Event.description(ARKitSession.Event)", "String", "{ $0.description } as @Sendable (ARKitSession.Event) -> String", { $0.description } as @Sendable (ARKitSession.Event) -> String)
        добавить("ARKit.ARKitSession.Events.makeAsyncIterator(ARKitSession.Events)", "ARKitSession.Events.Iterator", "{ $0.makeAsyncIterator() } as @MainActor @Sendable (ARKitSession.Events) -> ARKitSession.Events.Iterator", { $0.makeAsyncIterator() } as @MainActor @Sendable (ARKitSession.Events) -> ARKitSession.Events.Iterator, главныйАктор: true)
        добавить("ARKit.ARKitSession.description(ARKitSession)", "String", "{ $0.description } as @Sendable (ARKitSession) -> String", { $0.description } as @Sendable (ARKitSession) -> String)
        добавить("ARKit.ARKitSession.events(ARKitSession)", "ARKitSession.Events", "{ $0.events } as @MainActor @Sendable (ARKitSession) -> ARKitSession.Events", { $0.events } as @MainActor @Sendable (ARKitSession) -> ARKitSession.Events, главныйАктор: true)
        добавить("ARKit.ARKitSession.stop(ARKitSession)", "Void", "{ $0.stop() } as @Sendable (ARKitSession) -> Void", { $0.stop() } as @Sendable (ARKitSession) -> Void)
        добавить("ARKit.DataProviderState.!=(DataProviderState,DataProviderState)", "Bool", "{ $0 != $1 } as @Sendable (DataProviderState, DataProviderState) -> Bool", { $0 != $1 } as @Sendable (DataProviderState, DataProviderState) -> Bool)
        добавить("ARKit.DataProviderState.==(DataProviderState,DataProviderState)", "Bool", "{ $0 == $1 } as @Sendable (DataProviderState, DataProviderState) -> Bool", { $0 == $1 } as @Sendable (DataProviderState, DataProviderState) -> Bool)
        добавить("ARKit.DataProviderState.description(DataProviderState)", "String", "{ $0.description } as @Sendable (DataProviderState) -> String", { $0.description } as @Sendable (DataProviderState) -> String)
        добавить("ARKit.DataProviderState.hashValue(DataProviderState)", "Int", "{ $0.hashValue } as @Sendable (DataProviderState) -> Int", { $0.hashValue } as @Sendable (DataProviderState) -> Int)
        добавить("ARKit.DataProviderState.initialized()", "DataProviderState", "{ DataProviderState.initialized } as @Sendable () -> DataProviderState", { DataProviderState.initialized } as @Sendable () -> DataProviderState)
        добавить("ARKit.DataProviderState.paused()", "DataProviderState", "{ DataProviderState.paused } as @Sendable () -> DataProviderState", { DataProviderState.paused } as @Sendable () -> DataProviderState)
        добавить("ARKit.DataProviderState.running()", "DataProviderState", "{ DataProviderState.running } as @Sendable () -> DataProviderState", { DataProviderState.running } as @Sendable () -> DataProviderState)
        добавить("ARKit.DataProviderState.stopped()", "DataProviderState", "{ DataProviderState.stopped } as @Sendable () -> DataProviderState", { DataProviderState.stopped } as @Sendable () -> DataProviderState)
        добавить("ARKit.DeviceAnchor.TrackingState.!=(DeviceAnchor.TrackingState,DeviceAnchor.TrackingState)", "Bool", "{ $0 != $1 } as @Sendable (DeviceAnchor.TrackingState, DeviceAnchor.TrackingState) -> Bool", { $0 != $1 } as @Sendable (DeviceAnchor.TrackingState, DeviceAnchor.TrackingState) -> Bool)
        добавить("ARKit.DeviceAnchor.TrackingState.==(DeviceAnchor.TrackingState,DeviceAnchor.TrackingState)", "Bool", "{ $0 == $1 } as @Sendable (DeviceAnchor.TrackingState, DeviceAnchor.TrackingState) -> Bool", { $0 == $1 } as @Sendable (DeviceAnchor.TrackingState, DeviceAnchor.TrackingState) -> Bool)
        добавить("ARKit.DeviceAnchor.TrackingState.description(DeviceAnchor.TrackingState)", "String", "{ $0.description } as @Sendable (DeviceAnchor.TrackingState) -> String", { $0.description } as @Sendable (DeviceAnchor.TrackingState) -> String)
        добавить("ARKit.DeviceAnchor.TrackingState.hashValue(DeviceAnchor.TrackingState)", "Int", "{ $0.hashValue } as @Sendable (DeviceAnchor.TrackingState) -> Int", { $0.hashValue } as @Sendable (DeviceAnchor.TrackingState) -> Int)
        добавить("ARKit.DeviceAnchor.TrackingState.orientationTracked()", "DeviceAnchor.TrackingState", "{ DeviceAnchor.TrackingState.orientationTracked } as @Sendable () -> DeviceAnchor.TrackingState", { DeviceAnchor.TrackingState.orientationTracked } as @Sendable () -> DeviceAnchor.TrackingState)
        добавить("ARKit.DeviceAnchor.TrackingState.tracked()", "DeviceAnchor.TrackingState", "{ DeviceAnchor.TrackingState.tracked } as @Sendable () -> DeviceAnchor.TrackingState", { DeviceAnchor.TrackingState.tracked } as @Sendable () -> DeviceAnchor.TrackingState)
        добавить("ARKit.DeviceAnchor.TrackingState.untracked()", "DeviceAnchor.TrackingState", "{ DeviceAnchor.TrackingState.untracked } as @Sendable () -> DeviceAnchor.TrackingState", { DeviceAnchor.TrackingState.untracked } as @Sendable () -> DeviceAnchor.TrackingState)
        добавить("ARKit.DeviceAnchor.coordinateSpace(DeviceAnchor,ARKitCoordinateSpace.Correction)", "ARKitCoordinateSpace", "{ $0.coordinateSpace(correction: $1) } as @MainActor @Sendable (DeviceAnchor, ARKitCoordinateSpace.Correction) -> ARKitCoordinateSpace", { $0.coordinateSpace(correction: $1) } as @MainActor @Sendable (DeviceAnchor, ARKitCoordinateSpace.Correction) -> ARKitCoordinateSpace, главныйАктор: true)
        добавить("ARKit.DeviceAnchor.description(DeviceAnchor)", "String", "{ $0.description } as @Sendable (DeviceAnchor) -> String", { $0.description } as @Sendable (DeviceAnchor) -> String)
    }

    private mutating func часть48() {
        добавить("ARKit.DeviceAnchor.id(DeviceAnchor)", "Foundation.UUID", "{ $0.id } as @Sendable (DeviceAnchor) -> Foundation.UUID", { $0.id } as @Sendable (DeviceAnchor) -> Foundation.UUID)
        добавить("ARKit.DeviceAnchor.isTracked(DeviceAnchor)", "Bool", "{ $0.isTracked } as @Sendable (DeviceAnchor) -> Bool", { $0.isTracked } as @Sendable (DeviceAnchor) -> Bool)
        добавить("ARKit.DeviceAnchor.trackingState(DeviceAnchor)", "DeviceAnchor.TrackingState", "{ $0.trackingState } as @Sendable (DeviceAnchor) -> DeviceAnchor.TrackingState", { $0.trackingState } as @Sendable (DeviceAnchor) -> DeviceAnchor.TrackingState)
        добавить("ARKit.WorldTrackingProvider.description(WorldTrackingProvider)", "String", "{ $0.description } as @Sendable (WorldTrackingProvider) -> String", { $0.description } as @Sendable (WorldTrackingProvider) -> String)
        добавить("ARKit.WorldTrackingProvider.init()", "WorldTrackingProvider", "{ WorldTrackingProvider() } as @Sendable () -> WorldTrackingProvider", { WorldTrackingProvider() } as @Sendable () -> WorldTrackingProvider)
        добавить("ARKit.WorldTrackingProvider.isSupported()", "Bool", "{ WorldTrackingProvider.isSupported } as @Sendable () -> Bool", { WorldTrackingProvider.isSupported } as @Sendable () -> Bool)
        добавить("ARKit.WorldTrackingProvider.requiredAuthorizations()", "[ARKitSession.AuthorizationType]", "{ WorldTrackingProvider.requiredAuthorizations } as @Sendable () -> [ARKitSession.AuthorizationType]", { WorldTrackingProvider.requiredAuthorizations } as @Sendable () -> [ARKitSession.AuthorizationType])
        добавить("ARKit.WorldTrackingProvider.state(WorldTrackingProvider)", "DataProviderState", "{ $0.state } as @Sendable (WorldTrackingProvider) -> DataProviderState", { $0.state } as @Sendable (WorldTrackingProvider) -> DataProviderState)
    }
}
#endif
