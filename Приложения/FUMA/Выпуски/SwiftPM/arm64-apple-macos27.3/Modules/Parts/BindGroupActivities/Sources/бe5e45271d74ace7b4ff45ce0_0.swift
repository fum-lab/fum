// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import GroupActivities

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe5e45271d74ace7b4ff45ce0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GroupActivities.GroupActivityMetadata.previewImage(GroupActivityMetadata)", "CoreGraphics.CGImage?", "{ $0.previewImage } as @Sendable (GroupActivityMetadata) -> CoreGraphics.CGImage?", { $0.previewImage } as @Sendable (GroupActivityMetadata) -> CoreGraphics.CGImage?, зависимости: ["CoreGraphics"])
    }
}
#endif
