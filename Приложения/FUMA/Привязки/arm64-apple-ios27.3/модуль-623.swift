// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import SensitiveContentAnalysis

extension КаталогAPI {
    mutating func модуль623() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SensitiveContentAnalysis.SCSensitivityAnalyzer.analyzeImage(SCSensitivityAnalyzer,CoreGraphics.CGImage) async throws", "SCSensitivityAnalysis", "{ try await $0.analyzeImage($1) } as @Sendable (SCSensitivityAnalyzer, CoreGraphics.CGImage) async throws -> SCSensitivityAnalysis", { try await $0.analyzeImage($1) } as @Sendable (SCSensitivityAnalyzer, CoreGraphics.CGImage) async throws -> SCSensitivityAnalysis, зависимости: ["CoreGraphics"])
    }
}
