// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MapKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9bfe577c495e4ae86a56417d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKAnnotationView.leftCalloutOffset(MKAnnotationView)", "CGPoint", "{ $0.leftCalloutOffset } as @MainActor @Sendable (MKAnnotationView) -> CGPoint", { $0.leftCalloutOffset } as @MainActor @Sendable (MKAnnotationView) -> CGPoint, главныйАктор: true)
        добавитьИзменение("MapKit.MKAnnotationView.leftCalloutOffset(MKAnnotationView,CGPoint) set", "Void", "{ $0.leftCalloutOffset = $1 } as @MainActor @Sendable (inout MKAnnotationView, CGPoint) -> Void", { $0.leftCalloutOffset = $1 } as @MainActor @Sendable (inout MKAnnotationView, CGPoint) -> Void, главныйАктор: true)
        добавить("MapKit.MKAnnotationView.rightCalloutOffset(MKAnnotationView)", "CGPoint", "{ $0.rightCalloutOffset } as @MainActor @Sendable (MKAnnotationView) -> CGPoint", { $0.rightCalloutOffset } as @MainActor @Sendable (MKAnnotationView) -> CGPoint, главныйАктор: true)
        добавитьИзменение("MapKit.MKAnnotationView.rightCalloutOffset(MKAnnotationView,CGPoint) set", "Void", "{ $0.rightCalloutOffset = $1 } as @MainActor @Sendable (inout MKAnnotationView, CGPoint) -> Void", { $0.rightCalloutOffset = $1 } as @MainActor @Sendable (inout MKAnnotationView, CGPoint) -> Void, главныйАктор: true)
        добавить("MapKit.MKMapSnapshotter.Options.size(MKMapSnapshotter.Options)", "Foundation.NSSize", "{ $0.size } as @MainActor @Sendable (MKMapSnapshotter.Options) -> Foundation.NSSize", { $0.size } as @MainActor @Sendable (MKMapSnapshotter.Options) -> Foundation.NSSize, главныйАктор: true)
        добавитьИзменение("MapKit.MKMapSnapshotter.Options.size(MKMapSnapshotter.Options,Foundation.NSSize) set", "Void", "{ $0.size = $1 } as @MainActor @Sendable (inout MKMapSnapshotter.Options, Foundation.NSSize) -> Void", { $0.size = $1 } as @MainActor @Sendable (inout MKMapSnapshotter.Options, Foundation.NSSize) -> Void, главныйАктор: true)
        добавить("MapKit.MKMapView.showsPitchControl(MKMapView)", "Bool", "{ $0.showsPitchControl } as @MainActor @Sendable (MKMapView) -> Bool", { $0.showsPitchControl } as @MainActor @Sendable (MKMapView) -> Bool, главныйАктор: true)
        добавитьИзменение("MapKit.MKMapView.showsPitchControl(MKMapView,Bool) set", "Void", "{ $0.showsPitchControl = $1 } as @MainActor @Sendable (inout MKMapView, Bool) -> Void", { $0.showsPitchControl = $1 } as @MainActor @Sendable (inout MKMapView, Bool) -> Void, главныйАктор: true)
        добавить("MapKit.MKMapView.showsZoomControls(MKMapView)", "Bool", "{ $0.showsZoomControls } as @MainActor @Sendable (MKMapView) -> Bool", { $0.showsZoomControls } as @MainActor @Sendable (MKMapView) -> Bool, главныйАктор: true)
        добавитьИзменение("MapKit.MKMapView.showsZoomControls(MKMapView,Bool) set", "Void", "{ $0.showsZoomControls = $1 } as @MainActor @Sendable (inout MKMapView, Bool) -> Void", { $0.showsZoomControls = $1 } as @MainActor @Sendable (inout MKMapView, Bool) -> Void, главныйАктор: true)
        добавить("MapKit.MKPitchControl.init(mapView:MKMapView?)", "MKPitchControl", "{ MKPitchControl(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKPitchControl", { MKPitchControl(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKPitchControl, главныйАктор: true)
        добавить("MapKit.MKPitchControl.mapView(MKPitchControl)", "MKMapView?", "{ $0.mapView } as @MainActor @Sendable (MKPitchControl) -> MKMapView?", { $0.mapView } as @MainActor @Sendable (MKPitchControl) -> MKMapView?, главныйАктор: true)
        добавитьИзменение("MapKit.MKPitchControl.mapView(MKPitchControl,MKMapView?) set", "Void", "{ $0.mapView = $1 } as @MainActor @Sendable (inout MKPitchControl, MKMapView?) -> Void", { $0.mapView = $1 } as @MainActor @Sendable (inout MKPitchControl, MKMapView?) -> Void, главныйАктор: true)
        добавить("MapKit.MKZoomControl.init(mapView:MKMapView?)", "MKZoomControl", "{ MKZoomControl(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKZoomControl", { MKZoomControl(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKZoomControl, главныйАктор: true)
        добавить("MapKit.MKZoomControl.mapView(MKZoomControl)", "MKMapView?", "{ $0.mapView } as @MainActor @Sendable (MKZoomControl) -> MKMapView?", { $0.mapView } as @MainActor @Sendable (MKZoomControl) -> MKMapView?, главныйАктор: true)
        добавитьИзменение("MapKit.MKZoomControl.mapView(MKZoomControl,MKMapView?) set", "Void", "{ $0.mapView = $1 } as @MainActor @Sendable (inout MKZoomControl, MKMapView?) -> Void", { $0.mapView = $1 } as @MainActor @Sendable (inout MKZoomControl, MKMapView?) -> Void, главныйАктор: true)
    }
}
#endif
