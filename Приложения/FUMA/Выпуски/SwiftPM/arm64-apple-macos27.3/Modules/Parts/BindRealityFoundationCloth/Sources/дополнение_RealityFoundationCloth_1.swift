// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_RealityFoundationCloth_1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundationCloth.ClothCollisionGroupSet.rawAttachmentValueRepresentation(ClothCollisionGroupSet)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ClothCollisionGroupSet) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ClothCollisionGroupSet) -> CoreVideo.CVAttachmentRawValue, импорт: "RealityKit", зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
