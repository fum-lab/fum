// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SoundAnalysis

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б54bf025dd050024438467097_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SoundAnalysis.SNAudioFileAnalyzer.analyze(SNAudioFileAnalyzer)", "Void", "{ $0.analyze() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void", { $0.analyze() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void, главныйАктор: true)
        добавитьОжидание("SoundAnalysis.SNAudioFileAnalyzer.analyze(SNAudioFileAnalyzer) async", "Bool", "{ await $0.analyze() } as @MainActor @Sendable (SNAudioFileAnalyzer) async -> Bool", { await $0.analyze() } as @MainActor @Sendable (SNAudioFileAnalyzer) async -> Bool, главныйАктор: true)
        добавить("SoundAnalysis.SNAudioFileAnalyzer.cancelAnalysis(SNAudioFileAnalyzer)", "Void", "{ $0.cancelAnalysis() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void", { $0.cancelAnalysis() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void, главныйАктор: true)
        добавить("SoundAnalysis.SNAudioFileAnalyzer.init(url:Foundation.URL) throws", "SNAudioFileAnalyzer", "{ try SNAudioFileAnalyzer(url: $0) } as @MainActor @Sendable (Foundation.URL) throws -> SNAudioFileAnalyzer", { try SNAudioFileAnalyzer(url: $0) } as @MainActor @Sendable (Foundation.URL) throws -> SNAudioFileAnalyzer, главныйАктор: true)
        добавить("SoundAnalysis.SNAudioFileAnalyzer.removeAllRequests(SNAudioFileAnalyzer)", "Void", "{ $0.removeAllRequests() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void", { $0.removeAllRequests() } as @MainActor @Sendable (SNAudioFileAnalyzer) -> Void, главныйАктор: true)
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.completeAnalysis(SNAudioStreamAnalyzer)", "Void", "{ $0.completeAnalysis() } as @MainActor @Sendable (SNAudioStreamAnalyzer) -> Void", { $0.completeAnalysis() } as @MainActor @Sendable (SNAudioStreamAnalyzer) -> Void, главныйАктор: true)
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.removeAllRequests(SNAudioStreamAnalyzer)", "Void", "{ $0.removeAllRequests() } as @MainActor @Sendable (SNAudioStreamAnalyzer) -> Void", { $0.removeAllRequests() } as @MainActor @Sendable (SNAudioStreamAnalyzer) -> Void, главныйАктор: true)
        добавить("SoundAnalysis.SNClassification.confidence(SNClassification)", "Double", "{ $0.confidence } as @MainActor @Sendable (SNClassification) -> Double", { $0.confidence } as @MainActor @Sendable (SNClassification) -> Double, главныйАктор: true)
        добавить("SoundAnalysis.SNClassification.identifier(SNClassification)", "String", "{ $0.identifier } as @MainActor @Sendable (SNClassification) -> String", { $0.identifier } as @MainActor @Sendable (SNClassification) -> String, главныйАктор: true)
        добавить("SoundAnalysis.SNClassificationResult.classification(SNClassificationResult,String)", "SNClassification?", "{ $0.classification(forIdentifier: $1) } as @MainActor @Sendable (SNClassificationResult, String) -> SNClassification?", { $0.classification(forIdentifier: $1) } as @MainActor @Sendable (SNClassificationResult, String) -> SNClassification?, главныйАктор: true)
        добавить("SoundAnalysis.SNClassificationResult.classifications(SNClassificationResult)", "[SNClassification]", "{ $0.classifications } as @MainActor @Sendable (SNClassificationResult) -> [SNClassification]", { $0.classifications } as @MainActor @Sendable (SNClassificationResult) -> [SNClassification], главныйАктор: true)
        добавить("SoundAnalysis.SNClassifierIdentifier.!=(SNClassifierIdentifier,SNClassifierIdentifier)", "Bool", "{ $0 != $1 } as @Sendable (SNClassifierIdentifier, SNClassifierIdentifier) -> Bool", { $0 != $1 } as @Sendable (SNClassifierIdentifier, SNClassifierIdentifier) -> Bool)
        добавить("SoundAnalysis.SNClassifierIdentifier.hashValue(SNClassifierIdentifier)", "Int", "{ $0.hashValue } as @Sendable (SNClassifierIdentifier) -> Int", { $0.hashValue } as @Sendable (SNClassifierIdentifier) -> Int)
        добавить("SoundAnalysis.SNClassifierIdentifier.init(rawValue:String)", "SNClassifierIdentifier", "{ SNClassifierIdentifier(rawValue: $0) } as @Sendable (String) -> SNClassifierIdentifier", { SNClassifierIdentifier(rawValue: $0) } as @Sendable (String) -> SNClassifierIdentifier)
        добавить("SoundAnalysis.SNClassifierIdentifier.version1()", "SNClassifierIdentifier", "{ SNClassifierIdentifier.version1 } as @Sendable () -> SNClassifierIdentifier", { SNClassifierIdentifier.version1 } as @Sendable () -> SNClassifierIdentifier)
        добавить("SoundAnalysis.SNClassifySoundRequest.init(classifierIdentifier:SNClassifierIdentifier) throws", "SNClassifySoundRequest", "{ try SNClassifySoundRequest(classifierIdentifier: $0) } as @MainActor @Sendable (SNClassifierIdentifier) throws -> SNClassifySoundRequest", { try SNClassifySoundRequest(classifierIdentifier: $0) } as @MainActor @Sendable (SNClassifierIdentifier) throws -> SNClassifySoundRequest, главныйАктор: true)
        добавить("SoundAnalysis.SNClassifySoundRequest.knownClassifications(SNClassifySoundRequest)", "[String]", "{ $0.knownClassifications } as @MainActor @Sendable (SNClassifySoundRequest) -> [String]", { $0.knownClassifications } as @MainActor @Sendable (SNClassifySoundRequest) -> [String], главныйАктор: true)
        добавить("SoundAnalysis.SNClassifySoundRequest.overlapFactor(SNClassifySoundRequest)", "Double", "{ $0.overlapFactor } as @MainActor @Sendable (SNClassifySoundRequest) -> Double", { $0.overlapFactor } as @MainActor @Sendable (SNClassifySoundRequest) -> Double, главныйАктор: true)
        добавитьИзменение("SoundAnalysis.SNClassifySoundRequest.overlapFactor(SNClassifySoundRequest,Double) set", "Void", "{ $0.overlapFactor = $1 } as @MainActor @Sendable (inout SNClassifySoundRequest, Double) -> Void", { $0.overlapFactor = $1 } as @MainActor @Sendable (inout SNClassifySoundRequest, Double) -> Void, главныйАктор: true)
        добавить("SoundAnalysis.SNClassifySoundRequest.windowDurationConstraint(SNClassifySoundRequest)", "SNTimeDurationConstraint", "{ $0.windowDurationConstraint } as @MainActor @Sendable (SNClassifySoundRequest) -> SNTimeDurationConstraint", { $0.windowDurationConstraint } as @MainActor @Sendable (SNClassifySoundRequest) -> SNTimeDurationConstraint, главныйАктор: true)
        добавить("SoundAnalysis.SNError.!=(SNError,SNError)", "Bool", "{ $0 != $1 } as @Sendable (SNError, SNError) -> Bool", { $0 != $1 } as @Sendable (SNError, SNError) -> Bool)
        добавить("SoundAnalysis.SNError.==(SNError,SNError)", "Bool", "{ $0 == $1 } as @Sendable (SNError, SNError) -> Bool", { $0 == $1 } as @Sendable (SNError, SNError) -> Bool)
        добавить("SoundAnalysis.SNError.Code.!=(SNError.Code,SNError.Code)", "Bool", "{ $0 != $1 } as @Sendable (SNError.Code, SNError.Code) -> Bool", { $0 != $1 } as @Sendable (SNError.Code, SNError.Code) -> Bool)
        добавить("SoundAnalysis.SNError.Code.hashValue(SNError.Code)", "Int", "{ $0.hashValue } as @Sendable (SNError.Code) -> Int", { $0.hashValue } as @Sendable (SNError.Code) -> Int)
        добавить("SoundAnalysis.SNError.Code.init(rawValue:Int)", "SNError.Code?", "{ SNError.Code(rawValue: $0) } as @Sendable (Int) -> SNError.Code?", { SNError.Code(rawValue: $0) } as @Sendable (Int) -> SNError.Code?)
        добавить("SoundAnalysis.SNError.Code.invalidFile()", "SNError.Code", "{ SNError.Code.invalidFile } as @Sendable () -> SNError.Code", { SNError.Code.invalidFile } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.Code.invalidFormat()", "SNError.Code", "{ SNError.Code.invalidFormat } as @Sendable () -> SNError.Code", { SNError.Code.invalidFormat } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.Code.invalidModel()", "SNError.Code", "{ SNError.Code.invalidModel } as @Sendable () -> SNError.Code", { SNError.Code.invalidModel } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.Code.operationFailed()", "SNError.Code", "{ SNError.Code.operationFailed } as @Sendable () -> SNError.Code", { SNError.Code.operationFailed } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.Code.unknownError()", "SNError.Code", "{ SNError.Code.unknownError } as @Sendable () -> SNError.Code", { SNError.Code.unknownError } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.errorCode(SNError)", "Int", "{ $0.errorCode } as @Sendable (SNError) -> Int", { $0.errorCode } as @Sendable (SNError) -> Int)
        добавить("SoundAnalysis.SNError.errorDomain()", "String", "{ SNError.errorDomain } as @Sendable () -> String", { SNError.errorDomain } as @Sendable () -> String)
        добавить("SoundAnalysis.SNError.hashValue(SNError)", "Int", "{ $0.hashValue } as @Sendable (SNError) -> Int", { $0.hashValue } as @Sendable (SNError) -> Int)
        добавить("SoundAnalysis.SNError.invalidFile()", "SNError.Code", "{ SNError.invalidFile } as @Sendable () -> SNError.Code", { SNError.invalidFile } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.invalidFormat()", "SNError.Code", "{ SNError.invalidFormat } as @Sendable () -> SNError.Code", { SNError.invalidFormat } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.invalidModel()", "SNError.Code", "{ SNError.invalidModel } as @Sendable () -> SNError.Code", { SNError.invalidModel } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.localizedDescription(SNError)", "String", "{ $0.localizedDescription } as @Sendable (SNError) -> String", { $0.localizedDescription } as @Sendable (SNError) -> String)
        добавить("SoundAnalysis.SNError.operationFailed()", "SNError.Code", "{ SNError.operationFailed } as @Sendable () -> SNError.Code", { SNError.operationFailed } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNError.unknownError()", "SNError.Code", "{ SNError.unknownError } as @Sendable () -> SNError.Code", { SNError.unknownError } as @Sendable () -> SNError.Code)
        добавить("SoundAnalysis.SNErrorDomain() get", "String", "{ SoundAnalysis.SNErrorDomain } as @Sendable () -> String", { SoundAnalysis.SNErrorDomain } as @Sendable () -> String)
    }
}
#endif
