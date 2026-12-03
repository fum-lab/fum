// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SceneKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7044718e183e0bb4356df4ca_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SceneView.Options.rawAttachmentValueRepresentation(SceneView.Options)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SceneView.Options) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SceneView.Options) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
    }
}
#endif
