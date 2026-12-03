// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MusicKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf4d0d279bb66d60c937210c9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MusicKit.MusicSubscriptionOffer.Action.rawAttachmentValueRepresentation(MusicSubscriptionOffer.Action)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MusicSubscriptionOffer.Action) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MusicSubscriptionOffer.Action) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
        добавить("MusicKit.MusicSubscriptionOffer.MessageIdentifier.rawAttachmentValueRepresentation(MusicSubscriptionOffer.MessageIdentifier)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MusicSubscriptionOffer.MessageIdentifier) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MusicSubscriptionOffer.MessageIdentifier) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
    }
}
#endif
