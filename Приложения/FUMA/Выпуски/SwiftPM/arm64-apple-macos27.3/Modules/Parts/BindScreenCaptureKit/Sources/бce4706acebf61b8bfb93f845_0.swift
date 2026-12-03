// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenCaptureKit
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бce4706acebf61b8bfb93f845_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenCaptureKit.SCScreenshotConfiguration.supportedContentTypes()", "[UniformTypeIdentifiers.UTType]", "{ SCScreenshotConfiguration.supportedContentTypes } as @Sendable () -> [UniformTypeIdentifiers.UTType]", { SCScreenshotConfiguration.supportedContentTypes } as @Sendable () -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
