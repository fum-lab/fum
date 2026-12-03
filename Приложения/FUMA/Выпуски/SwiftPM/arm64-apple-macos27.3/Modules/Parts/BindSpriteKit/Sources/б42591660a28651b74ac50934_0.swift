// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SpriteKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42591660a28651b74ac50934_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SpriteView.DebugOptions.rawAttachmentValueRepresentation(SpriteView.DebugOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpriteView.DebugOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpriteView.DebugOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
        добавить("SpriteKit.SpriteView.Options.rawAttachmentValueRepresentation(SpriteView.Options)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpriteView.Options) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpriteView.Options) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
    }
}
#endif
