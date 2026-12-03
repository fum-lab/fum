// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import LatentSemanticMapping

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б03a296624005ad28ac9a526f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LatentSemanticMapping.LSMMapAddText(LSMMap,LSMText,LSMCategory)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapAddText as @MainActor @Sendable (LSMMap, LSMText, LSMCategory) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapAddText as @MainActor @Sendable (LSMMap, LSMText, LSMCategory) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapAddTextWithWeight(LSMMap,LSMText,LSMCategory,Float)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapAddTextWithWeight as @MainActor @Sendable (LSMMap, LSMText, LSMCategory, Float) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapAddTextWithWeight as @MainActor @Sendable (LSMMap, LSMText, LSMCategory, Float) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapCompile(LSMMap)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapCompile as @MainActor @Sendable (LSMMap) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapCompile as @MainActor @Sendable (LSMMap) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapSetStopWords(LSMMap,LSMText)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapSetStopWords as @MainActor @Sendable (LSMMap, LSMText) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapSetStopWords as @MainActor @Sendable (LSMMap, LSMText) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapStartTraining(LSMMap)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapStartTraining as @MainActor @Sendable (LSMMap) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapStartTraining as @MainActor @Sendable (LSMMap) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
