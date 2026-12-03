// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensitiveContentAnalysis

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSensitiveContentAnalysis() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.rawValue(SCSensitivityAnalysis.ContentType)", "String", "{ $0.rawValue } as @Sendable (SCSensitivityAnalysis.ContentType) -> String", { $0.rawValue } as @Sendable (SCSensitivityAnalysis.ContentType) -> String)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawValue(SCSensitivityAnalysisPolicy)", "Int", "{ $0.rawValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int", { $0.rawValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int)
    }
}
#endif
