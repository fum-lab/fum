// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MapKit
import SwiftUI

@MainActor func примерMapKit(_ значения: inout [String: String]) {
    значения["MapKit.MKAddressFilter.Options.init(rawValue:UInt)"] = String(MKAddressFilter.Options.administrativeArea.rawValue as UInt)
    значения["MapKit.MKAddressRepresentations.ContextStyle.init(rawValue:Int)"] = String(MKAddressRepresentations.ContextStyle.automatic.rawValue as Int)
    значения["MapKit.MKAnnotationView.CollisionMode.init(rawValue:Int)"] = String(MKAnnotationView.CollisionMode.circle.rawValue as Int)
    значения["MapKit.MKAnnotationView.DragState.init(rawValue:UInt)"] = String(MKAnnotationView.DragState.canceling.rawValue as UInt)
    значения["MapKit.MKDirections.RoutePreference.init(rawValue:Int)"] = String(MKDirections.RoutePreference.any.rawValue as Int)
    значения["MapKit.MKDirectionsTransportType.init(rawValue:UInt)"] = String(MKDirectionsTransportType.any.rawValue as UInt)
    значения["MapKit.MKDistanceFormatter.DistanceUnitStyle.init(rawValue:UInt)"] = String(MKDistanceFormatter.DistanceUnitStyle.abbreviated.rawValue as UInt)
    значения["MapKit.MKDistanceFormatter.Units.init(rawValue:UInt)"] = String(MKDistanceFormatter.Units.imperial.rawValue as UInt)
    значения["MapKit.MKError.Code.init(rawValue:UInt)"] = String(MKError.Code.decodingFailed.rawValue as UInt)
    значения["MapKit.MKFeatureVisibility.init(rawValue:Int)"] = String(MKFeatureVisibility.adaptive.rawValue as Int)
    значения["MapKit.MKLocalSearch.ResultType.init(rawValue:UInt)"] = String(MKLocalSearch.ResultType.address.rawValue as UInt)
    значения["MapKit.MKLocalSearchCompleter.ResultType.init(rawValue:UInt)"] = String(MKLocalSearchCompleter.ResultType.address.rawValue as UInt)
    значения["MapKit.MKLocalSearchRegionPriority.init(rawValue:Int)"] = String(MKLocalSearchRegionPriority.required.rawValue as Int)
    значения["MapKit.MKLookAroundBadgePosition.init(rawValue:Int)"] = String(MKLookAroundBadgePosition.bottomTrailing.rawValue as Int)
    значения["MapKit.MKMapConfiguration.ElevationStyle.init(rawValue:Int)"] = String(MKMapConfiguration.ElevationStyle.flat.rawValue as Int)
    значения["MapKit.MKMapItem.Identifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in MKMapItem.Identifier(rawValue: n)?.rawValue }
    значения["MapKit.MKMapType.init(rawValue:UInt)"] = String(MKMapType.hybrid.rawValue as UInt)
    значения["MapKit.MKOverlayLevel.init(rawValue:Int)"] = String(MKOverlayLevel.aboveLabels.rawValue as Int)
    значения["MapKit.MKPointOfInterestCategory.init(rawValue:String)"] = String(MKPointOfInterestCategory.airport.rawValue as String)
    значения["MapKit.MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.init(rawValue:Int)"] = String(MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.automatic.rawValue as Int)
    значения["MapKit.MKStandardMapConfiguration.EmphasisStyle.init(rawValue:Int)"] = String(MKStandardMapConfiguration.EmphasisStyle.muted.rawValue as Int)
    значения["MapKit.MKUserTrackingMode.init(rawValue:Int)"] = String(MKUserTrackingMode.follow.rawValue as Int)
    значения["MapKit.MapInteractionModes.init(rawValue:Int)"] = String(MapInteractionModes.all.rawValue as Int)
}
