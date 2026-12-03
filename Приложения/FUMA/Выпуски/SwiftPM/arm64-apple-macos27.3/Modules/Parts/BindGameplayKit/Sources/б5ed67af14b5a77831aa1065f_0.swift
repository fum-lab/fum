// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import GameplayKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5ed67af14b5a77831aa1065f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameplayKit.GKMeshGraphTriangulationMode.rawAttachmentValueRepresentation(GKMeshGraphTriangulationMode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GKMeshGraphTriangulationMode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GKMeshGraphTriangulationMode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("GameplayKit.GKRTreeSplitStrategy.rawAttachmentValueRepresentation(GKRTreeSplitStrategy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GKRTreeSplitStrategy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GKRTreeSplitStrategy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
