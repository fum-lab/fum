// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MapKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMapKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MapKit.MKAddressFilter.Options.rawValue(MKAddressFilter.Options)", "UInt", "{ $0.rawValue } as @Sendable (MKAddressFilter.Options) -> UInt", { $0.rawValue } as @Sendable (MKAddressFilter.Options) -> UInt)
        добавить("MapKit.MKAddressRepresentations.ContextStyle.rawValue(MKAddressRepresentations.ContextStyle)", "Int", "{ $0.rawValue } as @Sendable (MKAddressRepresentations.ContextStyle) -> Int", { $0.rawValue } as @Sendable (MKAddressRepresentations.ContextStyle) -> Int)
        добавить("MapKit.MKAnnotationView.CollisionMode.rawValue(MKAnnotationView.CollisionMode)", "Int", "{ $0.rawValue } as @Sendable (MKAnnotationView.CollisionMode) -> Int", { $0.rawValue } as @Sendable (MKAnnotationView.CollisionMode) -> Int)
        добавить("MapKit.MKAnnotationView.DragState.rawValue(MKAnnotationView.DragState)", "UInt", "{ $0.rawValue } as @Sendable (MKAnnotationView.DragState) -> UInt", { $0.rawValue } as @Sendable (MKAnnotationView.DragState) -> UInt)
        добавить("MapKit.MKDirections.RoutePreference.rawValue(MKDirections.RoutePreference)", "Int", "{ $0.rawValue } as @Sendable (MKDirections.RoutePreference) -> Int", { $0.rawValue } as @Sendable (MKDirections.RoutePreference) -> Int)
        добавить("MapKit.MKDirectionsTransportType.rawValue(MKDirectionsTransportType)", "UInt", "{ $0.rawValue } as @Sendable (MKDirectionsTransportType) -> UInt", { $0.rawValue } as @Sendable (MKDirectionsTransportType) -> UInt)
        добавить("MapKit.MKDistanceFormatter.DistanceUnitStyle.rawValue(MKDistanceFormatter.DistanceUnitStyle)", "UInt", "{ $0.rawValue } as @Sendable (MKDistanceFormatter.DistanceUnitStyle) -> UInt", { $0.rawValue } as @Sendable (MKDistanceFormatter.DistanceUnitStyle) -> UInt)
        добавить("MapKit.MKDistanceFormatter.Units.rawValue(MKDistanceFormatter.Units)", "UInt", "{ $0.rawValue } as @Sendable (MKDistanceFormatter.Units) -> UInt", { $0.rawValue } as @Sendable (MKDistanceFormatter.Units) -> UInt)
        добавить("MapKit.MKError.Code.rawValue(MKError.Code)", "UInt", "{ $0.rawValue } as @Sendable (MKError.Code) -> UInt", { $0.rawValue } as @Sendable (MKError.Code) -> UInt)
        добавить("MapKit.MKFeatureVisibility.rawValue(MKFeatureVisibility)", "Int", "{ $0.rawValue } as @Sendable (MKFeatureVisibility) -> Int", { $0.rawValue } as @Sendable (MKFeatureVisibility) -> Int)
        добавить("MapKit.MKLocalSearch.ResultType.rawValue(MKLocalSearch.ResultType)", "UInt", "{ $0.rawValue } as @Sendable (MKLocalSearch.ResultType) -> UInt", { $0.rawValue } as @Sendable (MKLocalSearch.ResultType) -> UInt)
        добавить("MapKit.MKLocalSearchCompleter.ResultType.rawValue(MKLocalSearchCompleter.ResultType)", "UInt", "{ $0.rawValue } as @Sendable (MKLocalSearchCompleter.ResultType) -> UInt", { $0.rawValue } as @Sendable (MKLocalSearchCompleter.ResultType) -> UInt)
        добавить("MapKit.MKLocalSearchRegionPriority.rawValue(MKLocalSearchRegionPriority)", "Int", "{ $0.rawValue } as @Sendable (MKLocalSearchRegionPriority) -> Int", { $0.rawValue } as @Sendable (MKLocalSearchRegionPriority) -> Int)
        добавить("MapKit.MKLookAroundBadgePosition.rawValue(MKLookAroundBadgePosition)", "Int", "{ $0.rawValue } as @Sendable (MKLookAroundBadgePosition) -> Int", { $0.rawValue } as @Sendable (MKLookAroundBadgePosition) -> Int)
        добавить("MapKit.MKMapConfiguration.ElevationStyle.rawValue(MKMapConfiguration.ElevationStyle)", "Int", "{ $0.rawValue } as @Sendable (MKMapConfiguration.ElevationStyle) -> Int", { $0.rawValue } as @Sendable (MKMapConfiguration.ElevationStyle) -> Int)
        добавить("MapKit.MKMapType.rawValue(MKMapType)", "UInt", "{ $0.rawValue } as @Sendable (MKMapType) -> UInt", { $0.rawValue } as @Sendable (MKMapType) -> UInt)
        добавить("MapKit.MKOverlayLevel.rawValue(MKOverlayLevel)", "Int", "{ $0.rawValue } as @Sendable (MKOverlayLevel) -> Int", { $0.rawValue } as @Sendable (MKOverlayLevel) -> Int)
        добавить("MapKit.MKPointOfInterestCategory.rawValue(MKPointOfInterestCategory)", "String", "{ $0.rawValue } as @Sendable (MKPointOfInterestCategory) -> String", { $0.rawValue } as @Sendable (MKPointOfInterestCategory) -> String)
        добавить("MapKit.MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.rawValue(MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle)", "Int", "{ $0.rawValue } as @Sendable (MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle) -> Int", { $0.rawValue } as @Sendable (MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle) -> Int)
        добавить("MapKit.MKStandardMapConfiguration.EmphasisStyle.rawValue(MKStandardMapConfiguration.EmphasisStyle)", "Int", "{ $0.rawValue } as @Sendable (MKStandardMapConfiguration.EmphasisStyle) -> Int", { $0.rawValue } as @Sendable (MKStandardMapConfiguration.EmphasisStyle) -> Int)
        добавить("MapKit.MKUserTrackingMode.rawValue(MKUserTrackingMode)", "Int", "{ $0.rawValue } as @Sendable (MKUserTrackingMode) -> Int", { $0.rawValue } as @Sendable (MKUserTrackingMode) -> Int)
    }
}
#endif
