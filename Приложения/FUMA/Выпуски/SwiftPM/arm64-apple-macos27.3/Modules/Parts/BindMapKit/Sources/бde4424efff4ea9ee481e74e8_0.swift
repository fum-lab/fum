// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MapKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бde4424efff4ea9ee481e74e8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MapInteractionModes.rawAttachmentValueRepresentation(MapInteractionModes)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MapInteractionModes) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MapInteractionModes) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
    }
}
#endif
