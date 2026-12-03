// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import VisionKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7cc3eae13b17f766c0fadc6e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("VisionKit.ImageAnalysisOverlayView.image(ImageAnalysisOverlayView,Set<ImageAnalysisOverlayView.Subject>) async throws", "AppKit.NSImage", "{ try await $0.image(for: $1) } as @MainActor @Sendable (ImageAnalysisOverlayView, Set<ImageAnalysisOverlayView.Subject>) async throws -> AppKit.NSImage", { try await $0.image(for: $1) } as @MainActor @Sendable (ImageAnalysisOverlayView, Set<ImageAnalysisOverlayView.Subject>) async throws -> AppKit.NSImage, зависимости: ["AppKit"], главныйАктор: true)
        добавить("VisionKit.ImageAnalysisOverlayView.supplementaryInterfaceFont(ImageAnalysisOverlayView)", "AppKit.NSFont?", "{ $0.supplementaryInterfaceFont } as @MainActor @Sendable (ImageAnalysisOverlayView) -> AppKit.NSFont?", { $0.supplementaryInterfaceFont } as @MainActor @Sendable (ImageAnalysisOverlayView) -> AppKit.NSFont?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("VisionKit.ImageAnalysisOverlayView.supplementaryInterfaceFont(ImageAnalysisOverlayView,AppKit.NSFont?) set", "Void", "{ $0.supplementaryInterfaceFont = $1 } as @MainActor @Sendable (inout ImageAnalysisOverlayView, AppKit.NSFont?) -> Void", { $0.supplementaryInterfaceFont = $1 } as @MainActor @Sendable (inout ImageAnalysisOverlayView, AppKit.NSFont?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("VisionKit.ImageAnalysisOverlayView.trackingImageView(ImageAnalysisOverlayView)", "AppKit.NSImageView?", "{ $0.trackingImageView } as @MainActor @Sendable (ImageAnalysisOverlayView) -> AppKit.NSImageView?", { $0.trackingImageView } as @MainActor @Sendable (ImageAnalysisOverlayView) -> AppKit.NSImageView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("VisionKit.ImageAnalysisOverlayView.trackingImageView(ImageAnalysisOverlayView,AppKit.NSImageView?) set", "Void", "{ $0.trackingImageView = $1 } as @MainActor @Sendable (inout ImageAnalysisOverlayView, AppKit.NSImageView?) -> Void", { $0.trackingImageView = $1 } as @MainActor @Sendable (inout ImageAnalysisOverlayView, AppKit.NSImageView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
