// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensitiveContentAnalysis

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0f72932f0cfd606c4b1462cc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.!=(SCSensitivityAnalysis.ContentType,SCSensitivityAnalysis.ContentType)", "Bool", "{ $0 != $1 } as @Sendable (SCSensitivityAnalysis.ContentType, SCSensitivityAnalysis.ContentType) -> Bool", { $0 != $1 } as @Sendable (SCSensitivityAnalysis.ContentType, SCSensitivityAnalysis.ContentType) -> Bool)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.goreOrViolence()", "SCSensitivityAnalysis.ContentType", "{ SCSensitivityAnalysis.ContentType.goreOrViolence } as @Sendable () -> SCSensitivityAnalysis.ContentType", { SCSensitivityAnalysis.ContentType.goreOrViolence } as @Sendable () -> SCSensitivityAnalysis.ContentType)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.hashValue(SCSensitivityAnalysis.ContentType)", "Int", "{ $0.hashValue } as @Sendable (SCSensitivityAnalysis.ContentType) -> Int", { $0.hashValue } as @Sendable (SCSensitivityAnalysis.ContentType) -> Int)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.init(rawValue:String)", "SCSensitivityAnalysis.ContentType", "{ SCSensitivityAnalysis.ContentType(rawValue: $0) } as @Sendable (String) -> SCSensitivityAnalysis.ContentType", { SCSensitivityAnalysis.ContentType(rawValue: $0) } as @Sendable (String) -> SCSensitivityAnalysis.ContentType)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.sexuallyExplicit()", "SCSensitivityAnalysis.ContentType", "{ SCSensitivityAnalysis.ContentType.sexuallyExplicit } as @Sendable () -> SCSensitivityAnalysis.ContentType", { SCSensitivityAnalysis.ContentType.sexuallyExplicit } as @Sendable () -> SCSensitivityAnalysis.ContentType)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.detectedTypes(SCSensitivityAnalysis)", "Set<SCSensitivityAnalysis.ContentType>", "{ $0.detectedTypes } as @Sendable (SCSensitivityAnalysis) -> Set<SCSensitivityAnalysis.ContentType>", { $0.detectedTypes } as @Sendable (SCSensitivityAnalysis) -> Set<SCSensitivityAnalysis.ContentType>)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.isSensitive(SCSensitivityAnalysis)", "Bool", "{ $0.isSensitive } as @Sendable (SCSensitivityAnalysis) -> Bool", { $0.isSensitive } as @Sendable (SCSensitivityAnalysis) -> Bool)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.!=(SCSensitivityAnalysisPolicy,SCSensitivityAnalysisPolicy)", "Bool", "{ $0 != $1 } as @Sendable (SCSensitivityAnalysisPolicy, SCSensitivityAnalysisPolicy) -> Bool", { $0 != $1 } as @Sendable (SCSensitivityAnalysisPolicy, SCSensitivityAnalysisPolicy) -> Bool)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.descriptiveInterventions()", "SCSensitivityAnalysisPolicy", "{ SCSensitivityAnalysisPolicy.descriptiveInterventions } as @Sendable () -> SCSensitivityAnalysisPolicy", { SCSensitivityAnalysisPolicy.descriptiveInterventions } as @Sendable () -> SCSensitivityAnalysisPolicy)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.disabled()", "SCSensitivityAnalysisPolicy", "{ SCSensitivityAnalysisPolicy.disabled } as @Sendable () -> SCSensitivityAnalysisPolicy", { SCSensitivityAnalysisPolicy.disabled } as @Sendable () -> SCSensitivityAnalysisPolicy)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.hashValue(SCSensitivityAnalysisPolicy)", "Int", "{ $0.hashValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int", { $0.hashValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.init(rawValue:Int)", "SCSensitivityAnalysisPolicy?", "{ SCSensitivityAnalysisPolicy(rawValue: $0) } as @Sendable (Int) -> SCSensitivityAnalysisPolicy?", { SCSensitivityAnalysisPolicy(rawValue: $0) } as @Sendable (Int) -> SCSensitivityAnalysisPolicy?)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.simpleInterventions()", "SCSensitivityAnalysisPolicy", "{ SCSensitivityAnalysisPolicy.simpleInterventions } as @Sendable () -> SCSensitivityAnalysisPolicy", { SCSensitivityAnalysisPolicy.simpleInterventions } as @Sendable () -> SCSensitivityAnalysisPolicy)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalyzer.analysisPolicy(SCSensitivityAnalyzer)", "SCSensitivityAnalysisPolicy", "{ $0.analysisPolicy } as @Sendable (SCSensitivityAnalyzer) -> SCSensitivityAnalysisPolicy", { $0.analysisPolicy } as @Sendable (SCSensitivityAnalyzer) -> SCSensitivityAnalysisPolicy)
        добавитьОжидание("SensitiveContentAnalysis.SCSensitivityAnalyzer.analyzeImage(SCSensitivityAnalyzer,Foundation.URL) async throws", "SCSensitivityAnalysis", "{ try await $0.analyzeImage(at: $1) } as @Sendable (SCSensitivityAnalyzer, Foundation.URL) async throws -> SCSensitivityAnalysis", { try await $0.analyzeImage(at: $1) } as @Sendable (SCSensitivityAnalyzer, Foundation.URL) async throws -> SCSensitivityAnalysis)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalyzer.init()", "SCSensitivityAnalyzer", "{ SCSensitivityAnalyzer() } as @Sendable () -> SCSensitivityAnalyzer", { SCSensitivityAnalyzer() } as @Sendable () -> SCSensitivityAnalyzer)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalyzer.videoAnalysis(SCSensitivityAnalyzer,Foundation.URL)", "SCSensitivityAnalyzer.VideoAnalysisHandler", "{ $0.videoAnalysis(forFileAt: $1) } as @MainActor @Sendable (SCSensitivityAnalyzer, Foundation.URL) -> SCSensitivityAnalyzer.VideoAnalysisHandler", { $0.videoAnalysis(forFileAt: $1) } as @MainActor @Sendable (SCSensitivityAnalyzer, Foundation.URL) -> SCSensitivityAnalyzer.VideoAnalysisHandler, главныйАктор: true)
    }
}
#endif
