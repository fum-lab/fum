// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensitiveContentAnalysis
import VideoToolbox

extension КаталогAPI {
    mutating func б1f9d27cc2a3e74f91fa9d8d5() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.beginAnalysis(SCVideoStreamAnalyzer,VideoToolbox.VTDecompressionSession) throws", "Void", "{ try $0.beginAnalysis(of: $1) } as @MainActor @Sendable (SCVideoStreamAnalyzer, VideoToolbox.VTDecompressionSession) throws -> Void", { try $0.beginAnalysis(of: $1) } as @MainActor @Sendable (SCVideoStreamAnalyzer, VideoToolbox.VTDecompressionSession) throws -> Void, зависимости: ["VideoToolbox"], главныйАктор: true)
    }
}
