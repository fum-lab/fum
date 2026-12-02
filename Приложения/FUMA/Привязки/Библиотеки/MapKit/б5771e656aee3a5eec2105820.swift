// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MapKit

extension КаталогAPI {
    mutating func б5771e656aee3a5eec2105820() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKMapSnapshotter.Options.size(MKMapSnapshotter.Options)", "CGSize", "{ $0.size } as @MainActor @Sendable (MKMapSnapshotter.Options) -> CGSize", { $0.size } as @MainActor @Sendable (MKMapSnapshotter.Options) -> CGSize, главныйАктор: true)
        добавитьИзменение("MapKit.MKMapSnapshotter.Options.size(MKMapSnapshotter.Options,CGSize) set", "Void", "{ $0.size = $1 } as @MainActor @Sendable (inout MKMapSnapshotter.Options, CGSize) -> Void", { $0.size = $1 } as @MainActor @Sendable (inout MKMapSnapshotter.Options, CGSize) -> Void, главныйАктор: true)
        добавить("MapKit.MKScaleView.Alignment.!=(MKScaleView.Alignment,MKScaleView.Alignment)", "Bool", "{ $0 != $1 } as @Sendable (MKScaleView.Alignment, MKScaleView.Alignment) -> Bool", { $0 != $1 } as @Sendable (MKScaleView.Alignment, MKScaleView.Alignment) -> Bool)
        добавить("MapKit.MKScaleView.Alignment.center()", "MKScaleView.Alignment", "{ MKScaleView.Alignment.center } as @Sendable () -> MKScaleView.Alignment", { MKScaleView.Alignment.center } as @Sendable () -> MKScaleView.Alignment)
        добавить("MapKit.MKScaleView.Alignment.hashValue(MKScaleView.Alignment)", "Int", "{ $0.hashValue } as @Sendable (MKScaleView.Alignment) -> Int", { $0.hashValue } as @Sendable (MKScaleView.Alignment) -> Int)
        добавить("MapKit.MKScaleView.Alignment.init(rawValue:Int)", "MKScaleView.Alignment?", "{ MKScaleView.Alignment(rawValue: $0) } as @Sendable (Int) -> MKScaleView.Alignment?", { MKScaleView.Alignment(rawValue: $0) } as @Sendable (Int) -> MKScaleView.Alignment?)
        добавить("MapKit.MKScaleView.Alignment.leading()", "MKScaleView.Alignment", "{ MKScaleView.Alignment.leading } as @Sendable () -> MKScaleView.Alignment", { MKScaleView.Alignment.leading } as @Sendable () -> MKScaleView.Alignment)
        добавить("MapKit.MKScaleView.Alignment.trailing()", "MKScaleView.Alignment", "{ MKScaleView.Alignment.trailing } as @Sendable () -> MKScaleView.Alignment", { MKScaleView.Alignment.trailing } as @Sendable () -> MKScaleView.Alignment)
        добавить("MapKit.MKScaleView.init(mapView:MKMapView?)", "MKScaleView", "{ MKScaleView(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKScaleView", { MKScaleView(mapView: $0) } as @MainActor @Sendable (MKMapView?) -> MKScaleView, главныйАктор: true)
        добавить("MapKit.MKScaleView.legendAlignment(MKScaleView)", "MKScaleView.Alignment", "{ $0.legendAlignment } as @MainActor @Sendable (MKScaleView) -> MKScaleView.Alignment", { $0.legendAlignment } as @MainActor @Sendable (MKScaleView) -> MKScaleView.Alignment, главныйАктор: true)
        добавитьИзменение("MapKit.MKScaleView.legendAlignment(MKScaleView,MKScaleView.Alignment) set", "Void", "{ $0.legendAlignment = $1 } as @MainActor @Sendable (inout MKScaleView, MKScaleView.Alignment) -> Void", { $0.legendAlignment = $1 } as @MainActor @Sendable (inout MKScaleView, MKScaleView.Alignment) -> Void, главныйАктор: true)
        добавить("MapKit.MKScaleView.mapView(MKScaleView)", "MKMapView?", "{ $0.mapView } as @MainActor @Sendable (MKScaleView) -> MKMapView?", { $0.mapView } as @MainActor @Sendable (MKScaleView) -> MKMapView?, главныйАктор: true)
        добавитьИзменение("MapKit.MKScaleView.mapView(MKScaleView,MKMapView?) set", "Void", "{ $0.mapView = $1 } as @MainActor @Sendable (inout MKScaleView, MKMapView?) -> Void", { $0.mapView = $1 } as @MainActor @Sendable (inout MKScaleView, MKMapView?) -> Void, главныйАктор: true)
        добавить("MapKit.MKScaleView.scaleVisibility(MKScaleView)", "MKFeatureVisibility", "{ $0.scaleVisibility } as @MainActor @Sendable (MKScaleView) -> MKFeatureVisibility", { $0.scaleVisibility } as @MainActor @Sendable (MKScaleView) -> MKFeatureVisibility, главныйАктор: true)
        добавитьИзменение("MapKit.MKScaleView.scaleVisibility(MKScaleView,MKFeatureVisibility) set", "Void", "{ $0.scaleVisibility = $1 } as @MainActor @Sendable (inout MKScaleView, MKFeatureVisibility) -> Void", { $0.scaleVisibility = $1 } as @MainActor @Sendable (inout MKScaleView, MKFeatureVisibility) -> Void, главныйАктор: true)
    }
}
