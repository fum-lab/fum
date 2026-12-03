// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бfb80d4a47dba1a80b48376c2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKUserInterfaceDirectionPolicy.rawAttachmentValueRepresentation(WKUserInterfaceDirectionPolicy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WKUserInterfaceDirectionPolicy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WKUserInterfaceDirectionPolicy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
