// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import AppKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0df6ded4b82c67cdb6d318e8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVLegibleMediaOptionsMenuController.menu(AVLegibleMediaOptionsMenuController,AVLegibleMediaOptionsMenuController.MenuContents)", "AppKit.NSMenu?", "{ $0.menu(contents: $1) } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController, AVLegibleMediaOptionsMenuController.MenuContents) -> AppKit.NSMenu?", { $0.menu(contents: $1) } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController, AVLegibleMediaOptionsMenuController.MenuContents) -> AppKit.NSMenu?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("AVKit.AVPictureInPictureController.pictureInPictureButtonStartImage()", "AppKit.NSImage", "{ AVPictureInPictureController.pictureInPictureButtonStartImage } as @Sendable () -> AppKit.NSImage", { AVPictureInPictureController.pictureInPictureButtonStartImage } as @Sendable () -> AppKit.NSImage, зависимости: ["AppKit"])
        добавить("AVKit.AVPictureInPictureController.pictureInPictureButtonStopImage()", "AppKit.NSImage", "{ AVPictureInPictureController.pictureInPictureButtonStopImage } as @Sendable () -> AppKit.NSImage", { AVPictureInPictureController.pictureInPictureButtonStopImage } as @Sendable () -> AppKit.NSImage, зависимости: ["AppKit"])
        добавить("AVKit.AVPlayerView.actionPopUpButtonMenu(AVPlayerView)", "AppKit.NSMenu?", "{ $0.actionPopUpButtonMenu } as @MainActor @Sendable (AVPlayerView) -> AppKit.NSMenu?", { $0.actionPopUpButtonMenu } as @MainActor @Sendable (AVPlayerView) -> AppKit.NSMenu?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("AVKit.AVPlayerView.actionPopUpButtonMenu(AVPlayerView,AppKit.NSMenu?) set", "Void", "{ $0.actionPopUpButtonMenu = $1 } as @MainActor @Sendable (inout AVPlayerView, AppKit.NSMenu?) -> Void", { $0.actionPopUpButtonMenu = $1 } as @MainActor @Sendable (inout AVPlayerView, AppKit.NSMenu?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("AVKit.AVPlayerView.contentOverlayView(AVPlayerView)", "AppKit.NSView?", "{ $0.contentOverlayView } as @MainActor @Sendable (AVPlayerView) -> AppKit.NSView?", { $0.contentOverlayView } as @MainActor @Sendable (AVPlayerView) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("AVKit.AVRoutePickerView.routePickerButtonColor(AVRoutePickerView,AVRoutePickerView.ButtonState)", "AppKit.NSColor", "{ $0.routePickerButtonColor(for: $1) } as @MainActor @Sendable (AVRoutePickerView, AVRoutePickerView.ButtonState) -> AppKit.NSColor", { $0.routePickerButtonColor(for: $1) } as @MainActor @Sendable (AVRoutePickerView, AVRoutePickerView.ButtonState) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавить("AVKit.AVRoutePickerView.setRoutePickerButtonColor(AVRoutePickerView,AppKit.NSColor?,AVRoutePickerView.ButtonState)", "Void", "{ $0.setRoutePickerButtonColor($1, for: $2) } as @MainActor @Sendable (AVRoutePickerView, AppKit.NSColor?, AVRoutePickerView.ButtonState) -> Void", { $0.setRoutePickerButtonColor($1, for: $2) } as @MainActor @Sendable (AVRoutePickerView, AppKit.NSColor?, AVRoutePickerView.ButtonState) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
