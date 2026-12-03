// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImageCaptureCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б231928e489fb53049cf4ba01_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageCaptureCore.ICCameraItem.thumbnail(ICCameraItem)", "CoreGraphics.CGImage?", "{ $0.thumbnail } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?", { $0.thumbnail } as @MainActor @Sendable (ICCameraItem) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ImageCaptureCore.ICDevice.icon(ICDevice)", "CoreGraphics.CGImage?", "{ $0.icon } as @MainActor @Sendable (ICDevice) -> CoreGraphics.CGImage?", { $0.icon } as @MainActor @Sendable (ICDevice) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
