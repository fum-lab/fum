// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VisualIntelligence

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б762ca27e45cbf42d65866d94_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisualIntelligence.SemanticContentDescriptor.pixelBuffer(SemanticContentDescriptor)", "CoreVideo.CVReadOnlyPixelBuffer?", "{ $0.pixelBuffer } as @Sendable (SemanticContentDescriptor) -> CoreVideo.CVReadOnlyPixelBuffer?", { $0.pixelBuffer } as @Sendable (SemanticContentDescriptor) -> CoreVideo.CVReadOnlyPixelBuffer?, зависимости: ["CoreVideo"])
    }
}
#endif
