// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MapKit
import SwiftUI

@MainActor func примерMapKit(_ числа: inout [String: String]) {
    числа["MapKit.MKAddressFilter.Options.init(rawValue:UInt)"] = String(MKAddressFilter.Options.administrativeArea.rawValue as UInt)
    числа["MapKit.MKAddressRepresentations.ContextStyle.init(rawValue:Int)"] = String(MKAddressRepresentations.ContextStyle.automatic.rawValue as Int)
    числа["MapKit.MKAnnotationView.CollisionMode.init(rawValue:Int)"] = String(MKAnnotationView.CollisionMode.circle.rawValue as Int)
    числа["MapKit.MKAnnotationView.DragState.init(rawValue:UInt)"] = String(MKAnnotationView.DragState.canceling.rawValue as UInt)
    числа["MapKit.MKDirections.RoutePreference.init(rawValue:Int)"] = String(MKDirections.RoutePreference.any.rawValue as Int)
    числа["MapKit.MKDirectionsTransportType.init(rawValue:UInt)"] = String(MKDirectionsTransportType.any.rawValue as UInt)
    числа["MapKit.MKDistanceFormatter.DistanceUnitStyle.init(rawValue:UInt)"] = String(MKDistanceFormatter.DistanceUnitStyle.abbreviated.rawValue as UInt)
    числа["MapKit.MKDistanceFormatter.Units.init(rawValue:UInt)"] = String(MKDistanceFormatter.Units.imperial.rawValue as UInt)
    числа["MapKit.MKError.Code.init(rawValue:UInt)"] = String(MKError.Code.decodingFailed.rawValue as UInt)
    числа["MapKit.MKFeatureVisibility.init(rawValue:Int)"] = String(MKFeatureVisibility.adaptive.rawValue as Int)
    числа["MapKit.MKLocalSearch.ResultType.init(rawValue:UInt)"] = String(MKLocalSearch.ResultType.address.rawValue as UInt)
    числа["MapKit.MKLocalSearchCompleter.ResultType.init(rawValue:UInt)"] = String(MKLocalSearchCompleter.ResultType.address.rawValue as UInt)
    числа["MapKit.MKLocalSearchRegionPriority.init(rawValue:Int)"] = String(MKLocalSearchRegionPriority.required.rawValue as Int)
    числа["MapKit.MKLookAroundBadgePosition.init(rawValue:Int)"] = String(MKLookAroundBadgePosition.bottomTrailing.rawValue as Int)
    числа["MapKit.MKMapConfiguration.ElevationStyle.init(rawValue:Int)"] = String(MKMapConfiguration.ElevationStyle.flat.rawValue as Int)
    числа["MapKit.MKMapType.init(rawValue:UInt)"] = String(MKMapType.hybrid.rawValue as UInt)
    числа["MapKit.MKOverlayLevel.init(rawValue:Int)"] = String(MKOverlayLevel.aboveLabels.rawValue as Int)
    числа["MapKit.MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.init(rawValue:Int)"] = String(MKSelectionAccessory.MapItemDetailPresentationStyle.CalloutStyle.automatic.rawValue as Int)
    числа["MapKit.MKStandardMapConfiguration.EmphasisStyle.init(rawValue:Int)"] = String(MKStandardMapConfiguration.EmphasisStyle.muted.rawValue as Int)
    числа["MapKit.MKUserTrackingMode.init(rawValue:Int)"] = String(MKUserTrackingMode.follow.rawValue as Int)
    числа["MapKit.MapInteractionModes.init(rawValue:Int)"] = String(MapInteractionModes.all.rawValue as Int)
}
