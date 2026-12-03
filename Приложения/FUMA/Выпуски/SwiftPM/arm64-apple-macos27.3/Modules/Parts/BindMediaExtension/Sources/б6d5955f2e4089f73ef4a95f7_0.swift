// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import MediaExtension

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6d5955f2e4089f73ef4a95f7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.MESampleCursorChunk.sampleIndexWithinChunk(MESampleCursorChunk)", "CoreFoundation.CFIndex", "{ $0.sampleIndexWithinChunk } as @Sendable (MESampleCursorChunk) -> CoreFoundation.CFIndex", { $0.sampleIndexWithinChunk } as @Sendable (MESampleCursorChunk) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"])
    }
}
#endif
