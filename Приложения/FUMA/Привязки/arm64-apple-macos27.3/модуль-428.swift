// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImageCaptureCore

extension КаталогAPI {
    mutating func модуль428() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageCaptureCore.ICCameraItem.thumbnail(ICCameraItem)", "CoreGraphics.CGImage?", "{ $0.thumbnail } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?", { $0.thumbnail } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ImageCaptureCore.ICDevice.icon(ICDevice)", "CoreGraphics.CGImage?", "{ $0.icon } as @MainActor @Sendable (ICDevice) -> CoreGraphics.CGImage?", { $0.icon } as @MainActor @Sendable (ICDevice) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ImageCaptureCore.ICScannerFunctionalUnit.overviewImage(ICScannerFunctionalUnit)", "CoreGraphics.CGImage?", "{ $0.overviewImage } as @MainActor @Sendable (ICScannerFunctionalUnit) -> CoreGraphics.CGImage?", { $0.overviewImage } as @MainActor @Sendable (ICScannerFunctionalUnit) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
