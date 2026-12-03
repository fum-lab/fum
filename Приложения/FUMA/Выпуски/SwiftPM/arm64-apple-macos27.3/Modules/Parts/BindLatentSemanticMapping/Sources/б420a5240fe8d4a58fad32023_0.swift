// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Darwin
import Foundation
import LatentSemanticMapping

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б420a5240fe8d4a58fad32023_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LatentSemanticMapping.LSMMapApplyClusters(LSMMap,CoreFoundation.CFArray)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapApplyClusters as @MainActor @Sendable (LSMMap, CoreFoundation.CFArray) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapApplyClusters as @MainActor @Sendable (LSMMap, CoreFoundation.CFArray) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapWriteToStream(LSMMap,LSMText?,CoreFoundation.CFWriteStream,CoreFoundation.CFOptionFlags)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapWriteToStream as @MainActor @Sendable (LSMMap, LSMText?, CoreFoundation.CFWriteStream, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapWriteToStream as @MainActor @Sendable (LSMMap, LSMText?, CoreFoundation.CFWriteStream, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapWriteToURL(LSMMap,CoreFoundation.CFURL,CoreFoundation.CFOptionFlags)", "Darwin.OSStatus", "LatentSemanticMapping.LSMMapWriteToURL as @MainActor @Sendable (LSMMap, CoreFoundation.CFURL, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus", LatentSemanticMapping.LSMMapWriteToURL as @MainActor @Sendable (LSMMap, CoreFoundation.CFURL, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMTextAddToken(LSMText,CoreFoundation.CFData)", "Darwin.OSStatus", "LatentSemanticMapping.LSMTextAddToken as @MainActor @Sendable (LSMText, CoreFoundation.CFData) -> Darwin.OSStatus", LatentSemanticMapping.LSMTextAddToken as @MainActor @Sendable (LSMText, CoreFoundation.CFData) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMTextAddWord(LSMText,CoreFoundation.CFString)", "Darwin.OSStatus", "LatentSemanticMapping.LSMTextAddWord as @MainActor @Sendable (LSMText, CoreFoundation.CFString) -> Darwin.OSStatus", LatentSemanticMapping.LSMTextAddWord as @MainActor @Sendable (LSMText, CoreFoundation.CFString) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("LatentSemanticMapping.LSMTextAddWords(LSMText,CoreFoundation.CFString,CoreFoundation.CFLocale?,CoreFoundation.CFOptionFlags)", "Darwin.OSStatus", "LatentSemanticMapping.LSMTextAddWords as @MainActor @Sendable (LSMText, CoreFoundation.CFString, CoreFoundation.CFLocale?, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus", LatentSemanticMapping.LSMTextAddWords as @MainActor @Sendable (LSMText, CoreFoundation.CFString, CoreFoundation.CFLocale?, CoreFoundation.CFOptionFlags) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
