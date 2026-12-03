// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ImageCaptureCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6593965dc387247e6201e018_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageCaptureCore.ICScannerFunctionalUnit.overviewImage(ICScannerFunctionalUnit)", "CoreGraphics.CGImage?", "{ $0.overviewImage } as @MainActor @Sendable (ICScannerFunctionalUnit) -> CoreGraphics.CGImage?", { $0.overviewImage } as @MainActor @Sendable (ICScannerFunctionalUnit) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
