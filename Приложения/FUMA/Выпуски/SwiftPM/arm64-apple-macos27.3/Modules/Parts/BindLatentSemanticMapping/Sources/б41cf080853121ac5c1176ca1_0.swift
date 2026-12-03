// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import LatentSemanticMapping

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б41cf080853121ac5c1176ca1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LatentSemanticMapping.LSMMapGetCategoryCount(LSMMap)", "CoreFoundation.CFIndex", "LatentSemanticMapping.LSMMapGetCategoryCount as @MainActor @Sendable (LSMMap) -> CoreFoundation.CFIndex", LatentSemanticMapping.LSMMapGetCategoryCount as @MainActor @Sendable (LSMMap) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapGetTypeID()", "CoreFoundation.CFTypeID", "LatentSemanticMapping.LSMMapGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", LatentSemanticMapping.LSMMapGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("LatentSemanticMapping.LSMMapSetProperties(LSMMap,CoreFoundation.CFDictionary)", "Void", "LatentSemanticMapping.LSMMapSetProperties as @MainActor @Sendable (LSMMap, CoreFoundation.CFDictionary) -> Void", LatentSemanticMapping.LSMMapSetProperties as @MainActor @Sendable (LSMMap, CoreFoundation.CFDictionary) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResultGetCategory(LSMResult,CoreFoundation.CFIndex)", "LSMCategory", "LatentSemanticMapping.LSMResultGetCategory as @MainActor @Sendable (LSMResult, CoreFoundation.CFIndex) -> LSMCategory", LatentSemanticMapping.LSMResultGetCategory as @MainActor @Sendable (LSMResult, CoreFoundation.CFIndex) -> LSMCategory, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResultGetCount(LSMResult)", "CoreFoundation.CFIndex", "LatentSemanticMapping.LSMResultGetCount as @MainActor @Sendable (LSMResult) -> CoreFoundation.CFIndex", LatentSemanticMapping.LSMResultGetCount as @MainActor @Sendable (LSMResult) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResultGetScore(LSMResult,CoreFoundation.CFIndex)", "Float", "LatentSemanticMapping.LSMResultGetScore as @MainActor @Sendable (LSMResult, CoreFoundation.CFIndex) -> Float", LatentSemanticMapping.LSMResultGetScore as @MainActor @Sendable (LSMResult, CoreFoundation.CFIndex) -> Float, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResultGetTypeID()", "CoreFoundation.CFTypeID", "LatentSemanticMapping.LSMResultGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", LatentSemanticMapping.LSMResultGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("LatentSemanticMapping.LSMTextGetTypeID()", "CoreFoundation.CFTypeID", "LatentSemanticMapping.LSMTextGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", LatentSemanticMapping.LSMTextGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
    }
}
#endif
