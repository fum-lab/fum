// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import SensitiveContentAnalysis

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9e7758a8b3a5d1dde06f5ed3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SensitiveContentAnalysis.SCSensitivityAnalyzer.analyzeImage(SCSensitivityAnalyzer,CoreGraphics.CGImage) async throws", "SCSensitivityAnalysis", "{ try await $0.analyzeImage($1) } as @Sendable (SCSensitivityAnalyzer, CoreGraphics.CGImage) async throws -> SCSensitivityAnalysis", { try await $0.analyzeImage($1) } as @Sendable (SCSensitivityAnalyzer, CoreGraphics.CGImage) async throws -> SCSensitivityAnalysis, зависимости: ["CoreGraphics"])
    }
}
#endif
