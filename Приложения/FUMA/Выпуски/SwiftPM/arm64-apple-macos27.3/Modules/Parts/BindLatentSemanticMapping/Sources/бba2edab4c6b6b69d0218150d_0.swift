// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LatentSemanticMapping

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бba2edab4c6b6b69d0218150d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LatentSemanticMapping.LSMMap.!=(LSMMap,LSMMap)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (LSMMap, LSMMap) -> Bool", { $0 != $1 } as @MainActor @Sendable (LSMMap, LSMMap) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMap.==(LSMMap,LSMMap)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (LSMMap, LSMMap) -> Bool", { $0 == $1 } as @MainActor @Sendable (LSMMap, LSMMap) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMap.hashValue(LSMMap)", "Int", "{ $0.hashValue } as @MainActor @Sendable (LSMMap) -> Int", { $0.hashValue } as @MainActor @Sendable (LSMMap) -> Int, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMMapAddCategory(LSMMap)", "LSMCategory", "LatentSemanticMapping.LSMMapAddCategory as @MainActor @Sendable (LSMMap) -> LSMCategory", LatentSemanticMapping.LSMMapAddCategory as @MainActor @Sendable (LSMMap) -> LSMCategory, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResult.!=(LSMResult,LSMResult)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (LSMResult, LSMResult) -> Bool", { $0 != $1 } as @MainActor @Sendable (LSMResult, LSMResult) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResult.==(LSMResult,LSMResult)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (LSMResult, LSMResult) -> Bool", { $0 == $1 } as @MainActor @Sendable (LSMResult, LSMResult) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMResult.hashValue(LSMResult)", "Int", "{ $0.hashValue } as @MainActor @Sendable (LSMResult) -> Int", { $0.hashValue } as @MainActor @Sendable (LSMResult) -> Int, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMText.!=(LSMText,LSMText)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (LSMText, LSMText) -> Bool", { $0 != $1 } as @MainActor @Sendable (LSMText, LSMText) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMText.==(LSMText,LSMText)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (LSMText, LSMText) -> Bool", { $0 == $1 } as @MainActor @Sendable (LSMText, LSMText) -> Bool, главныйАктор: true)
        добавить("LatentSemanticMapping.LSMText.hashValue(LSMText)", "Int", "{ $0.hashValue } as @MainActor @Sendable (LSMText) -> Int", { $0.hashValue } as @MainActor @Sendable (LSMText) -> Int, главныйАктор: true)
        добавить("LatentSemanticMapping.kLSMAlgorithmDense() get", "String", "{ LatentSemanticMapping.kLSMAlgorithmDense } as @Sendable () -> String", { LatentSemanticMapping.kLSMAlgorithmDense } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMAlgorithmKey() get", "String", "{ LatentSemanticMapping.kLSMAlgorithmKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMAlgorithmKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMAlgorithmSparse() get", "String", "{ LatentSemanticMapping.kLSMAlgorithmSparse } as @Sendable () -> String", { LatentSemanticMapping.kLSMAlgorithmSparse } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMClusterAgglomerative() get", "Int", "{ LatentSemanticMapping.kLSMClusterAgglomerative } as @Sendable () -> Int", { LatentSemanticMapping.kLSMClusterAgglomerative } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMClusterCategories() get", "Int", "{ LatentSemanticMapping.kLSMClusterCategories } as @Sendable () -> Int", { LatentSemanticMapping.kLSMClusterCategories } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMClusterKMeans() get", "Int", "{ LatentSemanticMapping.kLSMClusterKMeans } as @Sendable () -> Int", { LatentSemanticMapping.kLSMClusterKMeans } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMClusterTokens() get", "Int", "{ LatentSemanticMapping.kLSMClusterTokens } as @Sendable () -> Int", { LatentSemanticMapping.kLSMClusterTokens } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMClusterWords() get", "Int", "{ LatentSemanticMapping.kLSMClusterWords } as @Sendable () -> Int", { LatentSemanticMapping.kLSMClusterWords } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMDimensionKey() get", "String", "{ LatentSemanticMapping.kLSMDimensionKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMDimensionKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMIterationsKey() get", "String", "{ LatentSemanticMapping.kLSMIterationsKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMIterationsKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMMapBadCluster() get", "Int", "{ LatentSemanticMapping.kLSMMapBadCluster } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapBadCluster } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapBadPath() get", "Int", "{ LatentSemanticMapping.kLSMMapBadPath } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapBadPath } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapDiscardCounts() get", "Int", "{ LatentSemanticMapping.kLSMMapDiscardCounts } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapDiscardCounts } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapHashText() get", "Int", "{ LatentSemanticMapping.kLSMMapHashText } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapHashText } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapLoadMutable() get", "Int", "{ LatentSemanticMapping.kLSMMapLoadMutable } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapLoadMutable } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapNoSuchCategory() get", "Int", "{ LatentSemanticMapping.kLSMMapNoSuchCategory } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapNoSuchCategory } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapOutOfState() get", "Int", "{ LatentSemanticMapping.kLSMMapOutOfState } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapOutOfState } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapOverflow() get", "Int", "{ LatentSemanticMapping.kLSMMapOverflow } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapOverflow } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapPairs() get", "Int", "{ LatentSemanticMapping.kLSMMapPairs } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapPairs } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapTriplets() get", "Int", "{ LatentSemanticMapping.kLSMMapTriplets } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapTriplets } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMMapWriteError() get", "Int", "{ LatentSemanticMapping.kLSMMapWriteError } as @Sendable () -> Int", { LatentSemanticMapping.kLSMMapWriteError } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMPrecisionDouble() get", "String", "{ LatentSemanticMapping.kLSMPrecisionDouble } as @Sendable () -> String", { LatentSemanticMapping.kLSMPrecisionDouble } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMPrecisionFloat() get", "String", "{ LatentSemanticMapping.kLSMPrecisionFloat } as @Sendable () -> String", { LatentSemanticMapping.kLSMPrecisionFloat } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMPrecisionKey() get", "String", "{ LatentSemanticMapping.kLSMPrecisionKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMPrecisionKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMResultBestWords() get", "Int", "{ LatentSemanticMapping.kLSMResultBestWords } as @Sendable () -> Int", { LatentSemanticMapping.kLSMResultBestWords } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMSweepAgeKey() get", "String", "{ LatentSemanticMapping.kLSMSweepAgeKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMSweepAgeKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMSweepCutoffKey() get", "String", "{ LatentSemanticMapping.kLSMSweepCutoffKey } as @Sendable () -> String", { LatentSemanticMapping.kLSMSweepCutoffKey } as @Sendable () -> String)
        добавить("LatentSemanticMapping.kLSMTextApplySpamHeuristics() get", "Int", "{ LatentSemanticMapping.kLSMTextApplySpamHeuristics } as @Sendable () -> Int", { LatentSemanticMapping.kLSMTextApplySpamHeuristics } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMTextPreserveAcronyms() get", "Int", "{ LatentSemanticMapping.kLSMTextPreserveAcronyms } as @Sendable () -> Int", { LatentSemanticMapping.kLSMTextPreserveAcronyms } as @Sendable () -> Int)
        добавить("LatentSemanticMapping.kLSMTextPreserveCase() get", "Int", "{ LatentSemanticMapping.kLSMTextPreserveCase } as @Sendable () -> Int", { LatentSemanticMapping.kLSMTextPreserveCase } as @Sendable () -> Int)
    }
}
#endif
