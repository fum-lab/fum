// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Photos

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б43a43bbc55337e04a4259cb9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHAssetChangeRequest.creationRequestForAsset(from:AppKit.NSImage)", "PHAssetChangeRequest", "{ PHAssetChangeRequest.creationRequestForAsset(from: $0) } as @MainActor @Sendable (AppKit.NSImage) -> PHAssetChangeRequest", { PHAssetChangeRequest.creationRequestForAsset(from: $0) } as @MainActor @Sendable (AppKit.NSImage) -> PHAssetChangeRequest, зависимости: ["AppKit"], главныйАктор: true)
        добавить("Photos.PHContentEditingInput.displaySizeImage(PHContentEditingInput)", "AppKit.NSImage?", "{ $0.displaySizeImage } as @MainActor @Sendable (PHContentEditingInput) -> AppKit.NSImage?", { $0.displaySizeImage } as @MainActor @Sendable (PHContentEditingInput) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("Photos.PHProjectChangeRequest.setProjectPreviewImage(PHProjectChangeRequest,AppKit.NSImage)", "Void", "{ $0.setProjectPreviewImage($1) } as @MainActor @Sendable (PHProjectChangeRequest, AppKit.NSImage) -> Void", { $0.setProjectPreviewImage($1) } as @MainActor @Sendable (PHProjectChangeRequest, AppKit.NSImage) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
