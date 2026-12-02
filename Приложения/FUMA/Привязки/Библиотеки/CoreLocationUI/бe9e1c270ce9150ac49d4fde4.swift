// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocationUI
import Foundation

extension КаталогAPI {
    mutating func бe9e1c270ce9150ac49d4fde4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocationUI.CLLocationButton.cornerRadius(CLLocationButton)", "CGFloat", "{ $0.cornerRadius } as @MainActor @Sendable (CLLocationButton) -> CGFloat", { $0.cornerRadius } as @MainActor @Sendable (CLLocationButton) -> CGFloat, главныйАктор: true)
        добавитьИзменение("CoreLocationUI.CLLocationButton.cornerRadius(CLLocationButton,CGFloat) set", "Void", "{ $0.cornerRadius = $1 } as @MainActor @Sendable (inout CLLocationButton, CGFloat) -> Void", { $0.cornerRadius = $1 } as @MainActor @Sendable (inout CLLocationButton, CGFloat) -> Void, главныйАктор: true)
        добавить("CoreLocationUI.CLLocationButton.fontSize(CLLocationButton)", "CGFloat", "{ $0.fontSize } as @MainActor @Sendable (CLLocationButton) -> CGFloat", { $0.fontSize } as @MainActor @Sendable (CLLocationButton) -> CGFloat, главныйАктор: true)
        добавитьИзменение("CoreLocationUI.CLLocationButton.fontSize(CLLocationButton,CGFloat) set", "Void", "{ $0.fontSize = $1 } as @MainActor @Sendable (inout CLLocationButton, CGFloat) -> Void", { $0.fontSize = $1 } as @MainActor @Sendable (inout CLLocationButton, CGFloat) -> Void, главныйАктор: true)
        добавить("CoreLocationUI.CLLocationButton.icon(CLLocationButton)", "CLLocationButtonIcon", "{ $0.icon } as @MainActor @Sendable (CLLocationButton) -> CLLocationButtonIcon", { $0.icon } as @MainActor @Sendable (CLLocationButton) -> CLLocationButtonIcon, главныйАктор: true)
        добавитьИзменение("CoreLocationUI.CLLocationButton.icon(CLLocationButton,CLLocationButtonIcon) set", "Void", "{ $0.icon = $1 } as @MainActor @Sendable (inout CLLocationButton, CLLocationButtonIcon) -> Void", { $0.icon = $1 } as @MainActor @Sendable (inout CLLocationButton, CLLocationButtonIcon) -> Void, главныйАктор: true)
        добавить("CoreLocationUI.CLLocationButton.label(CLLocationButton)", "CLLocationButtonLabel", "{ $0.label } as @MainActor @Sendable (CLLocationButton) -> CLLocationButtonLabel", { $0.label } as @MainActor @Sendable (CLLocationButton) -> CLLocationButtonLabel, главныйАктор: true)
        добавитьИзменение("CoreLocationUI.CLLocationButton.label(CLLocationButton,CLLocationButtonLabel) set", "Void", "{ $0.label = $1 } as @MainActor @Sendable (inout CLLocationButton, CLLocationButtonLabel) -> Void", { $0.label = $1 } as @MainActor @Sendable (inout CLLocationButton, CLLocationButtonLabel) -> Void, главныйАктор: true)
        добавить("CoreLocationUI.CLLocationButtonIcon.!=(CLLocationButtonIcon,CLLocationButtonIcon)", "Bool", "{ $0 != $1 } as @Sendable (CLLocationButtonIcon, CLLocationButtonIcon) -> Bool", { $0 != $1 } as @Sendable (CLLocationButtonIcon, CLLocationButtonIcon) -> Bool)
        добавить("CoreLocationUI.CLLocationButtonIcon.arrowFilled()", "CLLocationButtonIcon", "{ CLLocationButtonIcon.arrowFilled } as @Sendable () -> CLLocationButtonIcon", { CLLocationButtonIcon.arrowFilled } as @Sendable () -> CLLocationButtonIcon)
        добавить("CoreLocationUI.CLLocationButtonIcon.arrowOutline()", "CLLocationButtonIcon", "{ CLLocationButtonIcon.arrowOutline } as @Sendable () -> CLLocationButtonIcon", { CLLocationButtonIcon.arrowOutline } as @Sendable () -> CLLocationButtonIcon)
        добавить("CoreLocationUI.CLLocationButtonIcon.hashValue(CLLocationButtonIcon)", "Int", "{ $0.hashValue } as @Sendable (CLLocationButtonIcon) -> Int", { $0.hashValue } as @Sendable (CLLocationButtonIcon) -> Int)
        добавить("CoreLocationUI.CLLocationButtonIcon.init(rawValue:Int)", "CLLocationButtonIcon?", "{ CLLocationButtonIcon(rawValue: $0) } as @Sendable (Int) -> CLLocationButtonIcon?", { CLLocationButtonIcon(rawValue: $0) } as @Sendable (Int) -> CLLocationButtonIcon?)
        добавить("CoreLocationUI.CLLocationButtonIcon.none()", "CLLocationButtonIcon", "{ CLLocationButtonIcon.none } as @Sendable () -> CLLocationButtonIcon", { CLLocationButtonIcon.none } as @Sendable () -> CLLocationButtonIcon)
        добавить("CoreLocationUI.CLLocationButtonLabel.!=(CLLocationButtonLabel,CLLocationButtonLabel)", "Bool", "{ $0 != $1 } as @Sendable (CLLocationButtonLabel, CLLocationButtonLabel) -> Bool", { $0 != $1 } as @Sendable (CLLocationButtonLabel, CLLocationButtonLabel) -> Bool)
        добавить("CoreLocationUI.CLLocationButtonLabel.currentLocation()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.currentLocation } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.currentLocation } as @Sendable () -> CLLocationButtonLabel)
        добавить("CoreLocationUI.CLLocationButtonLabel.hashValue(CLLocationButtonLabel)", "Int", "{ $0.hashValue } as @Sendable (CLLocationButtonLabel) -> Int", { $0.hashValue } as @Sendable (CLLocationButtonLabel) -> Int)
        добавить("CoreLocationUI.CLLocationButtonLabel.init(rawValue:Int)", "CLLocationButtonLabel?", "{ CLLocationButtonLabel(rawValue: $0) } as @Sendable (Int) -> CLLocationButtonLabel?", { CLLocationButtonLabel(rawValue: $0) } as @Sendable (Int) -> CLLocationButtonLabel?)
        добавить("CoreLocationUI.CLLocationButtonLabel.none()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.none } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.none } as @Sendable () -> CLLocationButtonLabel)
        добавить("CoreLocationUI.CLLocationButtonLabel.sendCurrentLocation()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.sendCurrentLocation } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.sendCurrentLocation } as @Sendable () -> CLLocationButtonLabel)
        добавить("CoreLocationUI.CLLocationButtonLabel.sendMyCurrentLocation()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.sendMyCurrentLocation } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.sendMyCurrentLocation } as @Sendable () -> CLLocationButtonLabel)
        добавить("CoreLocationUI.CLLocationButtonLabel.shareCurrentLocation()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.shareCurrentLocation } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.shareCurrentLocation } as @Sendable () -> CLLocationButtonLabel)
        добавить("CoreLocationUI.CLLocationButtonLabel.shareMyCurrentLocation()", "CLLocationButtonLabel", "{ CLLocationButtonLabel.shareMyCurrentLocation } as @Sendable () -> CLLocationButtonLabel", { CLLocationButtonLabel.shareMyCurrentLocation } as @Sendable () -> CLLocationButtonLabel)
    }
}
