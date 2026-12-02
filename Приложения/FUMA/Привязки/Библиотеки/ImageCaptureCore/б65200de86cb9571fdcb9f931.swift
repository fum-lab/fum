// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImageCaptureCore

extension КаталогAPI {
    mutating func б65200de86cb9571fdcb9f931() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageCaptureCore.ICCameraItem.largeThumbnailIfAvailable(ICCameraItem)", "CoreGraphics.CGImage?", "{ $0.largeThumbnailIfAvailable } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?", { $0.largeThumbnailIfAvailable } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ImageCaptureCore.ICCameraItem.thumbnailIfAvailable(ICCameraItem)", "CoreGraphics.CGImage?", "{ $0.thumbnailIfAvailable } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?", { $0.thumbnailIfAvailable } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
