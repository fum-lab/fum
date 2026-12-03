// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ScreenTime

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9c5be50b5145ccda076185a1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenTime.STWebHistory.ProfileIdentifier.rawAttachmentValueRepresentation(STWebHistory.ProfileIdentifier)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (STWebHistory.ProfileIdentifier) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (STWebHistory.ProfileIdentifier) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
